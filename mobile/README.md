# SIP UKM Poliwangi · Flutter mahasiswa

Aplikasi Flutter terhubung ke REST API dari **SIP-UKM-Express-API-Windows**. Mode API memakai data dari database SIP UKM yang sama dengan web Laravel. Menu mahasiswa mencakup Beranda, UKM, Kegiatan, Tiket, dan Akun.

## Tahap 1 — Nyalakan database dan Express

1. Nyalakan layanan MySQL atau MariaDB yang memuat database SIP UKM Laravel.
2. Buka folder Express. Jika pengaturan server sudah bekerja pada integrasi sebelumnya, gunakan folder dan `.env` itu. Untuk instalasi pertama, jalankan `npm install`, salin `.env.example` ke `.env`, dan isi konfigurasi database serta `JWT_SECRET` sesuai petunjuk Express.
3. Jalankan `npm start`. Buka [http://localhost:3000/api/health](http://localhost:3000/api/health). Cek `success: true` dan pastikan `database.database_name` menunjuk ke database Laravel yang dimaksud.

## Tahap 2 — Jalankan Flutter

Ekstrak ZIP. Buka folder `sip_ukm_mahasiswa` yang berisi `pubspec.yaml`. Gunakan Flutter 3.41 atau lebih baru.

```powershell
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api
```

Masuk dengan email dan kata sandi akun mahasiswa aktif di Laravel. Bila Express memakai port lain, sesuaikan alamat API pada perintah. Untuk mengakses penyimpanan sesi di web, gunakan Flutter di `localhost` atau halaman HTTPS.

| Perangkat Flutter | Contoh nilai `API_BASE_URL` |
| --- | --- |
| Chrome pada komputer Express | `http://localhost:3000/api` |
| Android Emulator pada komputer Express | `http://10.0.2.2:3000/api` |
| HP Android satu Wi-Fi | `http://192.168.1.10:3000/api`, dengan IP komputer Express yang sesuai |

Pada Android, ganti `-d chrome` dengan ID dari `flutter devices`. Gunakan build debug untuk HTTP lokal dan HTTPS untuk deployment. Untuk melihat simulasi lokal, jalankan `flutter run -d chrome` tanpa `--dart-define`, lalu pilih **Isi akun demo**.

## Tahap 3 — Coba alur mahasiswa

1. **Beranda** menampilkan kegiatan mendatang dan agenda pendaftaran milik akunmu. Buka **Lihat riwayat** untuk melihat registrasi sebelumnya.
2. **UKM** menampilkan UKM aktif, divisi, dan kegiatan yang diterbitkan. Pilih UKM yang membuka penerimaan, pilih **Ajukan keanggotaan**, isi alasan minimal 10 karakter, lalu kirim. Periksa statusnya di **Riwayat pengajuan UKM**.
3. **Kegiatan** menampilkan kegiatan yang dipublikasikan. Pilih kegiatan untuk audiens `mahasiswa_poliwangi` dalam periode pendaftaran, lalu konfirmasi **Daftar kegiatan**. Express memeriksa kuota dan menerbitkan kode tiket saat registrasi berhasil.
4. **Tiket** menampilkan tiket akun yang sedang masuk. Buka detail untuk melihat QR dan menyalin kode tiket. Informasi memakai status tiket yang dikirim Express.
5. **Akun** menampilkan profil dari sesi Express dan menyediakan riwayat pengajuan serta tombol keluar.

Express yang digunakan menyediakan kapasitas total pada endpoint daftar/detail kegiatan. Pemeriksaan slot tersedia terjadi ketika mahasiswa mendaftar. Versi API ini belum menyediakan pembatalan registrasi atau status presensi mahasiswa. Untuk menguji fitur simpan, gunakan akun dan kegiatan uji karena pengajuan dan registrasi akan tersimpan di database yang terhubung.

## Tahap 4 — Cocokkan bagian kode

| File | Peran |
| --- | --- |
| `lib/services/api_client.dart` | Request JSON dan header Bearer. |
| `lib/services/auth_service.dart` | Login `POST /api/auth/login`, simpan JWT, validasi sesi via `GET /api/auth/me`, dan hapus token saat keluar. |
| `lib/services/ukm_service.dart` | Daftar, detail, dan divisi dari `GET /api/ukm`, `GET /api/ukm/{id}`, dan `GET /api/ukm/{id}/divisi`. |
| `lib/services/student_service.dart` | Kegiatan, registrasi dan riwayat, tiket, serta pengajuan anggota. |
| `lib/screens/api_student.dart` | Navigasi mode API dan tampilan katalog/detail UKM. |
| `lib/screens/student_api_pages.dart` | Beranda, kegiatan, registrasi, tiket QR, dan pengajuan keanggotaan. |

Untuk verifikasi kode, jalankan `flutter analyze` dan `flutter test` dari folder proyek.
