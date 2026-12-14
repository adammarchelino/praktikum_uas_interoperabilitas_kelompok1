# SIP-UKM Express API

REST API Node.js + Express.js untuk aplikasi Flutter SIP-UKM. Express berjalan terpisah di Windows dan mengakses MariaDB yang sama dengan Laravel.

## Prasyarat

- Node.js 20 atau lebih baru
- npm
- Docker Desktop aktif
- Container MariaDB Laravel sedang berjalan
- Database Laravel `sip_ukm` sudah dimigrasikan

> API ini tidak membuat database baru dan tidak menjalankan migration. API membaca/menulis tabel SIP-UKM yang sudah dibuat Laravel.

## 1. Instalasi

Buka folder `api-express` di VS Code. Di terminal PowerShell:

```powershell
npm install
Copy-Item .env.example .env
```

Buka `.env`, lalu sesuaikan `DB_USER`, `DB_PASSWORD`, `DB_PORT`, dan `JWT_SECRET`.

Buat JWT secret acak dari PowerShell:

```powershell
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

Salin hasilnya ke `JWT_SECRET` di `.env`.

## 2. Pastikan Windows bisa menjangkau MariaDB Docker

Laravel pada project yang diperiksa memakai konfigurasi database:
- Database: `sip_ukm`
- Host dari container Laravel: `mariadb-dev`
- Port internal: `3306`

Karena Express dijalankan langsung di Windows, Express **tidak dapat memakai nama host Docker `mariadb-dev`**. Express perlu mengakses port MariaDB yang dipublikasikan ke Windows, biasanya `127.0.0.1:3306`.

Periksa port MariaDB:

```powershell
docker ps
```

Lihat kolom `PORTS` pada container `mariadb-dev`.

- Jika terlihat `0.0.0.0:3306->3306/tcp`, gunakan `DB_HOST=127.0.0.1` dan `DB_PORT=3306`.
- Jika terlihat `0.0.0.0:3307->3306/tcp`, gunakan `DB_PORT=3307`.
- Jika hanya terlihat `3306/tcp` tanpa mapping ke host, Windows belum bisa mengakses MariaDB melalui localhost.

Jika belum dipublikasikan, tambahkan port mapping `3306:3306` pada konfigurasi service MariaDB di project/infrastruktur yang membuat container `mariadb-dev`, lalu recreate container dengan prosedur tim. Jangan membuat container database baru dan jangan menghapus volume database yang ada.

Untuk memeriksa port di Windows:

```powershell
Test-NetConnection 127.0.0.1 -Port 3306
```

Pastikan `TcpTestSucceeded : True`.

## 3. Menjalankan API

Mode development:

```powershell
npm run dev
```

Mode biasa:

```powershell
npm start
```

Server berjalan di:

```text
http://localhost:3000
```

Tes health:

```text
http://localhost:3000/api/health
```

Respons sukses akan memuat `success: true` serta nama database dan versi MariaDB. Jika gagal, periksa `.env`, port Docker, username/password, dan hak akses database.

## 4. Base URL Flutter

- Android Emulator: `http://10.0.2.2:3000/api`
- Windows/Desktop: `http://localhost:3000/api`
- HP fisik: `http://IP-LAPTOP:3000/api` (HP dan laptop satu jaringan; izinkan port 3000 di firewall jika diperlukan)

Untuk penggunaan selain emulator, sesuaikan base URL di Flutter. Pada Android, HTTP lokal mungkin memerlukan `android:usesCleartextTraffic="true"` untuk pengembangan saja. Gunakan HTTPS untuk deployment.

## 5. Endpoint yang tersedia

| Method | Endpoint | Auth | Fungsi |
|---|---|---|---|
| GET | `/api/health` | Tidak | Cek API dan DB |
| POST | `/api/auth/login` | Tidak | Login email/password |
| GET | `/api/auth/me` | Bearer | Profil dari token |
| POST | `/api/auth/logout` | Bearer | Logout sisi klien |
| GET | `/api/ukm` | Tidak | Daftar UKM aktif |
| GET | `/api/ukm/:id` | Tidak | Detail UKM |
| GET | `/api/ukm/:id/divisi` | Tidak | Divisi UKM |
| GET | `/api/ukm/:id/kegiatan` | Tidak | Kegiatan UKM |
| GET | `/api/kegiatan` | Tidak | Kegiatan dipublikasikan |
| GET | `/api/kegiatan/:id` | Tidak | Detail kegiatan |
| POST | `/api/pendaftaran-anggota` | Bearer + mahasiswa | Ajukan anggota |
| GET | `/api/pendaftaran-anggota/saya` | Bearer + mahasiswa | Riwayat pengajuan |
| GET | `/api/pendaftaran-anggota/:id` | Bearer + pemilik | Detail pengajuan sendiri |
| POST | `/api/registrasi-kegiatan` | Bearer + mahasiswa | Daftar kegiatan dan terbitkan tiket |
| GET | `/api/registrasi-kegiatan/saya` | Bearer + mahasiswa | Riwayat registrasi |
| GET | `/api/tiket` | Bearer + mahasiswa | Tiket milik sendiri |
| GET | `/api/tiket/:kode` | Bearer + pemilik | Detail tiket sendiri |
| GET | `/api/profil` | Bearer | Profil pengguna |
| PUT | `/api/profil` | Bearer | Ubah nama profil |

Semua endpoint terproteksi memakai header:

```http
Authorization: Bearer TOKEN_HASIL_LOGIN
Accept: application/json
```

## 6. Contoh request

### Login

`POST /api/auth/login`

```json
{
  "email": "mahasiswa@example.com",
  "password": "password-akun"
}
```

Respons memiliki `data.token` dan `data.user`.

### Pengajuan anggota

`POST /api/pendaftaran-anggota`

```json
{
  "ukm_id": 1,
  "jawaban_formulir": {
    "alasan": "Ingin mengembangkan kemampuan",
    "pengalaman": "Pernah mengikuti organisasi"
  }
}
```

### Registrasi kegiatan

`POST /api/registrasi-kegiatan`

```json
{
  "kegiatan_id": 1
}
```

API akan membuat baris registrasi dan tiket dalam satu transaksi. Endpoint ini saat ini hanya melayani akun mahasiswa Poliwangi dan kegiatan dengan audiens `mahasiswa_poliwangi`.

### Update profil

`PUT /api/profil`

```json
{
  "name": "Nama Mahasiswa"
}
```

## 7. Format response

Sukses:

```json
{
  "success": true,
  "message": "Berhasil",
  "data": {}
}
```

Gagal:

```json
{
  "success": false,
  "message": "Pesan kesalahan"
}
```

## 8. Catatan integrasi dan batasan versi awal

1. Login menerima email dan password. Password Laravel diverifikasi menggunakan `bcryptjs` terhadap hash yang sudah tersimpan di kolom `users.password`. Password plaintext tidak pernah dikirim ke database atau disimpan oleh API.
2. JWT berlaku sesuai `JWT_EXPIRES_IN` (default 8 jam). Implementasi logout stateless ini menginstruksikan Flutter menghapus token lokal; token yang sudah diterbitkan tetap berlaku sampai kedaluwarsa. Jika perlu pencabutan token seketika, perlu mekanisme token denylist persisten.
3. API hanya menyediakan endpoint mahasiswa dan data publik UKM/kegiatan pada versi awal. Endpoint pengurus dan kemahasiswaan belum dibuat.
4. Pendaftaran anggota mengikuti kolom tabel `pendaftaran_anggota` dan status UKM yang ada pada migration Laravel.
5. Registrasi kegiatan membuat data `registrasi_kegiatan` dan `tiket_kegiatan` dalam transaksi. Registrasi umum belum tersedia.
6. Update profil saat ini hanya mengubah `users.name`. Upload foto dan perubahan email belum disediakan.
7. Login harus memakai akun yang sudah ada di database. API tidak menyediakan registrasi akun.
8. Periksa format JSON request/response dengan teman Flutter. Jangan mengubah nama field tanpa menyepakati kontrak API.
9. Untuk keamanan, gunakan user database khusus API dengan izin SELECT/INSERT/UPDATE seperlunya, bukan akun root untuk deployment. File `.env` jangan di-commit ke Git.
10. Endpoint `/api/health` mengungkap nama database dan versi server; batasi/nonaktifkan detail ini pada deployment publik.

## 9. Database tables yang dipakai

Sesuai migration Laravel pada project yang diberikan:
- `users`
- `ukm`
- `divisi_ukm`
- `pendaftaran_anggota`
- `keanggotaan`
- `kegiatan`
- `registrasi_kegiatan`
- `tiket_kegiatan`
- `presensi` (belum digunakan oleh endpoint mobile versi awal)

Tidak ada migration baru di project Express ini.
