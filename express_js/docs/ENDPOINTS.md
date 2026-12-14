# Kontrak Endpoint SIP-UKM Express

Base URL Android Emulator: `http://10.0.2.2:3000/api`
Base URL lokal: `http://127.0.0.1:3000/api`
Dokumentasi Swagger UI: `http://127.0.0.1:3000/docs` (sumber: `../openapi_sip_ukm.yaml`)

## Public
- `GET /health`
- `POST /auth/login`
- `GET /ukm`
- `GET /ukm/:id`
- `GET /ukm/:id/divisi`
- `GET /ukm/:id/kegiatan`
- `GET /kegiatan`
- `GET /kegiatan/:id`

## Bearer Token
- `POST /auth/logout`
- `GET /auth/me`
- `POST /pendaftaran-anggota`
- `GET /pendaftaran-anggota/saya`
- `GET /pendaftaran-anggota/:id`
- `POST /registrasi-kegiatan`
- `GET /registrasi-kegiatan/saya`
- `GET /tiket`
- `GET /tiket/:kode`
- `GET /profil`
- `PUT /profil`

## Bearer Token, role `kemahasiswaan`
- `POST /ukm`
- `PUT /ukm/:id`
- `DELETE /ukm/:id` (409 bila UKM masih punya data terkait)

## Field penting
- Login: `email`, `password`
- UKM: `nama`, `deskripsi`, `visi`, `misi`, `email_kontak`, `nomor_kontak`, `status`, `status_pendaftaran_anggota`
- Pengajuan anggota: `ukm_id`, `jawaban_formulir` (JSON object)
- Registrasi kegiatan: `kegiatan_id`
- Update profil: `name`

Role pengguna: `mahasiswa`, `pengurus_ukm`, `kemahasiswaan`.

Semua respons menggunakan pembungkus `success`, `message`, dan `data`.
