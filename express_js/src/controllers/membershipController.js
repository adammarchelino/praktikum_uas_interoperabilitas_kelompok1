import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

export async function submitMembership(req, res) {
  const ukmId = Number(req.body.ukm_id);
  const answers = req.body.jawaban_formulir;

  if (!Number.isInteger(ukmId) || ukmId <= 0) return failure(res, 'ukm_id tidak valid.');
  if (!answers || typeof answers !== 'object' || Array.isArray(answers)) {
    return failure(res, 'jawaban_formulir wajib berupa object JSON.');
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const [ukms] = await connection.execute(
      `SELECT id, status, status_pendaftaran_anggota,
              pendaftaran_anggota_dibuka_pada, pendaftaran_anggota_ditutup_pada
       FROM ukm WHERE id = ? FOR UPDATE`,
      [ukmId]
    );
    if (!ukms.length || ukms[0].status !== 'aktif') {
      await connection.rollback();
      return failure(res, 'UKM tidak ditemukan atau tidak aktif.', 404);
    }

    const ukm = ukms[0];
    const now = new Date();
    if (ukm.status_pendaftaran_anggota !== 'dibuka' ||
        (ukm.pendaftaran_anggota_dibuka_pada && now < new Date(ukm.pendaftaran_anggota_dibuka_pada)) ||
        (ukm.pendaftaran_anggota_ditutup_pada && now > new Date(ukm.pendaftaran_anggota_ditutup_pada))) {
      await connection.rollback();
      return failure(res, 'Pendaftaran anggota UKM sedang ditutup.', 422);
    }

    const [existing] = await connection.execute(
      `SELECT id, status FROM pendaftaran_anggota
       WHERE user_id = ? AND ukm_id = ? AND status IN ('pending', 'diterima')
       LIMIT 1`,
      [req.user.id, ukmId]
    );
    if (existing.length) {
      await connection.rollback();
      return failure(res, 'Kamu sudah memiliki pengajuan aktif atau sudah diterima pada UKM ini.', 409);
    }

    const [membership] = await connection.execute(
      `SELECT id FROM keanggotaan WHERE user_id = ? AND ukm_id = ? AND status = 'aktif' LIMIT 1`,
      [req.user.id, ukmId]
    );
    if (membership.length) {
      await connection.rollback();
      return failure(res, 'Kamu sudah menjadi anggota aktif UKM ini.', 409);
    }

    const [result] = await connection.execute(
      `INSERT INTO pendaftaran_anggota
       (user_id, ukm_id, jawaban_formulir, status, diajukan_pada, created_at, updated_at)
       VALUES (?, ?, ?, 'pending', NOW(), NOW(), NOW())`,
      [req.user.id, ukmId, JSON.stringify(answers)]
    );

    await connection.commit();
    return success(res, { id: result.insertId, status: 'pending' }, 'Pengajuan anggota berhasil dikirim.', 201);
  } catch (error) {
    await connection.rollback();
    if (error.code === 'ER_DUP_ENTRY') return failure(res, 'Pengajuan aktif sudah pernah dibuat.', 409);
    throw error;
  } finally {
    connection.release();
  }
}

export async function myMembershipApplications(req, res) {
  const [rows] = await pool.execute(
    `SELECT p.id, p.user_id, p.ukm_id, u.nama AS nama_ukm,
            p.jawaban_formulir, p.status, p.diajukan_pada,
            p.catatan_pengurus, p.diputuskan_pada, p.created_at
     FROM pendaftaran_anggota p
     INNER JOIN ukm u ON u.id = p.ukm_id
     WHERE p.user_id = ?
     ORDER BY p.diajukan_pada DESC`,
    [req.user.id]
  );
  return success(res, rows, 'Riwayat pengajuan berhasil diambil.');
}

export async function myMembershipApplicationDetail(req, res) {
  const [rows] = await pool.execute(
    `SELECT p.id, p.user_id, p.ukm_id, u.nama AS nama_ukm,
            p.jawaban_formulir, p.status, p.diajukan_pada,
            p.catatan_pengurus, p.diputuskan_pada
     FROM pendaftaran_anggota p
     INNER JOIN ukm u ON u.id = p.ukm_id
     WHERE p.id = ? AND p.user_id = ? LIMIT 1`,
    [req.params.id, req.user.id]
  );
  if (!rows.length) return failure(res, 'Pengajuan tidak ditemukan.', 404);
  return success(res, rows[0], 'Detail pengajuan berhasil diambil.');
}
