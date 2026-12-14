import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

export async function getProfile(req, res) {
  const [rows] = await pool.execute(
    `SELECT id, name, email, nim, role, ukm_id, divisi_ukm_id,
            jabatan_ukm, akun_aktif, foto_profil, wajib_ganti_password,
            email_verified_at, created_at
     FROM users WHERE id = ? LIMIT 1`,
    [req.user.id]
  );
  return success(res, rows[0], 'Profil berhasil diambil.');
}

export async function updateProfile(req, res) {
  const name = String(req.body.name || '').trim();
  if (!name || name.length > 255) {
    return failure(res, 'Nama wajib diisi dan maksimal 255 karakter.');
  }

  await pool.execute(
    'UPDATE users SET name = ?, updated_at = NOW() WHERE id = ?',
    [name, req.user.id]
  );

  const [rows] = await pool.execute(
    `SELECT id, name, email, nim, role, ukm_id, divisi_ukm_id,
            jabatan_ukm, akun_aktif, foto_profil, wajib_ganti_password
     FROM users WHERE id = ? LIMIT 1`,
    [req.user.id]
  );
  return success(res, rows[0], 'Profil berhasil diperbarui.');
}
