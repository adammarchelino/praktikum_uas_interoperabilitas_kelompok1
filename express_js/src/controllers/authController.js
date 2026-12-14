import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

export async function login(req, res) {
  const email = String(req.body.email || '').trim().toLowerCase();
  const password = String(req.body.password || '');

  if (!email || !password) return failure(res, 'Email dan password wajib diisi.');

  const [rows] = await pool.execute(
    `SELECT id, name, email, nim, password, role, ukm_id, divisi_ukm_id,
            jabatan_ukm, akun_aktif, foto_profil, wajib_ganti_password
     FROM users WHERE email = ? LIMIT 1`,
    [email]
  );

  if (!rows.length) return failure(res, 'Email atau password salah.', 401);
  const user = rows[0];

  if (!user.akun_aktif) return failure(res, 'Akun sedang dinonaktifkan.', 403);

  const validPassword = await bcrypt.compare(password, user.password);
  if (!validPassword) return failure(res, 'Email atau password salah.', 401);

  const secret = process.env.JWT_SECRET;
  if (!secret || secret.length < 32) {
    return failure(res, 'JWT_SECRET belum dikonfigurasi. Isi .env dengan secret minimal 32 karakter.', 500);
  }

  const token = jwt.sign(
    { sub: user.id, role: user.role },
    secret,
    { expiresIn: process.env.JWT_EXPIRES_IN || '8h' }
  );

  delete user.password;
  return success(res, { token, token_type: 'Bearer', expires_in: process.env.JWT_EXPIRES_IN || '8h', user },
    'Login berhasil.');
}

export async function me(req, res) {
  return success(res, { user: req.user }, 'Profil pengguna berhasil diambil.');
}

export async function logout(req, res) {
  // JWT bersifat stateless. Logout pada klien harus menghapus token lokal.
  // Token lama tetap berlaku sampai kedaluwarsa; masa berlaku default 8 jam.
  return success(res, null, 'Logout berhasil. Hapus token dari penyimpanan aplikasi.');
}
