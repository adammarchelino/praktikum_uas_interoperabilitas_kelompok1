import { pool } from '../config/database.js';
import { success, failure } from '../utils/response.js';

const KOLOM = `id, nama, logo, sk_nomor, sk_tanggal, deskripsi, visi, misi,
               email_kontak, nomor_kontak, status, status_pendaftaran_anggota,
               pendaftaran_anggota_dibuka_pada, pendaftaran_anggota_ditutup_pada`;

function teks(nilai) {
  if (nilai === null || nilai === undefined) return '';
  return String(nilai).trim();
}

/**
 * Baca dan validasi badan permintaan UKM.
 * Mengembalikan { data } bila valid, atau { pesan } bila ada yang salah.
 */
function bacaDataUkm(body) {
  const nama = teks(body.nama);
  const deskripsi = teks(body.deskripsi);
  const visi = teks(body.visi) || null;
  const misi = teks(body.misi) || null;
  const emailKontak = teks(body.email_kontak) || null;
  const nomorKontak = teks(body.nomor_kontak) || null;
  const status = teks(body.status) || 'nonaktif';
  const pendaftaran = teks(body.status_pendaftaran_anggota) || 'ditutup';

  if (!nama) return { pesan: 'Nama UKM wajib diisi.' };
  if (nama.length > 150) return { pesan: 'Nama UKM maksimal 150 karakter.' };
  if (!deskripsi) return { pesan: 'Deskripsi UKM wajib diisi.' };
  if (emailKontak && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailKontak)) {
    return { pesan: 'Format email kontak tidak valid.' };
  }
  if (nomorKontak && nomorKontak.length > 30) {
    return { pesan: 'Nomor kontak maksimal 30 karakter.' };
  }
  if (!['aktif', 'nonaktif'].includes(status)) {
    return { pesan: 'Status harus aktif atau nonaktif.' };
  }
  if (!['dibuka', 'ditutup'].includes(pendaftaran)) {
    return { pesan: 'Status pendaftaran anggota harus dibuka atau ditutup.' };
  }

  return {
    data: {
      nama,
      deskripsi,
      visi,
      misi,
      email_kontak: emailKontak,
      nomor_kontak: nomorKontak,
      status,
      status_pendaftaran_anggota: pendaftaran,
    },
  };
}

async function ambilUkm(id, koneksi = pool) {
  const [rows] = await koneksi.execute(
    `SELECT ${KOLOM} FROM ukm WHERE id = ? LIMIT 1`,
    [id]
  );
  return rows[0] || null;
}

export async function listUkm(req, res) {
  const [rows] = await pool.execute(
    `SELECT ${KOLOM}, created_at, updated_at
     FROM ukm WHERE status = 'aktif' ORDER BY nama ASC`
  );
  return success(res, rows, 'Daftar UKM berhasil diambil.');
}

export async function detailUkm(req, res) {
  const [rows] = await pool.execute(
    `SELECT ${KOLOM} FROM ukm WHERE id = ? AND status = 'aktif' LIMIT 1`,
    [req.params.id]
  );
  if (!rows.length) return failure(res, 'UKM tidak ditemukan.', 404);
  return success(res, rows[0], 'Detail UKM berhasil diambil.');
}

export async function createUkm(req, res) {
  const { data, pesan } = bacaDataUkm(req.body);
  if (pesan) return failure(res, pesan, 422);

  const dibukaPada = data.status_pendaftaran_anggota === 'dibuka' ? new Date() : null;

  const [result] = await pool.execute(
    `INSERT INTO ukm
       (nama, deskripsi, visi, misi, email_kontak, nomor_kontak, status,
        status_pendaftaran_anggota, pendaftaran_anggota_dibuka_pada, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
    [
      data.nama,
      data.deskripsi,
      data.visi,
      data.misi,
      data.email_kontak,
      data.nomor_kontak,
      data.status,
      data.status_pendaftaran_anggota,
      dibukaPada,
    ]
  );

  const baru = await ambilUkm(result.insertId);
  return success(res, baru, 'UKM berhasil ditambahkan.', 201);
}

export async function updateUkm(req, res) {
  const id = Number(req.params.id);
  if (!Number.isInteger(id) || id <= 0) return failure(res, 'ID UKM tidak valid.', 400);

  const lama = await ambilUkm(id);
  if (!lama) return failure(res, 'UKM tidak ditemukan.', 404);

  const gabungan = {
    nama: req.body.nama ?? lama.nama,
    deskripsi: req.body.deskripsi ?? lama.deskripsi,
    visi: req.body.visi ?? lama.visi,
    misi: req.body.misi ?? lama.misi,
    email_kontak: req.body.email_kontak ?? lama.email_kontak,
    nomor_kontak: req.body.nomor_kontak ?? lama.nomor_kontak,
    status: req.body.status ?? lama.status,
    status_pendaftaran_anggota:
      req.body.status_pendaftaran_anggota ?? lama.status_pendaftaran_anggota,
  };

  const { data, pesan } = bacaDataUkm(gabungan);
  if (pesan) return failure(res, pesan, 422);

  const dibukaPada =
    data.status_pendaftaran_anggota === 'dibuka'
      ? lama.pendaftaran_anggota_dibuka_pada || new Date()
      : null;

  await pool.execute(
    `UPDATE ukm
     SET nama = ?, deskripsi = ?, visi = ?, misi = ?, email_kontak = ?,
         nomor_kontak = ?, status = ?, status_pendaftaran_anggota = ?,
         pendaftaran_anggota_dibuka_pada = ?, updated_at = NOW()
     WHERE id = ?`,
    [
      data.nama,
      data.deskripsi,
      data.visi,
      data.misi,
      data.email_kontak,
      data.nomor_kontak,
      data.status,
      data.status_pendaftaran_anggota,
      dibukaPada,
      id,
    ]
  );

  const terbaru = await ambilUkm(id);
  return success(res, terbaru, 'UKM berhasil diperbarui.');
}

export async function deleteUkm(req, res) {
  const id = Number(req.params.id);
  if (!Number.isInteger(id) || id <= 0) return failure(res, 'ID UKM tidak valid.', 400);

  const lama = await ambilUkm(id);
  if (!lama) return failure(res, 'UKM tidak ditemukan.', 404);

  let total = 0;
  for (const tabel of ['kegiatan', 'pendaftaran_anggota', 'keanggotaan', 'divisi_ukm']) {
    const [rows] = await pool.execute(`SELECT COUNT(*) AS total FROM ${tabel} WHERE ukm_id = ?`, [id]);
    total += Number(rows[0].total);
  }
  if (total > 0) {
    return failure(res, 'UKM tidak dapat dihapus karena masih memiliki data terkait.', 409);
  }

  await pool.execute('DELETE FROM ukm WHERE id = ?', [id]);
  return success(res, { id }, 'UKM berhasil dihapus.');
}

export async function listDivisi(req, res) {
  const [ukm] = await pool.execute('SELECT id FROM ukm WHERE id = ? AND status = ? LIMIT 1', [req.params.id, 'aktif']);
  if (!ukm.length) return failure(res, 'UKM tidak ditemukan.', 404);

  const [rows] = await pool.execute(
    'SELECT id, ukm_id, nama FROM divisi_ukm WHERE ukm_id = ? ORDER BY nama ASC',
    [req.params.id]
  );
  return success(res, rows, 'Daftar divisi berhasil diambil.');
}

export async function listUkmActivities(req, res) {
  const [rows] = await pool.execute(
    `SELECT k.id, k.ukm_id, u.nama AS nama_ukm, k.nama, k.deskripsi,
            k.mulai_pada, k.selesai_pada, k.lokasi, k.kapasitas, k.audiens,
            k.pendaftaran_dibuka_pada, k.pendaftaran_ditutup_pada, k.status
     FROM kegiatan k
     INNER JOIN ukm u ON u.id = k.ukm_id
     WHERE k.ukm_id = ? AND k.status = 'dipublikasikan'
     ORDER BY k.mulai_pada ASC`,
    [req.params.id]
  );
  return success(res, rows, 'Kegiatan UKM berhasil diambil.');
}
