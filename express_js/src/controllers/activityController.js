import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

export async function listActivities(req, res) {
  const { ukm_id, search } = req.query;
  let sql = `SELECT k.id, k.ukm_id, u.nama AS nama_ukm, k.nama, k.deskripsi,
                    k.mulai_pada, k.selesai_pada, k.lokasi, k.kapasitas, k.audiens,
                    k.pendaftaran_dibuka_pada, k.pendaftaran_ditutup_pada, k.status
             FROM kegiatan k INNER JOIN ukm u ON u.id = k.ukm_id
             WHERE k.status = 'dipublikasikan' AND u.status = 'aktif'`;
  const params = [];
  if (ukm_id) { sql += ' AND k.ukm_id = ?'; params.push(ukm_id); }
  if (search) { sql += ' AND k.nama LIKE ?'; params.push(`%${String(search).slice(0, 100)}%`); }
  sql += ' ORDER BY k.mulai_pada ASC';

  const [rows] = await pool.execute(sql, params);
  return success(res, rows, 'Daftar kegiatan berhasil diambil.');
}

export async function detailActivity(req, res) {
  const [rows] = await pool.execute(
    `SELECT k.id, k.ukm_id, u.nama AS nama_ukm, k.nama, k.deskripsi,
            k.mulai_pada, k.selesai_pada, k.lokasi, k.kapasitas, k.audiens,
            k.pendaftaran_dibuka_pada, k.pendaftaran_ditutup_pada, k.status
     FROM kegiatan k INNER JOIN ukm u ON u.id = k.ukm_id
     WHERE k.id = ? AND k.status = 'dipublikasikan' LIMIT 1`,
    [req.params.id]
  );
  if (!rows.length) return failure(res, 'Kegiatan tidak ditemukan.', 404);
  return success(res, rows[0], 'Detail kegiatan berhasil diambil.');
}
