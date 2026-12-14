# KONTEKS PROJECT — SIP-UKM

Dokumen ini dibuat hanya dengan membaca file di repositori. Tidak ada kode yang diubah atau dijalankan.
Waktu ekstraksi: 14 Desember 2026. Commit terakhir yang terlihat: `7d01123` (branch `main`).

**Konteks:** ini project **Web Laravel** (bukan Flutter). Tema aplikasi: **sistem informasi pengelolaan UKM (Unit Kegiatan Mahasiswa) kampus** — direktori UKM, pengajuan keanggotaan, kegiatan/acara, tiket, dan presensi.

---

## 0. Struktur folder (3 level)

Sumber: `find` pada root project. Folder `vendor/`, `node_modules/`, `build/`, `.dart_tool/`, `.git/`, `.agents/`, `.cloud-attachments/` diabaikan.

```
.
├── .github/workflows/           (tests.yml — CI: composer ci:check)
├── app/
│   ├── Actions/
│   │   ├── Fortify/             (CreateNewUser.php, ResetUserPassword.php)
│   │   └── Kegiatan/            (TambahKegiatan, EditKegiatan, HapusKegiatan, DaftarKegiatan, BatalkanRegistrasi)
│   ├── Concerns/                (PasswordValidationRules.php, ProfileValidationRules.php)
│   ├── Console/Commands/        (kosong)
│   ├── Http/
│   │   ├── Controllers/Auth/    (VerifikasiKodeEmailController.php)
│   │   └── Middleware/          (EnsureActiveAccount.php, RequirePasswordChange.php)
│   ├── Livewire/
│   │   ├── Account/             (ChangePassword.php)
│   │   ├── Actions/             (Logout.php)
│   │   ├── Dashboard/           (Index.php)
│   │   ├── Kemahasiswaan/       (PengajuanAnggota.php)
│   │   ├── Mahasiswa/           (DaftarTiket, DetailTiket, PendaftaranAnggota)
│   │   │   └── Kegiatan/        (KatalogKegiatan.php, PendaftaranKegiatan.php)
│   │   ├── Pengurus/            (PendaftaranAnggota, PresensiIndex, PresensiKegiatan)
│   │   │   └── Kegiatan/        (ManajemenKegiatan, FormKegiatan, DetailKegiatan, DaftarPeserta)
│   │   ├── Ukm/                 (Index, Catalog, Profile, Team)
│   │   └── Users/               (Index.php)
│   ├── Models/                  (User, Ukm, DivisiUkm, Kegiatan, PendaftaranAnggota, Keanggotaan, RegistrasiKegiatan, TiketKegiatan, Presensi)
│   ├── Notifications/           (KodeVerifikasiEmail.php)
│   ├── Policies/                (UkmPolicy, UserPolicy, TiketKegiatanPolicy)
│   ├── Providers/               (AppServiceProvider.php, FortifyServiceProvider.php)
│   └── Services/                (TiketPresensiService.php)
├── bootstrap/                   (app.php, providers.php, cache/)
├── config/                      (app, auth, cache, database, filesystems, fortify, logging, mail, queue, services, session)
├── database/
│   ├── factories/               (8 factory)
│   ├── migrations/              (18 migration)
│   ├── seeders/                 (DatabaseSeeder.php)
│   ├── database.sqlite
│   └── .gitignore
├── docs/                        (DEPLOY_RAILWAY.md, DEPLOY_LARAVEL_CLOUD.md, HANDOFF_AGENT_SIP_UKM.md)
├── public/                      (index.php, images/, favicon, .htaccess)
├── resources/
│   ├── css/app.css
│   ├── js/                      (app.js, passkeys.js, pemindai-qr.js)
│   └── views/
│       ├── components/          (+ components/ui/)
│       ├── flux/                (icon/, navlist/)
│       ├── layouts/             (app/, auth/)
│       ├── livewire/            (account, dashboard, kemahasiswaan, mahasiswa, pengurus, ukm, users)
│       ├── pages/               (auth/, settings/)
│       ├── partials/
│       └── welcome.blade.php
├── routes/                      (web.php, settings.php, console.php)
├── storage/                     (app/private, app/public, framework/, logs/)
├── tests/                       (Feature/, Feature/Auth/, Feature/Settings/, Unit/, Pest.php, TestCase.php)
├── AGENTS.md
├── composer.json / composer.lock
├── package.json / package-lock.json
├── phpstan.neon / phpstan-baseline.neon
├── phpunit.xml / pint.json
├── vite.config.js
├── keterangan.md                (draf desain landing page)
└── KONTEKS_PROJECT.md           (file ini)
```

Tidak ada dokumen `README.md` di root. Tidak ditemukan file `.sql`/dump database.

---

## 1. Identitas project

Sumber: `composer.json`, `package.json`, `.env.example`, `keterangan.md`, `docs/HANDOFF_AGENT_SIP_UKM.md`, `resources/views/welcome.blade.php`.

| Item | Isi |
| --- | --- |
| Nama aplikasi | **SIP-UKM** — `APP_NAME="SIP UKM"` (`.env.example`); di UI "SIP-UKM, Sistem Informasi Pengelolaan UKM" (`resources/views/layouts/app/sidebar.blade.php`) |
| Institusi | Politeknik Negeri Banyuwangi (`keterangan.md`, footer layout) |
| Tema | Sistem informasi pengelolaan Unit Kegiatan Mahasiswa (UKM) kampus |
| Tujuan | Menghubungkan mahasiswa, pengurus UKM, dan Bagian Kemahasiswaan: direktori UKM, pengajuan keanggotaan, pengelolaan anggota/divisi, kegiatan (acara), tiket, dan presensi dalam satu akun (`keterangan.md`, `docs/HANDOFF_AGENT_SIP_UKM.md`) |
| Jenis project | Web Laravel + Livewire (server-side rendered), bukan mobile/Flutter |

Teknologi dan versi:

| Teknologi | Versi (sumber) |
| --- | --- |
| PHP | `^8.3` (`composer.json`); CI memakai PHP 8.4 (`.github/workflows/tests.yml`) |
| Laravel Framework | `^13.17` (`composer.json`), terpasang **v13.46.0** (`composer.lock`) |
| Livewire | `^4.1` (`composer.json`), terpasang **v4.4.12** |
| Livewire Flux (UI) | `^2.13.1` (`composer.json`), terpasang **v2.22.0** |
| Laravel Fortify (auth) | `^1.37.2` (`composer.json`), terpasang **v1.45.0** |
| Laravel Chisel / Livewire Blaze | `^0.1.0` / `^1.0` |
| Resend PHP SDK | `^1.20` (mailer alternatif untuk hosting yang memblokir SMTP) |
| Flysystem S3 | `^3.0` (disk `s3` tersedia, tidak dipakai sebagai default) |
| Database | MariaDB/MySQL (`DB_CONNECTION=mariadb`; `config/database.php`); tes/CI memakai SQLite |
| Frontend build | Vite `^8.0.0` + `vite-plus 0.3.0`, Tailwind CSS `^4.1.11`, `laravel-vite-plugin ^3.1` (`package.json`) |
| JS library | `qr-scanner ^1.4.2`, `qrcode ^1.5.4`, `@laravel/passkeys ^0.2.0` |
| Tes | Pest `^5.3` + `pest-plugin-laravel ^5.0`, PHPUnit `phpunit.xml` |
| Analisis statis / format | Larastan (PHPStan) `^3.9` level 7 (`phpstan.neon`), Laravel Pint `^1.27` |
| Auth | Laravel Fortify: login, registrasi, reset password, verifikasi email (kode 6 digit), 2FA (TOTP), passkey/WebAuthn |
| Penyimpanan file | disk `public` (`storage/app/public`) untuk logo UKM & foto profil; disk `local` (`storage/app/private`) untuk dokumen SK |

---

## 2. Status project

Sumber: `git log`, `composer.json`, `phpunit.xml`, `.github/workflows/tests.yml`, `storage/logs/laravel.log`, `docs/HANDOFF_AGENT_SIP_UKM.md`, `docs/DEPLOY_RAILWAY.md`.

**Bisa dijalankan?** Ya, secara struktur aplikasi lengkap dan dapat dijalankan (`php artisan serve` + Vite), tetapi **butuh database MariaDB/MySQL yang berjalan** dan `.env` yang valid. Status build/tes **tidak dijalankan pada sesi ini** karena tugas hanya membaca.

Bagian yang tampak sudah jalan (ada route, komponen, migration, dan tes):

- Autentikasi lengkap: registrasi mandiri (role default `mahasiswa`), login, logout, reset password, verifikasi email dengan kode 6 digit, 2FA, passkey (`config/fortify.php`, `app/Providers/FortifyServiceProvider.php`, `app/Http/Controllers/Auth/VerifikasiKodeEmailController.php`).
- Dashboard per peran (`app/Livewire/Dashboard/Index.php`).
- Administrasi UKM oleh Kemahasiswaan: CRUD, unggah logo + SK, aktif/nonaktif (`app/Livewire/Ukm/Index.php`).
- Profil UKM oleh Ketua, tim/divisi oleh Pengurus Inti (`app/Livewire/Ukm/Profile.php`, `app/Livewire/Ukm/Team.php`).
- Katalog UKM untuk mahasiswa (`app/Livewire/Ukm/Catalog.php`).
- Pengajuan anggota oleh mahasiswa; penerimaan/penolakan oleh pengurus; pemantauan oleh Kemahasiswaan (`app/Livewire/Mahasiswa/PendaftaranAnggota.php`, `app/Livewire/Pengurus/PendaftaranAnggota.php`, `app/Livewire/Kemahasiswaan/PengajuanAnggota.php`).
- Manajemen kegiatan/acara oleh pengurus + katalog & pendaftaran oleh mahasiswa (`app/Livewire/Pengurus/Kegiatan/*`, `app/Livewire/Mahasiswa/Kegiatan/*`, `app/Actions/Kegiatan/*`).
- Tiket acara: tampil untuk mahasiswa; penerbitan tiket oleh pengurus dari halaman presensi (`app/Livewire/Mahasiswa/DaftarTiket.php`, `app/Livewire/Mahasiswa/DetailTiket.php`, `app/Livewire/Pengurus/PresensiKegiatan.php`, `app/Services/TiketPresensiService.php`).
- Presensi: check-in dengan kode tiket / pindai QR, rekap kehadiran (`resources/js/pemindai-qr.js`, `app/Livewire/Pengurus/PresensiKegiatan.php`).
- Pengelolaan user & role oleh Kemahasiswaan (`app/Livewire/Users/Index.php`).
- Landing page publik dengan data nyata (`routes/web.php` closure `/`, `resources/views/welcome.blade.php`).
- CI: GitHub Actions menjalankan `composer setup` lalu `composer ci:check` (Pint check, PHPStan, `php artisan test`) (`.github/workflows/tests.yml`, `composer.json` bagian `scripts.test`).

Yang masih setengah jadi / perlu dicek:

- **Peserta umum**: enum `audiens`/`jenis_peserta` punya nilai `umum` dan `registrasi_kegiatan.user_id` boleh null, tetapi alur pendaftaran yang ada hanya membuat registrasi `mahasiswa_poliwangi` (`app/Actions/Kegiatan/DaftarKegiatan.php`). Tidak ditemukan form pendaftaran peserta umum. **perlu dicek** apakah fitur ini memang belum dibuat.
- **Penerbitan tiket**: masih manual dari halaman presensi pengurus; tidak otomatis saat mahasiswa mendaftar (`docs/HANDOFF_AGENT_SIP_UKM.md` bagian 6).
- **Jumlah tes**: `docs/HANDOFF_AGENT_SIP_UKM.md` menyebut "74 test lulus, 302 assertion" (snapshot lama). Hasil terakhir tidak diverifikasi pada sesi ini. **perlu dicek** dengan `php artisan test`.
- `app/Console/Commands/` kosong; tidak ada scheduled task (`routes/console.php`).

Error yang terlihat di log (`storage/logs/laravel.log`):

| Waktu | Error | Catatan |
| --- | --- | --- |
| 2026-11-20 | `syntax error, unexpected token "<<" ... routes/web.php:8` | riwayat; `routes/web.php` saat ini tidak menunjukkan sintaks itu |
| 2026-11-27 | `Allowed memory size of 134217728 bytes exhausted` pada `phpstan.phar` | PHPStan perlu `--memory-limit=1G` (sudah diset di `composer.json`) |
| 2026-12-02 | `SQLSTATE[HY000] [2002] ... (Connection: mariadb, Host: 127.0.0.1, Port: 3306, Database: sip_ukm)` | MariaDB lokal tidak berjalan saat perintah dijalankan |
| 2026-12-02 | `Database file at path [.../database/migration-check.sqlite] does not exist` | perintah migrasi dengan path SQLite salah |
| 2026-12-12 | `[2002] ... delete from cache` | MariaDB tidak berjalan |
| 2026-12-12 | `The "tls" scheme is not supported; supported schemes for mailer "smtp" are: "smtp", "smtps".` | percobaan kirim email verifikasi gagal karena `MAIL_SCHEME=tls`; `.env.example` sekarang memakai `MAIL_SCHEME=null` |

Kesimpulan status: kode tidak dalam keadaan rusak, tetapi **lingkungan lokal butuh MariaDB aktif dan konfigurasi mail yang benar**. Build, tes, dan deploy Railway belum diverifikasi pada sesi ini.

---

## 3. Struktur database

Sumber: `database/migrations/*.php` (18 file). Tidak ada file `.sql`. File `database/database.sqlite` ada (118 KB, sisa percobaan SQLite), bukan sumber skema utama.

Driver target: MySQL/MariaDB (`config/database.php`). Beberapa constraint khusus MySQL; pada driver lain migration CHECK dilewati (`2026_10_23_000009_add_sip_ukm_check_constraints.php`).

### 3.1 `users` — `0001_01_01_000000_create_users_table.php`, `2025_08_14_170933_add_two_factor_columns_to_users_table.php`, `2026_10_23_000002_add_sip_ukm_columns_to_users_table.php`, `2026_11_19_000001_create_divisi_ukm_and_extend_user_access.php`, `2026_11_20_000001_add_foto_profil_to_users_table.php`, `2026_12_02_000001_add_email_verification_code_to_users_table.php`

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | bigint unsigned, PK, auto increment | |
| name | string | |
| email | string, unique | dinormalisasi lowercase (`User::email()` attribute) |
| foto_profil | string nullable | path relatif disk `public` |
| email_verified_at | timestamp nullable | |
| email_verification_code | string nullable | menyimpan **hash** kode 6 digit |
| email_verification_code_expires_at | datetime nullable | berlaku 10 menit |
| password | string | hashed |
| two_factor_secret | text nullable | |
| two_factor_recovery_codes | text nullable | |
| two_factor_confirmed_at | timestamp nullable | |
| remember_token | string nullable | |
| nim | string(20) nullable, unique | NIM mahasiswa |
| role | enum(`mahasiswa`,`pengurus_ukm`,`kemahasiswaan`) default `mahasiswa`, index | |
| ukm_id | FK → `ukm.id`, nullable, `restrictOnDelete` | UKM tempat pengurus bertugas |
| akun_aktif | boolean default true, index | akun nonaktif tidak bisa login |
| jabatan_ukm | enum(`ketua`,`inti`,`divisi`) nullable | |
| divisi_ukm_id | FK → `divisi_ukm.id`, nullable, restrict | |
| wajib_ganti_password | boolean default false | memaksa ganti sandi pertama |
| created_at / updated_at | timestamp | |

Index tambahan: `users_ukm_jabatan_aktif_index (ukm_id, jabatan_ukm, akun_aktif)`, index `(role, ukm_id)`, index `(role)`.

### 3.2 `password_reset_tokens` — migration users

| Kolom | Tipe |
| --- | --- |
| email | string, **PK** |
| token | string |
| created_at | timestamp nullable |

### 3.3 `sessions` — migration users

| Kolom | Tipe |
| --- | --- |
| id | string, PK |
| user_id | FK-style `foreignId` nullable, index (tanpa constraint) |
| ip_address | string(45) nullable |
| user_agent | text nullable |
| payload | longText |
| last_activity | integer, index |

### 3.4 `cache`, `cache_locks` — `0001_01_01_000001_create_cache_table.php`

- `cache`: `key` (string PK), `value` (mediumText), `expiration` (bigint, index).
- `cache_locks`: `key` (string PK), `owner` (string), `expiration` (bigint, index).

### 3.5 `jobs`, `job_batches`, `failed_jobs` — `0001_01_01_000002_create_jobs_table.php`

- `jobs`: id PK, `queue` (string, index), `payload` (longText), `attempts` (unsignedSmallInt), `reserved_at` (uint nullable), `available_at` (uint), `created_at` (uint).
- `job_batches`: `id` string PK, `name`, `total_jobs`, `pending_jobs`, `failed_jobs`, `failed_job_ids` (longText), `options` (mediumText nullable), `cancelled_at`, `created_at`, `finished_at`.
- `failed_jobs`: id PK, `uuid` unique, `connection`, `queue`, `payload`, `exception`, `failed_at`; index `(connection, queue, failed_at)`.

### 3.6 `passkeys` — `2024_01_01_000000_create_passkeys_table.php`

| Kolom | Tipe |
| --- | --- |
| id | PK |
| user_id | FK → `users.id`, cascade on delete, index |
| name | string |
| credential_id | string unique |
| credential | json |
| last_used_at | timestamp nullable |
| timestamps | |

### 3.7 `ukm` — `2026_10_23_000001_create_ukm_table.php` + `2026_12_02_000002_add_sk_document_to_ukm_table.php`

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | PK | |
| nama | string(150), index | |
| logo | string nullable | path disk `public` atau URL |
| sk_path | string nullable | dokumen SK, disk `local` (privat) |
| sk_nomor | string(100) nullable | |
| sk_tanggal | date nullable | |
| deskripsi | text | wajib |
| visi | text nullable | |
| misi | text nullable | |
| email_kontak | string nullable | |
| nomor_kontak | string(30) nullable | |
| status | enum(`aktif`,`nonaktif`) default `nonaktif`, index | |
| status_pendaftaran_anggota | enum(`dibuka`,`ditutup`) default `ditutup` | |
| pendaftaran_anggota_dibuka_pada | datetime nullable | |
| pendaftaran_anggota_ditutup_pada | datetime nullable | |
| timestamps | | |

### 3.8 `divisi_ukm` — `2026_11_19_000001_create_divisi_ukm_and_extend_user_access.php`

| Kolom | Tipe |
| --- | --- |
| id | PK |
| ukm_id | FK → `ukm.id`, restrict |
| nama | string(100) |
| timestamps | |

Unique: `(ukm_id, nama)`.

### 3.9 `pendaftaran_anggota` — `2026_10_23_000003_create_pendaftaran_anggota_table.php`

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | PK | |
| user_id | FK → `users.id`, restrict | pemohon |
| ukm_id | FK → `ukm.id`, restrict | |
| jawaban_formulir | json | cast `array`; dipakai `{"alasan": "..."}` |
| status | enum(`pending`,`diterima`,`ditolak`) default `pending` | |
| diajukan_pada | datetime | |
| catatan_pengurus | text nullable | |
| diputuskan_oleh | FK → `users.id` nullable, restrict | |
| diputuskan_pada | datetime nullable | |
| pengajuan_aktif_key | unsignedTinyInt nullable, **virtual** `CASE WHEN status IN ('pending','diterima') THEN 1 ELSE NULL END` | |
| timestamps | | |

Unique `pendaftaran_anggota_aktif_unique (user_id, ukm_id, pengajuan_aktif_key)` → satu pengajuan aktif per user per UKM. Index: `(user_id, status)`, `pendaftaran_anggota_ukm_status_waktu_index (ukm_id, status, diajukan_pada)`.

### 3.10 `keanggotaan` — `2026_10_23_000004_create_keanggotaan_table.php`

| Kolom | Tipe |
| --- | --- |
| id | PK |
| user_id | FK → `users.id`, restrict |
| ukm_id | FK → `ukm.id`, restrict |
| pendaftaran_anggota_id | FK → `pendaftaran_anggota.id`, **unique**, restrict |
| tanggal_bergabung | date |
| status | enum(`aktif`,`nonaktif`) default `aktif` |
| timestamps | |

Unique `(user_id, ukm_id)`; index `(ukm_id, status)`.

### 3.11 `kegiatan` (acara) — `2026_10_23_000005_create_kegiatan_table.php`

| Kolom | Tipe |
| --- | --- |
| id | PK |
| ukm_id | FK → `ukm.id`, restrict |
| nama | string(150) |
| deskripsi | text |
| mulai_pada | datetime |
| selesai_pada | datetime |
| lokasi | string(255) |
| kapasitas | unsignedInteger |
| audiens | enum(`mahasiswa_poliwangi`,`umum`) |
| pendaftaran_dibuka_pada | datetime nullable |
| pendaftaran_ditutup_pada | datetime nullable |
| status | enum(`draf`,`dipublikasikan`,`dibatalkan`,`selesai`) default `draf` |
| timestamps | |

Index `kegiatan_ukm_status_mulai_index (ukm_id, status, mulai_pada)`.

### 3.12 `registrasi_kegiatan` — `2026_10_23_000006_create_registrasi_kegiatan_table.php`

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| id | PK | |
| kegiatan_id | FK → `kegiatan.id`, restrict | |
| user_id | FK → `users.id` **nullable**, restrict | null = peserta tanpa akun (umum) |
| jenis_peserta | enum(`mahasiswa_poliwangi`,`umum`) | |
| nama_peserta | string(150) | |
| email_peserta | string | dinormalisasi lowercase (`RegistrasiKegiatan::booted`) |
| nomor_kontak | string(30) nullable | |
| nim | string(20) nullable | |
| status | enum(`terdaftar`,`dibatalkan`) default `terdaftar` | |
| terdaftar_pada | datetime | |
| user_aktif_key | virtual `CASE WHEN status='terdaftar' AND user_id IS NOT NULL THEN user_id ELSE NULL END` | |
| email_aktif_key | virtual `CASE WHEN status='terdaftar' AND user_id IS NULL THEN LOWER(TRIM(email_peserta)) ELSE NULL END` | |
| timestamps | | |

Unique: `registrasi_kegiatan_user_aktif_unique (kegiatan_id, user_aktif_key)`, `registrasi_kegiatan_email_aktif_unique (kegiatan_id, email_aktif_key)`. Index: `(kegiatan_id, status)`, `(user_id)`.

### 3.13 `tiket_kegiatan` — `2026_10_23_000007_create_tiket_kegiatan_table.php`

| Kolom | Tipe |
| --- | --- |
| id | PK |
| registrasi_kegiatan_id | FK → `registrasi_kegiatan.id`, **unique**, restrict |
| kode_tiket | string(64), **unique** |
| diterbitkan_pada | datetime |
| status | enum(`aktif`,`dibatalkan`) default `aktif` |
| timestamps | |

Index `(status)`. Format kode dari service: `TKT-` + 32 hex (128 bit) (`app/Services/TiketPresensiService.php`).

### 3.14 `presensi` — `2026_10_23_000008_create_presensi_table.php`

| Kolom | Tipe |
| --- | --- |
| id | PK |
| registrasi_kegiatan_id | FK → `registrasi_kegiatan.id`, **unique**, restrict |
| dicatat_oleh | FK → `users.id`, restrict |
| hadir_pada | datetime |
| timestamps | |

Index `(dicatat_oleh)`. Tidak ada kolom status; kehadiran ditandai oleh adanya baris.

### 3.15 CHECK constraints (MySQL/MariaDB) — `2026_10_23_000009_add_sip_ukm_check_constraints.php`

| Tabel | Nama constraint | Ekspresi |
| --- | --- | --- |
| ukm | `ukm_oprec_window_check` | `pendaftaran_anggota_dibuka_pada IS NULL OR pendaftaran_anggota_ditutup_pada IS NULL OR pendaftaran_anggota_ditutup_pada > pendaftaran_anggota_dibuka_pada` |
| kegiatan | `kegiatan_capacity_positive_check` | `kapasitas > 0` |
| kegiatan | `kegiatan_time_order_check` | `selesai_pada > mulai_pada` |
| kegiatan | `kegiatan_registration_window_check` | `pendaftaran_dibuka_pada IS NULL OR pendaftaran_ditutup_pada IS NULL OR pendaftaran_ditutup_pada > pendaftaran_dibuka_pada` |

Butuh MariaDB ≥ 10.2.1 atau MySQL ≥ 8.0.16; driver lain dilewati tanpa error.

### 3.16 Relasi antar tabel (dari model)

Sumber: `app/Models/*.php`.

```
ukm 1─* divisi_ukm 1─* users (divisi_ukm_id)
ukm 1─* users (ukm_id)
ukm 1─* pendaftaran_anggota 1─1 keanggotaan
ukm 1─* keanggotaan *─1 users
ukm 1─* kegiatan 1─* registrasi_kegiatan *─1 users (nullable)
registrasi_kegiatan 1─1 tiket_kegiatan
registrasi_kegiatan 1─1 presensi *─1 users (dicatat_oleh)
pendaftaran_anggota *─1 users (diputuskan_oleh)
users 1─* passkeys
```

Catatan: `Ukm::pengurus()` = user dengan `role = pengurus_ukm` **atau** `jabatan_ukm` tidak null; `Ukm::pengurusAktif()` menambah `akun_aktif = true`.

### 3.17 Seeder dan factory

Seeder: `database/seeders/DatabaseSeeder.php` (dijalankan lewat `db:seed`, idempoten dengan `firstOrCreate`). Isi data contoh:

| Data | Nilai |
| --- | --- |
| Akun | `test@example.com` (role mahasiswa, sudah terverifikasi), `kemahasiswaan@example.test` (role kemahasiswaan, terverifikasi), `mahasiswa@example.test` (NIM `2026000001`, role mahasiswa, terverifikasi), `pengurus.alam@example.test` (role pengurus_ukm, terikat UKM Mapala) |
| 10 UKM | Geniwangi, IMAM, Kewirausahaan, KSR, Mapala, RPB, Olahraga, Racana Prabu Tawang Alun – Sritanjung, Menwa, LENTERA. Semua `status = nonaktif`, `status_pendaftaran_anggota = ditutup` |
| Pengajuan anggota | 1 pengajuan `diterima` (mahasiswa → Mapala) dengan `jawaban_formulir.alasan` |
| Keanggotaan | 1 anggota `aktif` di Mapala |
| Kegiatan | "Pelatihan Dasar Pecinta Alam", status `draf`, kapasitas 40, `audiens = mahasiswa_poliwangi` |
| Registrasi | 1 registrasi `terdaftar` untuk mahasiswa tersebut |
| Tiket | 1 tiket `aktif` dengan `kode_tiket` acak 48 karakter |
| Presensi | tidak diisi (menunggu acara berlangsung) |

Password akun demo di seeder memakai `Hash::make('password')` — **jangan dipakai di produksi** (`docs/HANDOFF_AGENT_SIP_UKM.md`).

Factory (dipakai tes, `database/factories/`):

| Factory | Isi utama |
| --- | --- |
| `UkmFactory` | nama unik 2 kata, `sk_path`/`sk_nomor`/`sk_tanggal` terisi, status `aktif`, oprec `dibuka` (buka kemarin, tutup +1 bulan) |
| `UserFactory` | nama/email acak, terverifikasi, password `password`, role `mahasiswa`; state `unverified()`, `withTwoFactor()` |
| `KegiatanFactory` | UKM baru, mulai +2 minggu, selesai +3 jam, kapasitas 20–150, status `draf` |
| `PendaftaranAnggotaFactory` | jawaban `alasan` + `pengalaman`, status `pending` |
| `KeanggotaanFactory` | mengambil pengajuan `diterima` (atau membuatnya) untuk mengisi `user_id`/`ukm_id` |
| `RegistrasiKegiatanFactory` | `mahasiswa_poliwangi`, status `terdaftar`; state `pesertaUmum()` (`user_id` null) |
| `TiketKegiatanFactory` | kode acak 48 karakter, status `aktif` |
| `PresensiFactory` | `dicatat_oleh` user baru, `hadir_pada` sekarang |

---

## 4. Fitur yang sudah ada

Sumber: `routes/web.php`, `routes/settings.php`, `app/Livewire/**`, `app/Policies/**`, `resources/views/layouts/app/nav.blade.php`.

Legenda operasi: C = create, R = read, U = update, D = delete.

| # | Fitur / halaman | File penangan | Operasi | Role yang boleh |
| --- | --- | --- | --- | --- |
| 1 | Landing page publik: direktori UKM aktif, statistik, status penerimaan | `routes/web.php` (closure `/`), `resources/views/welcome.blade.php` | R | Tanpa login |
| 2 | Registrasi akun mandiri | `app/Actions/Fortify/CreateNewUser.php`, `resources/views/pages/auth/register.blade.php` | C | Tanpa login |
| 3 | Login / logout / lupa & reset sandi / 2FA / passkey | `app/Providers/FortifyServiceProvider.php`, `config/fortify.php`, `resources/views/pages/auth/*`, `app/Livewire/Actions/Logout.php` | R/C/U | Tanpa login (login/reset), user login (2FA, passkey) |
| 4 | Verifikasi email dengan kode 6 digit | `app/Http/Controllers/Auth/VerifikasiKodeEmailController.php`, `app/Notifications/KodeVerifikasiEmail.php`, `app/Models/User.php` | C (kode), U (tandai terverifikasi) | User login yang belum verifikasi |
| 5 | Ganti kata sandi wajib (akun buatan pengurus) | `app/Livewire/Account/ChangePassword.php`, `app/Http/Middleware/RequirePasswordChange.php` | U | User dengan `wajib_ganti_password = true` |
| 6 | Dashboard per peran (statistik UKM/user) | `app/Livewire/Dashboard/Index.php`, `resources/views/livewire/dashboard/index.blade.php` | R | Semua user login |
| 7 | Katalog UKM (cari, lihat status pengajuan/keanggotaan sendiri) | `app/Livewire/Ukm/Catalog.php`, `app/Policies/UkmPolicy::viewCatalog` | R | `mahasiswa`, `pengurus_ukm` (lewat `isMahasiswa()`) |
| 8 | Pendaftaran anggota UKM oleh mahasiswa | `app/Livewire/Mahasiswa/PendaftaranAnggota.php` | C, R (riwayat sendiri) | `mahasiswa` tanpa jabatan (`isMahasiswaMurni()`) |
| 9 | Pemrosesan pengajuan anggota oleh pengurus (terima/tolak) | `app/Livewire/Pengurus/PendaftaranAnggota.php`, `App\Models\PendaftaranAnggota::terima()` | R, U | `pengurus_ukm` dengan `ukm_id` = UKM pengajuan |
| 10 | Pemantauan pengajuan lintas UKM (hanya baca) + rekap per UKM | `app/Livewire/Kemahasiswaan/PengajuanAnggota.php` | R | `kemahasiswaan` |
| 11 | Kelola data UKM: daftar, filter, tambah, ubah, detail, aktif/nonaktif, unggah logo & SK | `app/Livewire/Ukm/Index.php` | C, R, U (aktif/nonaktif; tanpa D) | `kemahasiswaan` (`UkmPolicy`) |
| 12 | Profil UKM (deskripsi + logo) | `app/Livewire/Ukm/Profile.php`, `UkmPolicy::update` | R, U | Ketua UKM (`isKetuaUkm`), `kemahasiswaan` |
| 13 | Divisi & pengurus UKM: CRUD divisi, cari mahasiswa, jadikan pengurus divisi, buat akun pengurus, nonaktifkan, pindah divisi | `app/Livewire/Ukm/Team.php`, `UserPolicy::manageTeam` | C, R, U | Pengurus Inti (`canManageTeam()`) |
| 14 | Kelola user & role: daftar, filter, tambah, ubah, detail, aktif/nonaktif, hapus (dibatasi riwayat) | `app/Livewire/Users/Index.php` | C, R, U, D | `kemahasiswaan` (`UserPolicy`) |
| 15 | Manajemen kegiatan/acara pengurus: daftar, tambah, ubah, hapus, detail, daftar peserta, batalkan registrasi peserta | `app/Livewire/Pengurus/Kegiatan/*`, `app/Actions/Kegiatan/*` | C, R, U, D | `pengurus_ukm` dengan `ukm_id` |
| 16 | Katalog kegiatan untuk mahasiswa: lihat detail, daftar, batalkan | `app/Livewire/Mahasiswa/Kegiatan/KatalogKegiatan.php`, `PendaftaranKegiatan.php`, `App\Actions\Kegiatan\DaftarKegiatan` | R, C, U | `mahasiswa` tanpa jabatan |
| 17 | Tiket saya: daftar tiket + detail tiket dengan QR | `app/Livewire/Mahasiswa/DaftarTiket.php`, `DetailTiket.php`, `app/Policies/TiketKegiatanPolicy.php`, `resources/js/qrcode` (`qrcode` npm) | R | `mahasiswa` tanpa jabatan, hanya tiket miliknya |
| 18 | Daftar acara untuk presensi (jumlah terdaftar & hadir) | `app/Livewire/Pengurus/PresensiIndex.php` | R | `pengurus_ukm` dengan `ukm_id` |
| 19 | Presensi: check-in kode tiket / pindai QR, terbitkan tiket, rekap & filter hadir | `app/Livewire/Pengurus/PresensiKegiatan.php`, `app/Services/TiketPresensiService.php`, `resources/js/pemindai-qr.js`, Gate `kelola-presensi` | C (presensi, tiket), R | `pengurus_ukm` UKM penyelenggara |
| 20 | Unduh dokumen SK UKM (disk privat) | `routes/web.php` route `ukm.sk.show` | R | `kemahasiswaan` atau pengurus UKM terkait |
| 21 | Pengaturan akun: profil (termasuk foto), tampilan, keamanan (2FA/passkey) | `routes/settings.php`, `resources/views/pages/settings/*`, `tests/Feature/Settings/*` | R, U | User login |

---

## 5. Autentikasi dan hak akses

Sumber: `config/auth.php`, `config/fortify.php`, `app/Providers/FortifyServiceProvider.php`, `app/Models/User.php`, `app/Policies/*`, `bootstrap/app.php`, `routes/web.php`.

- **Mekanisme**: session-based (guard `web`, driver `session`, provider `eloquent` → `App\Models\User`). **Tidak ada JWT dan tidak ada API token** (`config/auth.php` hanya punya guard `web`; Sanctum/Passport tidak ada di `composer.json`). Session disimpan di database (`SESSION_DRIVER=database`).
- **Library auth**: Laravel Fortify. Fitur aktif (`config/fortify.php`): `registration`, `resetPasswords`, `emailVerification`, `twoFactorAuthentication` (confirm + confirmPassword), `passkeys` (confirmPassword).
- **Login kustom**: `Fortify::authenticateUsing()` di `app/Providers/FortifyServiceProvider.php` — email di-lowercase/trim, lalu cek `isActive()` dan `Hash::check`. Akun nonaktif tidak bisa login.
- **Rate limit**: login 5/menit per email+IP, two-factor 5/menit, passkeys 10/menit, verifikasi kode email `throttle:6,1` (`routes/web.php`).
- **Verifikasi email**: wajib (`User implements MustVerifyEmail`); Fortify link diganti kode 6 digit (`User::sendEmailVerificationNotification`), hash disimpan di `users.email_verification_code`, berlaku 10 menit, maksimal 5 percobaan (`User::MAKS_PERCOBAAN_KODE`), percobaan dihitung di cache.
- **Middleware kustom** (`bootstrap/app.php`): alias `account.active` → `EnsureActiveAccount` (logout paksa bila `akun_aktif = false`), alias `password.ready` → `RequirePasswordChange` (redirect ke `account.password.change` bila `wajib_ganti_password`).
- **Grup route terproteksi** (`routes/web.php`): `auth`, `account.active`, `verified`, `password.ready`.

**Tabel user**: `users`. **Kolom role**: `users.role` enum `mahasiswa` | `pengurus_ukm` | `kemahasiswaan` (default `mahasiswa`). Jabatan internal UKM: `users.jabatan_ukm` enum `ketua` | `inti` | `divisi` (nullable).

**Role efektif** (`app/Models/User.php`):

| Peran | Cara ditentukan |
| --- | --- |
| Mahasiswa murni | `isMahasiswaMurni()` = `isMahasiswa()` dan **bukan** `isPengurusUkm()` |
| Mahasiswa | `role` = `mahasiswa` atau `pengurus_ukm`, akun aktif |
| Pengurus UKM | `role` = `pengurus_ukm` **atau** (`role` ≠ kemahasiswaan dan `ukm_id` ≠ null dan `jabatan_ukm` ≠ null), akun aktif |
| Ketua UKM | `isPengurusUkm()` dan `jabatan_ukm = ketua` dan (opsional) `ukm_id` cocok dengan UKM |
| Pengurus Inti | `jabatan_ukm = inti` (`canManageTeam()` = pengurus inti + akun aktif) |
| Pengurus Divisi | `jabatan_ukm = divisi` |
| Kemahasiswaan | `role` = `kemahasiswaan` dan akun aktif |

**Di mana dicek**:

| Lokasi | Isi |
| --- | --- |
| `app/Policies/UkmPolicy.php` | `viewCatalog` (mahasiswa), `viewAny`/`create`/`toggleStatus`/`delete` (kemahasiswaan), `update` (kemahasiswaan atau Ketua UKM terkait), `view` (semua akun aktif) |
| `app/Policies/UserPolicy.php` | `viewAny`/`create` (kemahasiswaan), `manageTeam` (`canManageTeam()`), `view`/`update` (kemahasiswaan atau diri sendiri), `delete` (kemahasiswaan, bukan diri sendiri) |
| `app/Policies/TiketKegiatanPolicy.php` | `view` — hanya mahasiswa murni dan pemilik tiket |
| `app/Providers/AppServiceProvider.php` | Gate `kelola-presensi` — pengurus UKM dengan `ukm_id` = UKM kegiatan |
| `app/Livewire/**::mount()` | `authorize()` atau `abort_unless()` per komponen (mis. `ManajemenKegiatan::penggunaAktif()`, `PresensiIndex::mount`, `Kemahasiswaan\PengajuanAnggota::mount`) |
| `app/Actions/Kegiatan/*` | `abort_unless($user->isPengurusUkm() && $user->ukm_id !== null, 403)` |
| `app/Services/TiketPresensiService.php` | cek pengurus berasal dari UKM penyelenggara |
| `routes/web.php` | route `ukm/{ukm}/sk` cek `isKemahasiswaan()` atau `ukm_id` sama |

Tidak ditemukan pemakaian `@can`/middleware `role:`; semua otorisasi lewat policy, gate, dan cek di komponen/action.

---

## 6. Endpoint atau API yang sudah ada

Sumber: `routes/web.php`, `routes/settings.php`, `bootstrap/app.php`. **Tidak ada route `api/*`** (`bootstrap/app.php` hanya mendaftarkan `web` dan `commands`; health di `/up`). Semua interaksi data lewat Livewire (POST ke endpoint Livewire internal) atau form biasa.

### 6.1 Route web

| Method | Path | Name | Fungsi | Login | Request body | Response |
| --- | --- | --- | --- | --- | --- | --- |
| GET | `/` | `home` | Landing page + direktori UKM aktif + statistik | Tidak | – | HTML |
| GET | `/dashboard` | `dashboard` | Dashboard per peran | Ya | – | HTML |
| GET | `/katalog-ukm` | `ukm.catalog` | Katalog UKM | Ya | – | HTML |
| GET | `/pendaftaran-anggota` | `pendaftaran-anggota.create` | Form + riwayat pengajuan anggota | Ya | – | HTML |
| GET | `/pengurus/pengajuan-anggota` | `pengurus.pengajuan-anggota` | Daftar pengajuan UKM sendiri | Ya (pengurus) | – | HTML |
| GET | `/kemahasiswaan/pengajuan-anggota` | `kemahasiswaan.pengajuan-anggota` | Pemantauan lintas UKM | Ya (kemahasiswaan) | – | HTML |
| GET | `/ukm` | `ukm.index` | Kelola data UKM | Ya (kemahasiswaan) | – | HTML |
| GET | `/ukm/profil` | `ukm.profile` | Profil UKM sendiri | Ya (ketua) | – | HTML |
| GET | `/ukm/tim` | `ukm.team` | Divisi & pengurus | Ya (pengurus inti) | – | HTML |
| GET | `/ukm/{ukm}/sk` | `ukm.sk.show` | Unduh dokumen SK (privat) | Ya | – | File / 403 / 404 |
| GET | `/users` | `users.index` | Kelola user & role | Ya (kemahasiswaan) | – | HTML |
| GET | `/kegiatan` | `kegiatan.index` | Redirect sesuai peran ke `/pengurus/kegiatan` atau `/mahasiswa/kegiatan` | Ya | – | 302 / 403 |
| GET | `/pengurus/kegiatan` | `kegiatan.pengurus` | Manajemen kegiatan UKM | Ya (pengurus) | – | HTML |
| GET | `/mahasiswa/kegiatan` | `kegiatan.mahasiswa` | Katalog kegiatan + daftar | Ya | – | HTML |
| GET | `/tiket-saya` | `tiket.index` | Daftar tiket mahasiswa | Ya | – | HTML |
| GET | `/tiket-saya/{kode_tiket}` | `tiket.show` | Detail tiket + QR | Ya (pemilik) | – | HTML / 403 / 404 |
| GET | `/pengurus/presensi` | `pengurus.presensi.index` | Daftar acara untuk presensi | Ya (pengurus) | – | HTML |
| GET | `/pengurus/kegiatan/{kegiatan}/presensi` | `pengurus.kegiatan.presensi` | Check-in & rekap presensi | Ya (pengurus UKM terkait) | – | HTML / 403 |
| GET | `/account/password/change` | `account.password.change` | Form ganti sandi | Ya | – | HTML |
| POST | `/email/verify-code` | `verification.code.verify` | Verifikasi email dengan kode | Ya | `kode` (6 digit) | Redirect `/dashboard?verified=1` atau error validasi |
| GET | `/settings` | – | Redirect ke `settings/profile` | Ya | – | 302 |
| GET | `/settings/profile` | `profile.edit` | Pengaturan profil | Ya | – | HTML |
| GET | `/settings/appearance` | `appearance.edit` | Tema terang/gelap | Ya | – | HTML |
| GET | `/settings/security` | `security.edit` | 2FA & passkey (butuh konfirmasi sandi) | Ya | – | HTML |
| GET | `/.well-known/passkey-endpoints` | `well-known.passkeys` | Metadata endpoint passkey | Tidak | – | JSON `{enroll, manage}` |
| GET | `/up` | – | Health check | Tidak | – | 200 |

### 6.2 Aksi Livewire (dipanggil lewat endpoint internal Livewire)

Sumber: method publik di `app/Livewire/**`. Livewire memakai `POST /livewire/update` (route otomatis paket). Payload berbentuk snapshot + panggilan method, bukan JSON API biasa.

| Komponen | Method publik | Fungsi |
| --- | --- | --- |
| `Ukm\Index` | `openCreateModal`, `openEditModal`, `save`, `openDetailModal`, `confirmDeactivate`, `deactivate`, `confirmActivate`, `activate`, `resetFilters` | CRUD UKM + status |
| `Ukm\Profile` | `save` | Ubah deskripsi & logo UKM |
| `Ukm\Team` | `saveDivision`, `editDivision`, `cancelDivisionEdit`, `deleteDivision`, `findStudent`, `assignExistingStudent`, `createDivisionMember`, `deactivateMember`, `moveMemberToDivision` | Kelola divisi & pengurus |
| `Users\Index` | `openCreateModal`, `openEditModal`, `openDetailModal`, `save`, `toggleAccountStatus`, `confirmDelete`, `deleteUser`, `resetFilters` | CRUD user |
| `Mahasiswa\PendaftaranAnggota` | `ajukan` | Kirim pengajuan anggota |
| `Pengurus\PendaftaranAnggota` | `setFilter`, `terima`, `tolak` | Putuskan pengajuan |
| `Mahasiswa\Kegiatan\KatalogKegiatan` | `lihatDetail`, `tutupDetail`, `daftarKegiatan`, `batalkanRegistrasi` | Katalog + daftar/batal |
| `Pengurus\Kegiatan\ManajemenKegiatan` | `bukaForm`, `tutupForm`, `editKegiatan`, `simpan`, `hapusKegiatan`, `batalkanRegistrasi`, `lihatDetail`, `tutupDetail`, `lihatPeserta`, `tutupPeserta` | CRUD kegiatan + peserta |
| `Pengurus\PresensiKegiatan` | `prosesCheckIn`, `terbitkanTiket` | Presensi & terbit tiket |
| `Account\ChangePassword` | `save` | Ganti sandi |

### 6.3 Route Fortify (didaftarkan otomatis)

Dari `config/fortify.php` (fitur aktif). Daftar pasti path bisa dicek dengan `php artisan route:list`.

| Method | Path (standar Fortify) | Fungsi |
| --- | --- | --- |
| POST | `/login` | Login |
| POST | `/logout` | Logout |
| POST | `/register` | Registrasi |
| POST | `/forgot-password` | Kirim tautan reset |
| POST | `/reset-password` | Simpan sandi baru |
| POST | `/user/email/verification-notification` | Kirim ulang verifikasi (dipakai halaman verifikasi) |
| POST | `/user/two-factor-authentication`, `/user/two-factor-recovery-codes`, `/user/confirm-password` | Kelola 2FA |
| POST | `/user/passkeys`, `/user/passkeys/...` | Kelola passkey |

### 6.4 Yang belum ada

Tidak ditemukan: route `api/*`, token API, endpoint JSON publik, webhook, CORS untuk aplikasi lain.

---

## 7. Akses data

Sumber: seluruh `app/**`, `config/database.php`, `composer.json`.

Aplikasi **memanggil database langsung** dengan Eloquent/Query Builder di sisi server (tidak ada http client ke backend lain). Tidak ada `axios`, `fetch`, service Dart, atau HTTP client di `resources/js` untuk data; JS hanya untuk QR scanner, QR generator, dan passkey.

| Lokasi pemanggilan data | Contoh |
| --- | --- |
| `routes/web.php` | `Ukm::query()`, `Keanggotaan::query()` untuk landing page |
| `app/Livewire/**` | query Eloquent langsung di `render()`/method (mis. `Ukm::query()->withCount(...)`, `RegistrasiKegiatan::query()`) |
| `app/Actions/Kegiatan/*` | `Kegiatan::create`, `Kegiatan::query()->lockForUpdate()`, `RegistrasiKegiatan::create` |
| `app/Services/TiketPresensiService.php` | `TiketKegiatan::firstOrCreate`, `Presensi::create`, transaksi + `lockForUpdate` |
| `app/Models/*` | relasi `hasMany`/`belongsTo`/`hasOne`, `PendaftaranAnggota::terima()` (transaksi) |
| `app/Providers/AppServiceProvider.php` | `DB::prohibitDestructiveCommands()` di produksi |
| `config/database.php` | koneksi `sqlite`, `mysql`, `mariadb`, `pgsql`, `sqlsrv`, `redis` |
| `config/filesystems.php` | disk `local` (`storage/app/private`), `public` (`storage/app/public`), `s3` |

Catatan: `resources/js/pemindai-qr.js` memakai `qr-scanner` untuk membaca QR di browser, lalu mengirim string kode ke komponen Livewire; tidak ada request ke API eksternal.

---

## 8. Data yang paling sering dipertukarkan

Entitas utama yang paling mungkin dipakai untuk integrasi (nama kolom sesuai migrasi):

1. **UKM** — `ukm`: `id`, `nama`, `logo`, `deskripsi`, `visi`, `misi`, `email_kontak`, `nomor_kontak`, `status` (`aktif`/`nonaktif`), `status_pendaftaran_anggota` (`dibuka`/`ditutup`), `pendaftaran_anggota_dibuka_pada`, `pendaftaran_anggota_ditutup_pada`, `sk_nomor`, `sk_tanggal`.
2. **Pengguna** — `users`: `id`, `name`, `email`, `nim`, `role`, `ukm_id`, `jabatan_ukm`, `divisi_ukm_id`, `akun_aktif`, `email_verified_at`, `foto_profil`.
3. **Pengajuan & keanggotaan** — `pendaftaran_anggota`: `id`, `user_id`, `ukm_id`, `jawaban_formulir` (JSON), `status`, `diajukan_pada`, `catatan_pengurus`, `diputuskan_oleh`, `diputuskan_pada`; `keanggotaan`: `id`, `user_id`, `ukm_id`, `pendaftaran_anggota_id`, `tanggal_bergabung`, `status`.
4. **Kegiatan/acara** — `kegiatan`: `id`, `ukm_id`, `nama`, `deskripsi`, `mulai_pada`, `selesai_pada`, `lokasi`, `kapasitas`, `audiens`, `pendaftaran_dibuka_pada`, `pendaftaran_ditutup_pada`, `status`.
5. **Registrasi, tiket, presensi** — `registrasi_kegiatan`: `id`, `kegiatan_id`, `user_id`, `jenis_peserta`, `nama_peserta`, `email_peserta`, `nim`, `status`, `terdaftar_pada`; `tiket_kegiatan`: `kode_tiket`, `status`, `diterbitkan_pada`; `presensi`: `registrasi_kegiatan_id`, `dicatat_oleh`, `hadir_pada`.

---

## 9. Masalah dan risiko

Sumber: pembacaan kode, migrasi, log, dan dokumen handoff.

**Tidak ada TODO/FIXME/HACK di kode aplikasi.** Pencarian hanya menemukan kata TODO di `keterangan.md` (draf desain landing) dan file skill di `.agents/`.

Risiko dan bagian rapuh:

1. **Tidak ada REST API sama sekali.** Semua logika ada di komponen Livewire. Integrasi butuh API baru (controller + resource + auth token), karena layar Livewire tidak bisa dipanggil sebagai JSON dari aplikasi lain.
2. **Tidak ada token API.** Hanya session cookie (`config/auth.php`). Aplikasi mobile/klien lain tidak bisa login tanpa penambahan Sanctum/token.
3. **Constraint khusus MySQL.** CHECK constraints dilewati di driver lain (`2026_10_23_000009`), dan kolom `virtualAs` dipakai di `pendaftaran_anggota` dan `registrasi_kegiatan`. Skema tidak sepenuhnya portabel; produksi harus MySQL ≥ 8.0.16 atau MariaDB ≥ 10.2.1.
4. **Logika keunikan bergantung pada kolom virtual.** `pendaftaran_anggota_aktif_unique` dan `registrasi_kegiatan_*_aktif_unique` adalah satu-satunya penjaga duplikat di level database. Perubahan status harus lewat model/action, jangan SQL manual.
5. **Peserta umum belum punya alur.** `audiens`/`jenis_peserta` mendukung `umum` dan `user_id` nullable, tetapi tidak ada form/endpoint untuk mendaftarkan peserta umum. Jangan menganggapnya berfungsi.
6. **Tiket terbit manual.** Tiket hanya dibuat lewat `terbitkanTiket()` di halaman presensi. Klien yang mengharapkan tiket otomatis setelah mendaftar akan salah asumsi. `DaftarKegiatan` hanya membuat `registrasi_kegiatan`, bukan tiket.
7. **Presensi tanpa kolom status.** Kehadiran = ada/tidaknya baris `presensi`. Tidak ada status "izin"/"alpha"/"terlambat", dan satu registrasi hanya bisa punya satu presensi (unique).
8. **`presensi` dan `tiket_kegiatan` memakai `restrictOnDelete`.** Data tidak bisa dihapus selama ada riwayat. `HapusKegiatan` menolak hapus bila ada registrasi (`app/Actions/Kegiatan/HapusKegiatan.php`). Ini disengaja tetapi membatasi pembersihan data.
9. **Kode tiket adalah rahasia bearer-like.** Siapa pun yang memegang `kode_tiket` bisa dipakai check-in oleh pengurus UKM terkait; tidak ada masa berlaku kode dan tidak ada pembatasan waktu check-in. Detail tiket dijaga policy pemilik, tetapi kode bisa bocor lewat tangkapan layar QR.
10. **Pengurus tidak bisa melihat tiket.** `TiketKegiatanPolicy` dan halaman `DaftarTiket` hanya untuk `isMahasiswaMurni()`, sehingga pengurus tidak punya halaman tiket; semua lewat halaman presensi. Ini konsisten dengan handoff, tetapi perlu diketahui saat integrasi.
11. **`/kegiatan` untuk pengurus tanpa `ukm_id` diarahkan ke katalog mahasiswa**, lalu `KatalogKegiatan` memberi `bolehDaftar = false`. Halaman tampil tanpa aksi. Perilaku membingungkan bila data pengurus tidak lengkap (`routes/web.php`, `app/Livewire/Mahasiswa/Kegiatan/KatalogKegiatan.php`).
12. **`Ukm::pengurus()` memakai OR pada `jabatan_ukm`.** User dengan `role = mahasiswa` tetapi `jabatan_ukm` terisi otomatis dianggap pengurus (`isPengurusUkm()`), dan tidak lagi `isMahasiswaMurni()`. Perubahan data user manual bisa mengubah hak akses tanpa disadari (`app/Models/User.php`).
13. **Daftar kegiatan tidak dipaginasi.** `ManajemenKegiatan::render()`, `KatalogKegiatan::render()`, `PresensiIndex::render()` memakai `->get()`. Jumlah besar akan membebani memori/HTML.
14. **Komponen Livewire berisi query di `render()`** dan beberapa pemanggilan berulang (mis. `Users\Index::render()` memanggil `Ukm::find(...)->divisi()`). Risiko N+1 bila data bertambah.
15. **Ketergantungan pada banyak cek manual.** Otorisasi tersebar di policy, gate, `mount()`, action, dan closure route. Tidak seragam; endpoint API baru harus meniru aturan ini agar tidak bocor.
16. **Konfigurasi email rapuh.** Log 2026-12-12 menunjukkan `MAIL_SCHEME=tls` tidak valid untuk mailer `smtp` (harus `null`/`smtp`/`smtps`). Tanpa mail yang benar, registrasi mandiri tidak bisa diverifikasi.
17. **Akun demo seeder berpassword `password`.** Jangan dijalankan di produksi (`database/seeders/DatabaseSeeder.php`).
18. **Dokumen SK bersifat privat di disk `local`** dan disajikan lewat route dengan cek peran; kalau hosting tidak persisten (tanpa volume), file hilang saat redeploy (`docs/DEPLOY_RAILWAY.md`).
19. **Jumlah tes/klaim kualitas belum diverifikasi pada sesi ini.** Handoff menyebut angka tes lama; jalankan `php artisan test` sebelum menganggap hijau.
20. **Tidak ada pembatasan laju di level API** karena API belum ada; rate limiter hanya untuk login/2FA/passkey/kode email.

---

## 10. Ringkasan untuk diserahkan

- **Tema:** SIP-UKM, sistem informasi pengelolaan UKM (Unit Kegiatan Mahasiswa) Politeknik Negeri Banyuwangi. Project **Web Laravel 13 + Livewire 4 + Flux UI**, database MariaDB/MySQL. Bukan Flutter.
- **Tabel utama (14 tabel aplikasi):** `users`, `ukm`, `divisi_ukm`, `pendaftaran_anggota`, `keanggotaan`, `kegiatan`, `registrasi_kegiatan`, `tiket_kegiatan`, `presensi`, `passkeys`, plus tabel infrastruktur `password_reset_tokens`, `sessions`, `cache`/`cache_locks`, `jobs`/`job_batches`/`failed_jobs`.
- **Relasi inti:** `ukm` → `divisi_ukm`, `users`, `pendaftaran_anggota` → `keanggotaan`, `kegiatan` → `registrasi_kegiatan` → `tiket_kegiatan` + `presensi`.
- **Fitur utama:** direktori & profil UKM, pengajuan keanggotaan + penerimaan, pengelolaan anggota/divisi/pengurus, kegiatan (acara) + pendaftaran peserta, tiket ber-QR, presensi/check-in, administrasi user & role, dashboard per peran, verifikasi email kode 6 digit, 2FA, passkey.
- **Role:** `mahasiswa`, `pengurus_ukm` (jabatan `ketua`/`inti`/`divisi`), `kemahasiswaan`. Cek akses lewat policy (`UkmPolicy`, `UserPolicy`, `TiketKegiatanPolicy`), Gate `kelola-presensi`, middleware `account.active` & `password.ready` (sesuai grup `auth`, `account.active`, `verified`, `password.ready`).
- **Autentikasi:** session cookie (guard `web`), Fortify. Tidak ada JWT/token API.
- **Akses data:** Eloquent langsung di server (Livewire + Action + Service). Tidak ada pemanggilan HTTP ke API lain.
- **Untuk menjadi REST API, perlu dibuat:** (1) route `api.php` + controller JSON; (2) autentikasi token (mis. Sanctum) untuk klien non-browser; (3) API Resource/DTO untuk `ukm`, `users`, `kegiatan`, `registrasi_kegiatan`, `tiket_kegiatan`, `presensi`, `pendaftaran_anggota`; (4) pemindahan logika dari komponen Livewire ke Action/Service yang sudah ada (`App\Actions\Kegiatan`, `TiketPresensiService`); (5) penegakan aturan akses yang sama di setiap endpoint; (6) pagination dan filter pada daftar kegiatan; (7) penanganan error validasi yang konsisten (`422`); (8) rate limit API; (9) endpoint unggah logo/SK bila diperlukan; (10) dokumentasi OpenAPI.
- **Perlu dicek sebelum integrasi:** alur peserta `umum` (belum ada), status tes terbaru, dan koneksi database lokal (log mencatat MariaDB `127.0.0.1:3306` tidak aktif pada 2026-12-12).
