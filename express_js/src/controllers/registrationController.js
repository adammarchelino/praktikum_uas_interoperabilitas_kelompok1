import crypto from 'node:crypto';
import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

export async function registerActivity(req, res) {
  const activityId = Number(req.body.kegiatan_id);
  if (!Number.isInteger(activityId) || activityId <= 0) {
    return failure(res, 'kegiatan_id tidak valid.');
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const [events] = await connection.execute(
      `SELECT k.*, u.status AS status_ukm
       FROM kegiatan k INNER JOIN ukm u ON u.id = k.ukm_id
       WHERE k.id = ? FOR UPDATE`,
      [activityId]
    );
    if (!events.length || events[0].status !== 'dipublikasikan' || events[0].status_ukm !== 'aktif') {
      await connection.rollback();
      return failure(res, 'Kegiatan tidak ditemukan atau tidak tersedia.', 404);
    }

    const event = events[0];
    const now = new Date();
    if (event.pendaftaran_dibuka_pada && now < new Date(event.pendaftaran_dibuka_pada)) {
      await connection.rollback();
      return failure(res, 'Pendaftaran kegiatan belum dibuka.', 422);
    }
    if (event.pendaftaran_ditutup_pada && now > new Date(event.pendaftaran_ditutup_pada)) {
      await connection.rollback();
      return failure(res, 'Pendaftaran kegiatan sudah ditutup.', 422);
    }

    if (event.audiens !== 'mahasiswa_poliwangi') {
      await connection.rollback();
      return failure(res, 'Kegiatan ini tidak menerima registrasi akun mahasiswa melalui endpoint ini.', 422);
    }

    const [duplicates] = await connection.execute(
      `SELECT id FROM registrasi_kegiatan
       WHERE kegiatan_id = ? AND user_id = ? AND status = 'terdaftar' LIMIT 1`,
      [activityId, req.user.id]
    );
    if (duplicates.length) {
      await connection.rollback();
      return failure(res, 'Kamu sudah terdaftar pada kegiatan ini.', 409);
    }

    const [counts] = await connection.execute(
      `SELECT COUNT(*) AS total FROM registrasi_kegiatan
       WHERE kegiatan_id = ? AND status = 'terdaftar'`,
      [activityId]
    );
    if (Number(counts[0].total) >= Number(event.kapasitas)) {
      await connection.rollback();
      return failure(res, 'Kapasitas peserta kegiatan sudah penuh.', 422);
    }

    const [registration] = await connection.execute(
      `INSERT INTO registrasi_kegiatan
       (kegiatan_id, user_id, jenis_peserta, nama_peserta, email_peserta,
        nomor_kontak, nim, status, terdaftar_pada, created_at, updated_at)
       VALUES (?, ?, 'mahasiswa_poliwangi', ?, ?, NULL, ?, 'terdaftar', NOW(), NOW(), NOW())`,
      [activityId, req.user.id, req.user.name, req.user.email, req.user.nim]
    );

    const ticketCode = `SIP-${crypto.randomBytes(8).toString('hex').toUpperCase()}`;
    const [ticket] = await connection.execute(
      `INSERT INTO tiket_kegiatan
       (registrasi_kegiatan_id, kode_tiket, diterbitkan_pada, status, created_at, updated_at)
       VALUES (?, ?, NOW(), 'aktif', NOW(), NOW())`,
      [registration.insertId, ticketCode]
    );

    await connection.commit();
    return success(res, {
      registrasi_kegiatan_id: registration.insertId,
      tiket_id: ticket.insertId,
      kode_tiket: ticketCode,
      status: 'terdaftar'
    }, 'Pendaftaran kegiatan berhasil dan tiket diterbitkan.', 201);
  } catch (error) {
    await connection.rollback();
    if (error.code === 'ER_DUP_ENTRY') return failure(res, 'Kamu sudah terdaftar pada kegiatan ini.', 409);
    throw error;
  } finally {
    connection.release();
  }
}

export async function myRegistrations(req, res) {
  const [rows] = await pool.execute(
    `SELECT r.id, r.kegiatan_id, k.nama AS nama_kegiatan, k.mulai_pada,
            k.selesai_pada, k.lokasi, r.jenis_peserta, r.nama_peserta,
            r.email_peserta, r.nim, r.status, r.terdaftar_pada,
            t.kode_tiket, t.status AS status_tiket
     FROM registrasi_kegiatan r
     INNER JOIN kegiatan k ON k.id = r.kegiatan_id
     LEFT JOIN tiket_kegiatan t ON t.registrasi_kegiatan_id = r.id
     WHERE r.user_id = ?
     ORDER BY r.terdaftar_pada DESC`,
    [req.user.id]
  );
  return success(res, rows, 'Riwayat registrasi kegiatan berhasil diambil.');
}
