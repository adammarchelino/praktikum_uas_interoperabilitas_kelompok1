/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-12.0.2-MariaDB, for Win64 (AMD64)
--
-- Host: 127.0.0.1    Database: sip_ukm
-- ------------------------------------------------------
-- Server version	12.0.2-MariaDB-log

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` bigint(20) NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `cache` VALUES
('sip-ukm-cache-e8b5c6270e4406652e5757bbcb7d7e0a','i:1;',1797289204),
('sip-ukm-cache-e8b5c6270e4406652e5757bbcb7d7e0a:timer','i:1797289204;',1797289204),
('sip-ukm-cache-integrasi-api:token:166','s:172:\"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOjE2Niwicm9sZSI6ImtlbWFoYXNpc3dhYW4iLCJpYXQiOjE3OTcyODkxNDksImV4cCI6MTc5NzMxNzk0OX0.HanLPkpJlgYO3p_3UPRJ-6CCGKcgnQL_xNeQCMQaHYg\";',1797292149),
('sip-ukm-cache-integrasi-api:token:tamu','s:172:\"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOjE2Niwicm9sZSI6ImtlbWFoYXNpc3dhYW4iLCJpYXQiOjE3OTcyODg4MTUsImV4cCI6MTc5NzMxNzYxNX0.2nI0pc6nANtyjF6fRTZFIbxgtXkhZRTiwdhW1pv41q4\";',1797291816);
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` bigint(20) NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `divisi_ukm`
--

DROP TABLE IF EXISTS `divisi_ukm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `divisi_ukm` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `ukm_id` bigint(20) unsigned NOT NULL,
  `nama` varchar(100) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `divisi_ukm_ukm_id_nama_unique` (`ukm_id`,`nama`),
  CONSTRAINT `divisi_ukm_ukm_id_foreign` FOREIGN KEY (`ukm_id`) REFERENCES `ukm` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `divisi_ukm`
--

LOCK TABLES `divisi_ukm` WRITE;
/*!40000 ALTER TABLE `divisi_ukm` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `divisi_ukm` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) NOT NULL,
  `connection` varchar(255) NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job_batches`
--

LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) unsigned NOT NULL,
  `reserved_at` int(10) unsigned DEFAULT NULL,
  `available_at` int(10) unsigned NOT NULL,
  `created_at` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `keanggotaan`
--

DROP TABLE IF EXISTS `keanggotaan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `keanggotaan` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `ukm_id` bigint(20) unsigned NOT NULL,
  `pendaftaran_anggota_id` bigint(20) unsigned NOT NULL,
  `tanggal_bergabung` date NOT NULL,
  `status` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `keanggotaan_user_ukm_unique` (`user_id`,`ukm_id`),
  UNIQUE KEY `keanggotaan_pendaftaran_anggota_id_unique` (`pendaftaran_anggota_id`),
  KEY `keanggotaan_ukm_id_status_index` (`ukm_id`,`status`),
  CONSTRAINT `keanggotaan_pendaftaran_anggota_id_foreign` FOREIGN KEY (`pendaftaran_anggota_id`) REFERENCES `pendaftaran_anggota` (`id`),
  CONSTRAINT `keanggotaan_ukm_id_foreign` FOREIGN KEY (`ukm_id`) REFERENCES `ukm` (`id`),
  CONSTRAINT `keanggotaan_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `keanggotaan`
--

LOCK TABLES `keanggotaan` WRITE;
/*!40000 ALTER TABLE `keanggotaan` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `keanggotaan` VALUES
(11,167,88,21,'2026-12-09','aktif','2026-12-14 15:50:44','2026-12-14 15:50:44');
/*!40000 ALTER TABLE `keanggotaan` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `kegiatan`
--

DROP TABLE IF EXISTS `kegiatan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `kegiatan` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `ukm_id` bigint(20) unsigned NOT NULL,
  `nama` varchar(150) NOT NULL,
  `deskripsi` text NOT NULL,
  `mulai_pada` datetime NOT NULL,
  `selesai_pada` datetime NOT NULL,
  `lokasi` varchar(255) NOT NULL,
  `kapasitas` int(10) unsigned NOT NULL,
  `audiens` enum('mahasiswa_poliwangi','umum') NOT NULL,
  `pendaftaran_dibuka_pada` datetime DEFAULT NULL,
  `pendaftaran_ditutup_pada` datetime DEFAULT NULL,
  `status` enum('draf','dipublikasikan','dibatalkan','selesai') NOT NULL DEFAULT 'draf',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kegiatan_ukm_status_mulai_index` (`ukm_id`,`status`,`mulai_pada`),
  CONSTRAINT `kegiatan_ukm_id_foreign` FOREIGN KEY (`ukm_id`) REFERENCES `ukm` (`id`),
  CONSTRAINT `kegiatan_capacity_positive_check` CHECK (`kapasitas` > 0),
  CONSTRAINT `kegiatan_time_order_check` CHECK (`selesai_pada` > `mulai_pada`),
  CONSTRAINT `kegiatan_registration_window_check` CHECK (`pendaftaran_dibuka_pada` is null or `pendaftaran_ditutup_pada` is null or `pendaftaran_ditutup_pada` > `pendaftaran_dibuka_pada`)
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kegiatan`
--

LOCK TABLES `kegiatan` WRITE;
/*!40000 ALTER TABLE `kegiatan` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `kegiatan` VALUES
(38,88,'Pelatihan Dasar Pecinta Alam','Kegiatan pelatihan dasar untuk calon anggota.','2026-12-28 22:50:44','2026-12-29 04:50:44','Politeknik Negeri Banyuwangi',40,'mahasiswa_poliwangi','2026-12-14 22:50:44','2026-12-21 22:50:44','dipublikasikan','2026-12-14 15:50:44','2026-12-14 15:50:44');
/*!40000 ALTER TABLE `kegiatan` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `migrations` VALUES
(1,'0001_01_01_000000_create_users_table',1),
(2,'0001_01_01_000001_create_cache_table',1),
(3,'0001_01_01_000002_create_jobs_table',1),
(4,'2024_01_01_000000_create_passkeys_table',1),
(5,'2025_08_14_170933_add_two_factor_columns_to_users_table',1),
(6,'2026_10_23_000001_create_ukm_table',1),
(7,'2026_10_23_000002_add_sip_ukm_columns_to_users_table',1),
(8,'2026_10_23_000003_create_pendaftaran_anggota_table',1),
(9,'2026_10_23_000004_create_keanggotaan_table',1),
(10,'2026_10_23_000005_create_kegiatan_table',1),
(11,'2026_10_23_000006_create_registrasi_kegiatan_table',1),
(12,'2026_10_23_000007_create_tiket_kegiatan_table',1),
(13,'2026_10_23_000008_create_presensi_table',1),
(14,'2026_10_23_000009_add_sip_ukm_check_constraints',1),
(15,'2026_11_19_000001_create_divisi_ukm_and_extend_user_access',1),
(16,'2026_11_20_000001_add_foto_profil_to_users_table',1),
(17,'2026_12_02_000001_add_email_verification_code_to_users_table',1),
(18,'2026_12_02_000002_add_sk_document_to_ukm_table',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `passkeys`
--

DROP TABLE IF EXISTS `passkeys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `passkeys` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `credential_id` varchar(255) NOT NULL,
  `credential` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`credential`)),
  `last_used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `passkeys_credential_id_unique` (`credential_id`),
  KEY `passkeys_user_id_index` (`user_id`),
  CONSTRAINT `passkeys_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `passkeys`
--

LOCK TABLES `passkeys` WRITE;
/*!40000 ALTER TABLE `passkeys` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `passkeys` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `pendaftaran_anggota`
--

DROP TABLE IF EXISTS `pendaftaran_anggota`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pendaftaran_anggota` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `ukm_id` bigint(20) unsigned NOT NULL,
  `jawaban_formulir` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`jawaban_formulir`)),
  `status` enum('pending','diterima','ditolak') NOT NULL DEFAULT 'pending',
  `diajukan_pada` datetime NOT NULL,
  `catatan_pengurus` text DEFAULT NULL,
  `diputuskan_oleh` bigint(20) unsigned DEFAULT NULL,
  `diputuskan_pada` datetime DEFAULT NULL,
  `pengajuan_aktif_key` tinyint(3) unsigned GENERATED ALWAYS AS (case when `status` in ('pending','diterima') then 1 else NULL end) VIRTUAL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pendaftaran_anggota_aktif_unique` (`user_id`,`ukm_id`,`pengajuan_aktif_key`),
  KEY `pendaftaran_anggota_diputuskan_oleh_foreign` (`diputuskan_oleh`),
  KEY `pendaftaran_anggota_user_id_status_index` (`user_id`,`status`),
  KEY `pendaftaran_anggota_ukm_status_waktu_index` (`ukm_id`,`status`,`diajukan_pada`),
  CONSTRAINT `pendaftaran_anggota_diputuskan_oleh_foreign` FOREIGN KEY (`diputuskan_oleh`) REFERENCES `users` (`id`),
  CONSTRAINT `pendaftaran_anggota_ukm_id_foreign` FOREIGN KEY (`ukm_id`) REFERENCES `ukm` (`id`),
  CONSTRAINT `pendaftaran_anggota_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pendaftaran_anggota`
--

LOCK TABLES `pendaftaran_anggota` WRITE;
/*!40000 ALTER TABLE `pendaftaran_anggota` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `pendaftaran_anggota` VALUES
(21,167,88,'{\"alasan\":\"Ingin belajar kegiatan alam terbuka.\"}','diterima','2026-12-07 22:50:44','Diterima untuk periode uji.',168,'2026-12-09 22:50:44',1,'2026-12-14 15:50:44','2026-12-14 15:50:44');
/*!40000 ALTER TABLE `pendaftaran_anggota` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `presensi`
--

DROP TABLE IF EXISTS `presensi`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `presensi` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `registrasi_kegiatan_id` bigint(20) unsigned NOT NULL,
  `dicatat_oleh` bigint(20) unsigned NOT NULL,
  `hadir_pada` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `presensi_registrasi_kegiatan_id_unique` (`registrasi_kegiatan_id`),
  KEY `presensi_dicatat_oleh_index` (`dicatat_oleh`),
  CONSTRAINT `presensi_dicatat_oleh_foreign` FOREIGN KEY (`dicatat_oleh`) REFERENCES `users` (`id`),
  CONSTRAINT `presensi_registrasi_kegiatan_id_foreign` FOREIGN KEY (`registrasi_kegiatan_id`) REFERENCES `registrasi_kegiatan` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `presensi`
--

LOCK TABLES `presensi` WRITE;
/*!40000 ALTER TABLE `presensi` DISABLE KEYS */;
set autocommit=0;
/*!40000 ALTER TABLE `presensi` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `registrasi_kegiatan`
--

DROP TABLE IF EXISTS `registrasi_kegiatan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `registrasi_kegiatan` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `kegiatan_id` bigint(20) unsigned NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `jenis_peserta` enum('mahasiswa_poliwangi','umum') NOT NULL,
  `nama_peserta` varchar(150) NOT NULL,
  `email_peserta` varchar(255) NOT NULL,
  `nomor_kontak` varchar(30) DEFAULT NULL,
  `nim` varchar(20) DEFAULT NULL,
  `status` enum('terdaftar','dibatalkan') NOT NULL DEFAULT 'terdaftar',
  `terdaftar_pada` datetime NOT NULL,
  `user_aktif_key` bigint(20) unsigned GENERATED ALWAYS AS (case when `status` = 'terdaftar' and `user_id` is not null then `user_id` else NULL end) VIRTUAL,
  `email_aktif_key` varchar(255) GENERATED ALWAYS AS (case when `status` = 'terdaftar' and `user_id` is null then lcase(trim(`email_peserta`)) else NULL end) VIRTUAL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `registrasi_kegiatan_user_aktif_unique` (`kegiatan_id`,`user_aktif_key`),
  UNIQUE KEY `registrasi_kegiatan_email_aktif_unique` (`kegiatan_id`,`email_aktif_key`),
  KEY `registrasi_kegiatan_kegiatan_status_index` (`kegiatan_id`,`status`),
  KEY `registrasi_kegiatan_user_id_index` (`user_id`),
  CONSTRAINT `registrasi_kegiatan_kegiatan_id_foreign` FOREIGN KEY (`kegiatan_id`) REFERENCES `kegiatan` (`id`),
  CONSTRAINT `registrasi_kegiatan_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registrasi_kegiatan`
--

LOCK TABLES `registrasi_kegiatan` WRITE;
/*!40000 ALTER TABLE `registrasi_kegiatan` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `registrasi_kegiatan` VALUES
(28,38,167,'mahasiswa_poliwangi','Test User','mahasiswa@example.test',NULL,'2026000001','terdaftar','2026-12-14 22:50:44',167,NULL,'2026-12-14 15:50:44','2026-12-14 15:50:44');
/*!40000 ALTER TABLE `registrasi_kegiatan` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `sessions` VALUES
('OJarIMekWtFMvDF8ouMfEQR4vCKD9KQXxOPfIIoW',166,'127.0.0.1','curl/8.22.0','eyJfdG9rZW4iOiJVWUxaOE9sU2o1UFE4ZDVMYVVCZzFQOXBPRDQ1NmZaWXk4amJ2cmREIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9pbnRlZ3Jhc2lcL3VrbSIsInJvdXRlIjoiaW50ZWdyYXNpLnVrbSJ9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX0sImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjoxNjYsInBhc3N3b3JkX2hhc2hfd2ViIjoiNTI4M2QxZDJjMjg0MjkwMWZlODFhYzM5NjU1MmJiZmM2YWI2NDBiZDBjYTM5OWVkMzg3MjAwOGQ0YmU5YTBlYiJ9',1797289220);
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `tiket_kegiatan`
--

DROP TABLE IF EXISTS `tiket_kegiatan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tiket_kegiatan` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `registrasi_kegiatan_id` bigint(20) unsigned NOT NULL,
  `kode_tiket` varchar(64) NOT NULL,
  `diterbitkan_pada` datetime NOT NULL,
  `status` enum('aktif','dibatalkan') NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tiket_kegiatan_registrasi_kegiatan_id_unique` (`registrasi_kegiatan_id`),
  UNIQUE KEY `tiket_kegiatan_kode_tiket_unique` (`kode_tiket`),
  KEY `tiket_kegiatan_status_index` (`status`),
  CONSTRAINT `tiket_kegiatan_registrasi_kegiatan_id_foreign` FOREIGN KEY (`registrasi_kegiatan_id`) REFERENCES `registrasi_kegiatan` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tiket_kegiatan`
--

LOCK TABLES `tiket_kegiatan` WRITE;
/*!40000 ALTER TABLE `tiket_kegiatan` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `tiket_kegiatan` VALUES
(17,28,'bFaeysiG5DYkqbINVCM2r9y9z9tzlojTY6pzEuQwKuUzQfsa','2026-12-14 22:50:44','aktif','2026-12-14 15:50:44','2026-12-14 15:50:44');
/*!40000 ALTER TABLE `tiket_kegiatan` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `ukm`
--

DROP TABLE IF EXISTS `ukm`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ukm` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `nama` varchar(150) NOT NULL,
  `logo` varchar(255) DEFAULT NULL,
  `sk_path` varchar(255) DEFAULT NULL,
  `sk_nomor` varchar(100) DEFAULT NULL,
  `sk_tanggal` date DEFAULT NULL,
  `deskripsi` text NOT NULL,
  `visi` text DEFAULT NULL,
  `misi` text DEFAULT NULL,
  `email_kontak` varchar(255) DEFAULT NULL,
  `nomor_kontak` varchar(30) DEFAULT NULL,
  `status` enum('aktif','nonaktif') NOT NULL DEFAULT 'nonaktif',
  `status_pendaftaran_anggota` enum('dibuka','ditutup') NOT NULL DEFAULT 'ditutup',
  `pendaftaran_anggota_dibuka_pada` datetime DEFAULT NULL,
  `pendaftaran_anggota_ditutup_pada` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ukm_nama_index` (`nama`),
  KEY `ukm_status_index` (`status`),
  CONSTRAINT `ukm_oprec_window_check` CHECK (`pendaftaran_anggota_dibuka_pada` is null or `pendaftaran_anggota_ditutup_pada` is null or `pendaftaran_anggota_ditutup_pada` > `pendaftaran_anggota_dibuka_pada`)
) ENGINE=InnoDB AUTO_INCREMENT=96 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ukm`
--

LOCK TABLES `ukm` WRITE;
/*!40000 ALTER TABLE `ukm` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `ukm` VALUES
(84,'UKM Geniwangi',NULL,NULL,NULL,NULL,'Wadah bagi mahasiswa untuk menyalurkan dan mengembangkan bakat di bidang seni rupa, suara, musik, tari, teater, dan kebudayaan.',NULL,NULL,NULL,NULL,'aktif','dibuka','2026-12-15 06:00:08',NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(85,'UKM Ikatan Mahasiswa Muslim (IMAM)',NULL,NULL,NULL,NULL,'Unit kegiatan kerohanian Islam yang berfokus pada pembinaan karakter, dakwah, pendidikan keagamaan, serta keikutsertaan dalam ajang perlombaan Islami tingkat nasional.',NULL,NULL,NULL,NULL,'nonaktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(86,'UKM Kewirausahaan',NULL,NULL,NULL,NULL,'Fokus pada pengembangan jiwa bisnis, pelatihan kewirausahaan, dan inkubasi rintisan usaha bagi mahasiswa.',NULL,NULL,NULL,NULL,'aktif','dibuka','2026-12-15 06:00:08',NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(87,'UKM Korps Sukarela (KSR)',NULL,NULL,NULL,NULL,'Unit yang bergerak di bidang kemanusiaan, kesehatan, penanganan medis darurat, serta pelayanan sosial (bekerjasama dengan Palang Merah Indonesia).',NULL,NULL,NULL,NULL,'nonaktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(88,'UKM Mahasiswa Penggiat Alam (Mapala)',NULL,NULL,NULL,NULL,'Wadah bagi mahasiswa pecinta alam yang aktif dalam kegiatan petualangan alam bebas, konservasi lingkungan, mitigasi bencana, dan penjelajahan.',NULL,NULL,NULL,NULL,'aktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(89,'UKM Riset dan Pengabdian Berdampak (RPB)',NULL,NULL,NULL,NULL,'Fokus pada kegiatan penelitian ilmiah, inovasi teknologi, penulisan karya tulis, serta program pengabdian kepada masyarakat.',NULL,NULL,NULL,NULL,'nonaktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(90,'UKM Olahraga',NULL,NULL,NULL,NULL,'Menjadi wadah pembinaan dan penyaluran minat bakat di berbagai cabang olahraga (seperti sepak bola, bulu tangkis, bola voli, basket, pencak silat/taekwondo, dll.).',NULL,NULL,NULL,NULL,'aktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(91,'UKM Racana Prabu Tawang Alun – Sritanjung',NULL,NULL,NULL,NULL,'Gugus depan gerakan Pramuka di lingkungan kampus Poliwangi untuk putra dan putri.',NULL,NULL,NULL,NULL,'nonaktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(92,'UKM Resimen Mahasiswa (Menwa)',NULL,NULL,NULL,NULL,'Satuan kegiatan mahasiswa yang berfokus pada bela negara, kedisiplinan, keamanan kampus, serta wawasan kebangsaan.',NULL,NULL,NULL,NULL,'nonaktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43'),
(93,'UKM LENTERA (Language, Ethnicity, Nusantara, and Transnational Awareness)',NULL,NULL,NULL,NULL,'Fokus pada pengembangan kapasitas bahasa asing, apresiasi budaya nusantara, serta wawasan internasional.',NULL,NULL,NULL,NULL,'nonaktif','ditutup',NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43');
/*!40000 ALTER TABLE `ukm` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `foto_profil` varchar(255) DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `email_verification_code` varchar(255) DEFAULT NULL,
  `email_verification_code_expires_at` datetime DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `two_factor_secret` text DEFAULT NULL,
  `two_factor_recovery_codes` text DEFAULT NULL,
  `two_factor_confirmed_at` timestamp NULL DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `nim` varchar(20) DEFAULT NULL,
  `role` enum('mahasiswa','pengurus_ukm','kemahasiswaan') NOT NULL DEFAULT 'mahasiswa',
  `akun_aktif` tinyint(1) NOT NULL DEFAULT 1,
  `jabatan_ukm` enum('ketua','inti','divisi') DEFAULT NULL,
  `ukm_id` bigint(20) unsigned DEFAULT NULL,
  `divisi_ukm_id` bigint(20) unsigned DEFAULT NULL,
  `wajib_ganti_password` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_nim_unique` (`nim`),
  KEY `users_role_ukm_id_index` (`role`,`ukm_id`),
  KEY `users_role_index` (`role`),
  KEY `users_divisi_ukm_id_foreign` (`divisi_ukm_id`),
  KEY `users_ukm_jabatan_aktif_index` (`ukm_id`,`jabatan_ukm`,`akun_aktif`),
  KEY `users_akun_aktif_index` (`akun_aktif`),
  CONSTRAINT `users_divisi_ukm_id_foreign` FOREIGN KEY (`divisi_ukm_id`) REFERENCES `divisi_ukm` (`id`),
  CONSTRAINT `users_ukm_id_foreign` FOREIGN KEY (`ukm_id`) REFERENCES `ukm` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=169 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
set autocommit=0;
INSERT INTO `users` VALUES
(165,'Test User','test@example.com',NULL,'2026-12-14 15:50:43',NULL,NULL,'$2y$12$e26Vzoc9cjfY8J5Z7g0n5e42XbFsn/YjjD0Od4gmp6TyqHbXrnYGK',NULL,NULL,NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43',NULL,'mahasiswa',1,NULL,NULL,NULL,0),
(166,'Admin Kemahasiswaan','kemahasiswaan@example.test',NULL,'2026-12-14 15:50:43',NULL,NULL,'$2y$12$/s5vB6u3./Pk8MmjLpmsY.xI1Vl9Qut5Nggi0Wz9Ni9v8swdvh5TS',NULL,NULL,NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43',NULL,'kemahasiswaan',1,NULL,NULL,NULL,0),
(167,'Test User','mahasiswa@example.test',NULL,'2026-12-14 15:50:43',NULL,NULL,'$2y$12$dbqnCmJor4JT7nDcgPom9.ZguT3DIE6dMfdz/byhKO2bSAf3.jtP.',NULL,NULL,NULL,NULL,'2026-12-14 15:50:43','2026-12-14 15:50:43','2026000001','mahasiswa',1,NULL,NULL,NULL,0),
(168,'Pengurus UKM Alam','pengurus.alam@example.test',NULL,NULL,NULL,NULL,'$2y$12$TgkpK2tnHIdPRtAlI/DMlOzspxxijmLmlxzaV6mPF/xpBH5YcDfqm',NULL,NULL,NULL,NULL,'2026-12-14 15:50:44','2026-12-14 15:50:44',NULL,'pengurus_ukm',1,NULL,88,NULL,0);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
commit;

--
-- Dumping routines for database 'sip_ukm'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-12-15  6:00:32
