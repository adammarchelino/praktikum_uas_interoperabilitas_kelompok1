import jwt from 'jsonwebtoken';
import { pool } from '../config/database.js';

export async function authenticate(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const [scheme, token] = header.split(' ');

    if (scheme !== 'Bearer' || !token) {
      return res.status(401).json({ success: false, message: 'Token Bearer diperlukan.' });
    }

    const secret = process.env.JWT_SECRET;
    if (!secret || secret.length < 32) {
      return res.status(500).json({ success: false, message: 'JWT_SECRET belum dikonfigurasi dengan aman.' });
    }

    const payload = jwt.verify(token, secret);
    const [users] = await pool.execute(
      `SELECT id, name, email, nim, role, ukm_id, divisi_ukm_id,
              jabatan_ukm, akun_aktif, foto_profil, wajib_ganti_password
       FROM users WHERE id = ? LIMIT 1`,
      [payload.sub]
    );

    if (!users.length || !users[0].akun_aktif) {
      return res.status(401).json({ success: false, message: 'Akun tidak ditemukan atau tidak aktif.' });
    }

    req.user = users[0];
    req.tokenPayload = payload;
    next();
  } catch (error) {
    if (error.name === 'TokenExpiredError' || error.name === 'JsonWebTokenError') {
      return res.status(401).json({ success: false, message: 'Token tidak valid atau sudah kedaluwarsa.' });
    }
    next(error);
  }
}
