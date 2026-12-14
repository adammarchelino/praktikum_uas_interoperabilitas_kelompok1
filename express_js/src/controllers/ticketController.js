import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

export async function myTickets(req, res) {
  const [rows] = await pool.execute(
    `SELECT t.id, t.kode_tiket, t.diterbitkan_pada, t.status AS status_tiket,
            r.id AS registrasi_kegiatan_id, r.status AS status_registrasi,
            r.nama_peserta, r.email_peserta, r.nim,
            k.id AS kegiatan_id, k.nama AS nama_kegiatan, k.mulai_pada,
            k.selesai_pada, k.lokasi, u.nama AS nama_ukm
     FROM tiket_kegiatan t
     INNER JOIN registrasi_kegiatan r ON r.id = t.registrasi_kegiatan_id
     INNER JOIN kegiatan k ON k.id = r.kegiatan_id
     INNER JOIN ukm u ON u.id = k.ukm_id
     WHERE r.user_id = ?
     ORDER BY t.diterbitkan_pada DESC`,
    [req.user.id]
  );
  return success(res, rows, 'Daftar tiket berhasil diambil.');
}

export async function ticketDetail(req, res) {
  const [rows] = await pool.execute(
    `SELECT t.id, t.kode_tiket, t.diterbitkan_pada, t.status AS status_tiket,
            r.id AS registrasi_kegiatan_id, r.status AS status_registrasi,
            r.nama_peserta, r.email_peserta, r.nim,
            k.id AS kegiatan_id, k.nama AS nama_kegiatan, k.mulai_pada,
            k.selesai_pada, k.lokasi, u.nama AS nama_ukm
     FROM tiket_kegiatan t
     INNER JOIN registrasi_kegiatan r ON r.id = t.registrasi_kegiatan_id
     INNER JOIN kegiatan k ON k.id = r.kegiatan_id
     INNER JOIN ukm u ON u.id = k.ukm_id
     WHERE t.kode_tiket = ? AND r.user_id = ? LIMIT 1`,
    [req.params.kode, req.user.id]
  );
  if (!rows.length) return failure(res, 'Tiket tidak ditemukan.', 404);
  return success(res, rows[0], 'Detail tiket berhasil diambil.');
}
