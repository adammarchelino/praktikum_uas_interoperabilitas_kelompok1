# Panduan Demo UAS Interoperabilitas — Kelompok 1

Urutan presentasi dan langkah demo. Adam (Web Integration) yang membuka.

## 1. Siapa Buka Presentasi

**Adam Marchelino** membuka: perkenalan anggota, tujuan, arsitektur, lalu demo login + JWT + hak akses.

Urutan bicara:
1. Adam — pendahuluan, arsitektur, login/JWT/hak akses, CRUD via web.
2. Wildan — backend Express, endpoint, validasi, kode status.
3. Rizky — mobile Flutter, CRUD, integrasi.
4. Hasbi — pengujian, bukti, kesimpulan.

## 2. Persiapan Sebelum Demo (jalankan dulu)

Terminal 1 — backend:
```bash
cd express_js
npm install
cp .env.example .env   # isi DB_PASSWORD dan JWT_SECRET
npm start
# API: http://127.0.0.1:3000/api
# Swagger: http://127.0.0.1:3000/docs
```

Terminal 2 — web:
```bash
cd web
composer install
cp .env.example .env
php artisan key:generate
# isi DB_* dan SIP_UKM_API_*
php artisan serve --host=127.0.0.1 --port=8000
```

Terminal 3 — mobile (emulator Android sudah nyala):
```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

Database (sekali saja):
```bash
mysql -u root -p sip_ukm < docs/database/sip_ukm.sql
```

Akun demo (password `password`): `kemahasiswaan@example.test`, `mahasiswa@example.test`, `pengurus.alam@example.test`.

## 3. Alur Demo (10–15 menit)

### A. Pendahuluan (Adam, 2 menit)
- Jelaskan: satu database `sip_ukm`, satu API Express, dua klien (web + mobile).
- Tunjukkan struktur folder dan README.

### B. Login + JWT (Adam, 2 menit)
Postman/curl:
```bash
curl -X POST http://127.0.0.1:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"kemahasiswaan@example.test","password":"password"}'
```
Hasil: `200`, berisi `token`, `token_type: Bearer`, `expires_in: 8h`.
Lalu:
```bash
curl http://127.0.0.1:3000/api/auth/me \
  -H "Authorization: Bearer <token>"
```
Jelaskan: token JWT dipakai di header `Authorization` untuk endpoint terlindung.

### C. Pengujian Hak Akses (Adam/Wildan, 2 menit)
```bash
# tanpa token -> 401
curl http://127.0.0.1:3000/api/auth/me
# token mahasiswa mencoba POST ukm -> 403
curl -X POST http://127.0.0.1:3000/api/ukm \
  -H "Authorization: Bearer <token_mahasiswa>" \
  -H "Content-Type: application/json" \
  -d '{"nama":"X","deskripsi":"Y"}'
# data tidak valid -> 422
curl -X POST http://127.0.0.1:3000/api/ukm \
  -H "Authorization: Bearer <token_kemahasiswaan>" \
  -H "Content-Type: application/json" \
  -d '{"nama":""}'
```

### D. CRUD via Web Laravel (Adam, 3 menit)
1. Buka `http://127.0.0.1:8000/integrasi/ukm`.
2. Tambah UKM baru "UKM Demo" (status aktif, pendaftaran dibuka) → sukses, muncul di daftar.
3. Ubah deskripsi UKM tersebut → data berubah.
4. Hapus UKM yang tidak punya relasi → sukses. (UKM yang punya kegiatan/pendaftaran → 409, tunjukkan pesan.)
5. Klik "Uji token" untuk bukti penanganan 401 → refresh token lalu ulang.

### E. Mobile Flutter (Rizky, 3 menit)
1. Buka app di emulator, login sebagai mahasiswa.
2. Buka daftar UKM → UKM yang baru ditambah dari web tampil.
3. Buka detail UKM → divisi dan kegiatan tampil.
4. Daftar kegiatan → tiket terbit dan tampil di layar tiket.

### F. Bukti Integrasi Dua Arah (Rizky/Hasbi, 2 menit)
- Mobile → web: mahasiswa ajukan keanggotaan dari mobile; buka web `/kemahasiswaan/pengajuan-anggota` → pengajuan tampil.
- Web → mobile: hapus/ubah UKM dari web; refresh mobile → perubahan tampil.

### G. Kesimpulan (Hasbi, 1 menit)
- Satu API melayani dua klien; data konsisten; keamanan berjalan.

## 4. File dan Kode Rujukan

| Kebutuhan | Berkas |
| --- | --- |
| Endpoint + validasi | `express_js/src/controllers/ukmController.js`, `express_js/src/routes/ukmRoutes.js` |
| Auth JWT | `express_js/src/middleware/authMiddleware.js` |
| Klien HTTP web | `web/app/Services/Api/ApiClient.php` |
| Login web | `web/app/Services/Api/AuthApiService.php` |
| CRUD UKM web | `web/app/Services/Api/UkmApiService.php`, `web/app/Livewire/Integrasi/Ukm.php` |
| Halaman web | `web/resources/views/livewire/integrasi/ukm.blade.php` |
| Dokumentasi API | `openapi_sip_ukm.yaml`, `http://127.0.0.1:3000/docs` |
| Uji Postman | `docs/postman/SIP-UKM.postman_collection.json` |
| Database | `docs/database/sip_ukm.sql` |

## 5. Catatan untuk Presentator

- Jangan tampilkan password asli di layar selain akun demo.
- Siapkan dua token (kemahasiswaan dan mahasiswa) di Postman sebelum demo.
- Jika mobile gagal konek, cek `API_BASE_URL=http://10.0.2.2:3000/api`.
- Jika port bentrok, ubah `PORT` di `.env` Express.
