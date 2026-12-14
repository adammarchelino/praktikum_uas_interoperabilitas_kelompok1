# Praktikum UAS Interoperabilitas — Kelompok 1

Sistem Informasi Pengelolaan Unit Kegiatan Mahasiswa (SIP-UKM).
Web (Laravel) dan mobile (Flutter) memakai REST API Express dan satu database MariaDB/MySQL.

## Anggota Kelompok 1

| No. | Nama | NIM | Tanggung Jawab |
| --- | --- | --- | --- |
| 1 | Wildan Daffa Akmal Putra | 362558302098 | Backend/API |
| 2 | Adam Marchelino | 362558302044 | Web Integration |
| 3 | Rizky Tri Anggara | 362558302096 | Mobile Integration |
| 4 | Muhammad Hasbiallah Habibi | 362558302135 | Testing & Documentation |

## Struktur Folder

```
.
├── express_js/                 Backend Node.js + Express (REST API, JWT)
├── web/                        Klien web Laravel + Livewire
├── mobile/                     Klien mobile Flutter
├── openapi_sip_ukm.yaml        Dokumentasi OpenAPI 3.0
├── docs/
│   ├── database/sip_ukm.sql    Dump database MySQL/MariaDB
│   ├── laporan/                Laporan singkat (DOCX)
│   └── postman/SIP-UKM.postman_collection.json
└── README.md
```

## Teknologi

- Backend: Node.js, Express, mysql2, jsonwebtoken, bcryptjs.
- Database: MariaDB 12 / MySQL, database `sip_ukm`.
- Web: PHP 8.4, Laravel, Livewire, Flux UI.
- Mobile: Flutter, package `http`, `flutter_secure_storage`.

## Cara Menjalankan

### 1. Database

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS sip_ukm"
mysql -u root -p sip_ukm < docs/database/sip_ukm.sql
```

### 2. Backend Express

```bash
cd express_js
npm install
cp .env.example .env      # lalu isi DB_PASSWORD dan JWT_SECRET
npm start
```

- API: `http://127.0.0.1:3000/api`
- Swagger UI: `http://127.0.0.1:3000/docs`
- OpenAPI: `http://127.0.0.1:3000/openapi.yaml`

### 3. Web Laravel

```bash
cd web
composer install
cp .env.example .env
php artisan key:generate
# isi DB_* dan SIP_UKM_API_* di .env
php artisan migrate --seed     # hanya bila database belum diimpor
php artisan storage:link
npm install && npm run build
php artisan serve
```

Isi `.env` web:

```env
SIP_UKM_API_URL=http://127.0.0.1:3000
SIP_UKM_API_EMAIL=kemahasiswaan@example.test
SIP_UKM_API_PASSWORD=password
```

Halaman bukti integrasi: `http://127.0.0.1:8000/integrasi/ukm`

### 4. Mobile Flutter

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

Untuk emulator Android pakai `10.0.2.2`. Untuk perangkat/Chrome pakai alamat IP host.

## Akun Demo (dari seeder)

| Peran | Email | Password |
| --- | --- | --- |
| Kemahasiswaan | kemahasiswaan@example.test | password |
| Mahasiswa | mahasiswa@example.test | password |
| Pengurus UKM | pengurus.alam@example.test | password |

## Endpoint Utama

| Method | Endpoint | Akses | Fungsi |
| --- | --- | --- | --- |
| POST | `/api/auth/login` | publik | Login dan terbitkan JWT |
| GET | `/api/auth/me` | token | Profil dari token |
| GET | `/api/ukm` | publik | Daftar UKM aktif |
| GET | `/api/ukm/{id}` | publik | Detail UKM |
| GET | `/api/ukm/{id}/divisi` | publik | Divisi UKM |
| GET | `/api/ukm/{id}/kegiatan` | publik | Kegiatan UKM |
| POST | `/api/ukm` | kemahasiswaan | Tambah UKM |
| PUT | `/api/ukm/{id}` | kemahasiswaan | Ubah UKM |
| DELETE | `/api/ukm/{id}` | kemahasiswaan | Hapus UKM |
| GET | `/api/kegiatan` | publik | Daftar kegiatan |
| POST | `/api/pendaftaran-anggota` | mahasiswa | Ajukan keanggotaan |
| POST | `/api/registrasi-kegiatan` | mahasiswa | Daftar kegiatan dan terbitkan tiket |
| GET | `/api/tiket` | mahasiswa | Tiket milik sendiri |
| GET/PUT | `/api/profil` | token | Lihat/ubah profil |

Daftar lengkap ada di `openapi_sip_ukm.yaml` dan Swagger UI.

## Bukti Interoperabilitas

- Web ke mobile: UKM ditambah, diubah, atau dihapus lewat halaman web `/integrasi/ukm`.
  Halaman itu memakai API (bukan Eloquent). Data langsung tampil di mobile.
- Mobile ke web: mahasiswa mengajukan keanggotaan atau mendaftar kegiatan lewat API.
  Data tersimpan di database yang sama dan tampil di halaman web.
- Keamanan: tanpa token `401`, role salah `403`, validasi gagal `422`, data terkait `409`.

## Catatan

- File `.env` tidak disertakan. Gunakan `.env.example`.
- `vendor/`, `node_modules/`, `.dart_tool/`, dan `build/` tidak disertakan.
