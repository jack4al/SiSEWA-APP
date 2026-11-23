-- ==============================================================================
-- SISEWA DATABASE SCHEMA (MySQL 8.0+)
-- Dikonversi dari skema SQLite / Drift (app_database.dart) & Sisewa Provider
-- Database Name: sisewa_db
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS `sisewa_db` 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `sisewa_db`;

-- Matikan foreign key check sementara selama pembuatan tabel
SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------------------------
-- 1. TABEL: ORGANISASI (Ormawa Kampus pengelola inventaris)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `organisasi`;
CREATE TABLE `organisasi` (
    `id_organisasi` INT AUTO_INCREMENT PRIMARY KEY,
    `nama_organisasi` VARCHAR(100) NOT NULL,
    `singkatan` VARCHAR(20) NOT NULL,
    `fakultas` VARCHAR(100) NULL,
    `jurusan` VARCHAR(100) NULL,
    `alamat` TEXT NULL,
    `email` VARCHAR(100) NULL,
    `no_telepon` VARCHAR(20) NULL,
    `logo_path` VARCHAR(255) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 2. TABEL: LEVEL (Hak akses pengguna)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `level`;
CREATE TABLE `level` (
    `id_level` INT AUTO_INCREMENT PRIMARY KEY,
    `nama_level` VARCHAR(50) NOT NULL UNIQUE,
    `deskripsi` TEXT NULL,
    `status_record` VARCHAR(20) NOT NULL DEFAULT 'aktif'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 3. TABEL: USERS (Akun pengguna: Super Admin, Admin Ormawa, Civitas)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id_user` INT AUTO_INCREMENT PRIMARY KEY,
    `username` VARCHAR(50) NOT NULL UNIQUE,
    `password_hash` VARCHAR(255) NOT NULL,
    `nama_lengkap` VARCHAR(100) NOT NULL,
    `email` VARCHAR(100) NULL,
    `no_telepon` VARCHAR(20) NULL,
    `role` VARCHAR(30) NOT NULL COMMENT 'admin, admin_ormawa, penyewa',
    `status` VARCHAR(20) NOT NULL DEFAULT 'aktif',
    `last_login` DATETIME NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 4. TABEL: USER_ORGANISASI (Relasi Admin Ormawa ke unit organisasinya)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `user_organisasi`;
CREATE TABLE `user_organisasi` (
    `id_user_organisasi` INT AUTO_INCREMENT PRIMARY KEY,
    `id_user` INT NOT NULL,
    `id_organisasi` INT NOT NULL,
    `jabatan` VARCHAR(100) NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'aktif',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_userorg_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE,
    CONSTRAINT `fk_userorg_organisasi` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 5. TABEL: KATEGORI_BARANG
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `kategori_barang`;
CREATE TABLE `kategori_barang` (
    `id_kategori` INT AUTO_INCREMENT PRIMARY KEY,
    `nama_kategori` VARCHAR(100) NOT NULL,
    `deskripsi` TEXT NULL,
    `status_record` VARCHAR(20) NOT NULL DEFAULT 'aktif',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 6. TABEL: BARANG (Master inventaris peralatan)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `barang`;
CREATE TABLE `barang` (
    `id_barang` INT AUTO_INCREMENT PRIMARY KEY,
    `id_kategori` INT NOT NULL,
    `id_organisasi` INT NOT NULL,
    `nama_barang` VARCHAR(150) NOT NULL,
    `deskripsi` TEXT NULL,
    `foto_barang` VARCHAR(255) NULL,
    `stok_total` INT NOT NULL DEFAULT 0,
    `stok_tersedia` INT NOT NULL DEFAULT 0,
    `kondisi` VARCHAR(50) NOT NULL DEFAULT 'baik' COMMENT 'sangat baik, baik, rusak ringan, rusak berat',
    `status_record` VARCHAR(20) NOT NULL DEFAULT 'aktif',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_barang_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori_barang` (`id_kategori`) ON UPDATE CASCADE,
    CONSTRAINT `fk_barang_organisasi` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 7. TABEL: HARGA_SEWA (Tarif sewa per hari berdasarkan level penyewa)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `harga_sewa`;
CREATE TABLE `harga_sewa` (
    `id_harga` INT AUTO_INCREMENT PRIMARY KEY,
    `id_barang` INT NOT NULL,
    `id_level` INT NOT NULL,
    `harga_per_hari` DECIMAL(12, 2) NOT NULL,
    `diskon` DECIMAL(12, 2) NOT NULL DEFAULT 0,
    `tanggal_berlaku` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status_record` VARCHAR(20) NOT NULL DEFAULT 'aktif',
    CONSTRAINT `fk_harga_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`) ON DELETE CASCADE,
    CONSTRAINT `fk_harga_level` FOREIGN KEY (`id_level`) REFERENCES `level` (`id_level`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 8. TABEL: PEMINJAM (Data lengkap profil civitas/mahasiswa peminjam)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `peminjam`;
CREATE TABLE `peminjam` (
    `id_peminjam` INT AUTO_INCREMENT PRIMARY KEY,
    `id_user` INT NOT NULL,
    `nim` VARCHAR(30) NULL COMMENT 'NIM atau NPM mahasiswa',
    `kelas` VARCHAR(20) NULL,
    `fakultas` VARCHAR(100) NULL,
    `jurusan` VARCHAR(100) NULL,
    `kontak` VARCHAR(30) NULL,
    `email` VARCHAR(100) NULL,
    `alamat` TEXT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'aktif',
    CONSTRAINT `fk_peminjam_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 9. TABEL: PENYEWAAN (Header transaksi sewa barang)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `penyewaan`;
CREATE TABLE `penyewaan` (
    `id_sewa` INT AUTO_INCREMENT PRIMARY KEY,
    `kode_sewa` VARCHAR(50) NOT NULL UNIQUE,
    `id_peminjam` INT NOT NULL,
    `id_organisasi` INT NOT NULL,
    `tanggal_sewa` DATETIME NOT NULL,
    `tanggal_rencana_kembali` DATETIME NOT NULL,
    `tanggal_aktual_kembali` DATETIME NULL,
    `status_penyewaan` VARCHAR(30) NOT NULL DEFAULT 'menunggu' COMMENT 'menunggu, disetujui, aktif, selesai, ditolak, dibatalkan',
    `total_harga` DECIMAL(12, 2) NOT NULL DEFAULT 0,
    `dp` DECIMAL(12, 2) NOT NULL DEFAULT 0,
    `sisa_bayar` DECIMAL(12, 2) NOT NULL DEFAULT 0,
    `catatan` TEXT NULL,
    `id_admin` INT NULL COMMENT 'Admin yang menyetujui/memproses',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_sewa_peminjam` FOREIGN KEY (`id_peminjam`) REFERENCES `peminjam` (`id_peminjam`),
    CONSTRAINT `fk_sewa_organisasi` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`),
    CONSTRAINT `fk_sewa_admin` FOREIGN KEY (`id_admin`) REFERENCES `users` (`id_user`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 10. TABEL: DETAIL_PENYEWAAN (Item barang yang dipinjam dalam transaksi)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `detail_penyewaan`;
CREATE TABLE `detail_penyewaan` (
    `id_detail` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sewa` INT NOT NULL,
    `id_barang` INT NOT NULL,
    `jumlah` INT NOT NULL DEFAULT 1,
    `harga_satuan` DECIMAL(12, 2) NOT NULL,
    `subtotal` DECIMAL(12, 2) NOT NULL,
    `kondisi_saat_pinjam` VARCHAR(100) NULL,
    `catatan` TEXT NULL,
    CONSTRAINT `fk_detail_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE,
    CONSTRAINT `fk_detail_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 11. TABEL: PENGEMBALIAN (Sirkulasi pengembalian barang & kalkulasi denda)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `pengembalian`;
CREATE TABLE `pengembalian` (
    `id_pengembalian` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sewa` INT NOT NULL,
    `tanggal_dikembalikan` DATETIME NOT NULL,
    `status_pengembalian` VARCHAR(30) NOT NULL DEFAULT 'diterima' COMMENT 'menunggu_kembali, diterima, perlu_ganti_rugi',
    `denda` DECIMAL(12, 2) NOT NULL DEFAULT 0,
    `catatan` TEXT NULL,
    `id_admin` INT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_kembali_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE,
    CONSTRAINT `fk_kembali_admin` FOREIGN KEY (`id_admin`) REFERENCES `users` (`id_user`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 12. TABEL: KONDISI_BARANG_KEMBALI (Detail fisik & denda kerusakan pasca-pakai)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `kondisi_barang_kembali`;
CREATE TABLE `kondisi_barang_kembali` (
    `id_kondisi` INT AUTO_INCREMENT PRIMARY KEY,
    `id_pengembalian` INT NOT NULL,
    `id_barang` INT NOT NULL,
    `kondisi` VARCHAR(100) NOT NULL,
    `deskripsi` TEXT NULL,
    `foto_bukti` VARCHAR(255) NULL,
    `biaya_perbaikan` DECIMAL(12, 2) NOT NULL DEFAULT 0,
    CONSTRAINT `fk_kbk_pengembalian` FOREIGN KEY (`id_pengembalian`) REFERENCES `pengembalian` (`id_pengembalian`) ON DELETE CASCADE,
    CONSTRAINT `fk_kbk_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 13. TABEL: PEMBAYARAN (Invoice tagihan, QRIS, & bukti transfer)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `pembayaran`;
CREATE TABLE `pembayaran` (
    `id_pembayaran` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sewa` INT NOT NULL,
    `jenis_pembayaran` VARCHAR(50) NOT NULL COMMENT 'Pelunasan Sewa, Ganti Rugi / Denda, DP',
    `metode_pembayaran` VARCHAR(50) NOT NULL COMMENT 'QRIS Ormawa, Transfer Bank, Tunai',
    `jumlah_bayar` DECIMAL(12, 2) NOT NULL,
    `tanggal_bayar` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status_pembayaran` VARCHAR(30) NOT NULL DEFAULT 'pending' COMMENT 'pending, menunggu_verifikasi, lunas, ditolak, batal',
    `bukti_bayar` VARCHAR(255) NULL,
    `keterangan` TEXT NULL,
    `id_admin` INT NULL COMMENT 'Bendahara / admin verifikator',
    CONSTRAINT `fk_bayar_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE,
    CONSTRAINT `fk_bayar_admin` FOREIGN KEY (`id_admin`) REFERENCES `users` (`id_user`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 14. TABEL: DOKUMEN_PENDUKUNG (KTM, Surat Izin Kegiatan, dll.)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `dokumen_pendukung`;
CREATE TABLE `dokumen_pendukung` (
    `id_dokumen` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sewa` INT NOT NULL,
    `jenis_dokumen` VARCHAR(50) NOT NULL,
    `nama_file` VARCHAR(255) NOT NULL,
    `path_file` VARCHAR(255) NOT NULL,
    `tanggal_upload` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status_verifikasi` VARCHAR(30) NOT NULL DEFAULT 'pending',
    CONSTRAINT `fk_dok_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 15. TABEL: NOTIFIKASI
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `notifikasi`;
CREATE TABLE `notifikasi` (
    `id_notifikasi` INT AUTO_INCREMENT PRIMARY KEY,
    `id_user` INT NOT NULL,
    `judul` VARCHAR(150) NOT NULL,
    `pesan` TEXT NOT NULL,
    `jenis` VARCHAR(30) NOT NULL DEFAULT 'info',
    `status_baca` VARCHAR(20) NOT NULL DEFAULT 'belum',
    `link` VARCHAR(255) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_notif_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 16. TABEL: RIWAYAT_STATUS (Audit log perubahan status sewa)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `riwayat_status`;
CREATE TABLE `riwayat_status` (
    `id_riwayat` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sewa` INT NOT NULL,
    `status_lama` VARCHAR(50) NULL,
    `status_baru` VARCHAR(50) NOT NULL,
    `keterangan` TEXT NULL,
    `id_user` INT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_riwayat_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE,
    CONSTRAINT `fk_riwayat_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 17. TABEL: LOG_AKTIVITAS (Audit log sistem)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `log_aktivitas`;
CREATE TABLE `log_aktivitas` (
    `id_log` INT AUTO_INCREMENT PRIMARY KEY,
    `id_user` INT NULL,
    `aktivitas` VARCHAR(255) NOT NULL,
    `modul` VARCHAR(50) NULL,
    `deskripsi` TEXT NULL,
    `ip_address` VARCHAR(45) NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_log_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 18. TABEL: CHAT_MESSAGE (Fitur pesan konsultasi mahasiswa & ormawa)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `chat_message`;
CREATE TABLE `chat_message` (
    `id_chat` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sender` INT NOT NULL COMMENT 'User pengirim pesan (relasi ke users)',
    `id_receiver` INT NOT NULL COMMENT 'User penerima pesan (relasi ke users)',
    `id_organisasi` INT NULL COMMENT 'Ormawa yang dituju/terkait',
    `id_sewa` INT NULL COMMENT 'Penyewaan terkait (jika konsultasi sewa tertentu)',
    `message` TEXT NOT NULL,
    `status_baca` VARCHAR(20) NOT NULL DEFAULT 'belum' COMMENT 'belum, dibaca',
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_chat_sender` FOREIGN KEY (`id_sender`) REFERENCES `users` (`id_user`) ON DELETE CASCADE,
    CONSTRAINT `fk_chat_receiver` FOREIGN KEY (`id_receiver`) REFERENCES `users` (`id_user`) ON DELETE CASCADE,
    CONSTRAINT `fk_chat_organisasi` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`) ON DELETE SET NULL,
    CONSTRAINT `fk_chat_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Aktifkan kembali pengecekan foreign key
SET FOREIGN_KEY_CHECKS = 1;


-- ==============================================================================
-- SEED DATA DEFAULT (Sesuai dengan database default aplikasi SiSEWA)
-- ==============================================================================

-- 1. Insert Level
INSERT INTO `level` (`id_level`, `nama_level`, `deskripsi`, `status_record`) VALUES
(1, 'admin', 'Super Administrator SISEWA', 'aktif'),
(2, 'admin_ormawa', 'Admin pengelola ormawa', 'aktif'),
(3, 'penyewa', 'Penyewa barang (Civitas Mahasiswa)', 'aktif');

-- 2. Insert Organisasi
INSERT INTO `organisasi` (`id_organisasi`, `nama_organisasi`, `singkatan`, `fakultas`, `email`, `no_telepon`) VALUES
(1, 'Badan Eksekutif Mahasiswa Fakultas Teknik', 'BEM FT', 'Fakultas Teknik', 'bemft@student.upnjatim.ac.id', '081234567890'),
(2, 'Himpunan Mahasiswa Teknik Informatika', 'HMTI', 'Fakultas Ilmu Komputer', 'hmti@student.upnjatim.ac.id', '081234567891'),
(3, 'UKM Multimedia', 'MULTIMEDIA', 'Universitas', 'multimedia@upnjatim.ac.id', '081234567892'),
(4, 'Pramuka Racana', 'PRAMUKA', 'Universitas', 'pramuka@upnjatim.ac.id', '081234567893');

-- 3. Insert Users
INSERT INTO `users` (`id_user`, `username`, `password_hash`, `nama_lengkap`, `email`, `no_telepon`, `role`, `status`) VALUES
(1, 'admin', 'admin123', 'Administrator BEM FT', 'bemft@student.upnjatim.ac.id', '081234567890', 'admin_ormawa', 'aktif'),
(2, 'superadmin', 'super123', 'Administrator Utama SISEWA', 'sisewa.admin@upnjatim.ac.id', '081122334455', 'admin', 'aktif'),
(3, 'civitas', 'civitas123', 'Fajar Ramadhan', '2110631170012@student.upnjatim.ac.id', '081398765432', 'penyewa', 'aktif'),
(4, 'annisa.rahma', 'civitas123', 'Annisa Rahmawati', '2210631170045@student.upnjatim.ac.id', '085712349876', 'penyewa', 'aktif'),
(5, 'dewi.ang', 'civitas123', 'Dewi Anggraini', '2110631170088@student.upnjatim.ac.id', '081399887766', 'penyewa', 'aktif');

-- 4. User Organisasi (Admin BEM FT)
INSERT INTO `user_organisasi` (`id_user`, `id_organisasi`, `jabatan`, `status`) VALUES
(1, 1, 'Koordinator Inventaris & Logistik', 'aktif');

-- 5. Peminjam (Profil Civitas Mahasiswa)
INSERT INTO `peminjam` (`id_peminjam`, `id_user`, `nim`, `kelas`, `fakultas`, `jurusan`, `kontak`, `email`) VALUES
(1, 3, '2110631170012', 'A', 'Fakultas Teknik', 'Informatika', '081398765432', '2110631170012@student.upnjatim.ac.id'),
(2, 4, '2210631170045', 'B', 'Fakultas Ilmu Komputer', 'Sistem Informasi', '085712349876', '2210631170045@student.upnjatim.ac.id'),
(3, 5, '2110631170088', 'C', 'Fakultas Ilmu Komputer', 'Informatika', '081399887766', '2110631170088@student.upnjatim.ac.id');

-- 6. Insert Kategori Barang
INSERT INTO `kategori_barang` (`id_kategori`, `nama_kategori`, `deskripsi`, `status_record`) VALUES
(1, 'Elektronik & Audio', 'Perangkat sound system, speaker, mixer, dan mikrofon', 'aktif'),
(2, 'Tenda & Outdoor', 'Perlengkapan berkemah, terpal, velbed, dan tenda dome', 'aktif'),
(3, 'Multimedia & Kamera', 'Kamera foto/video, tripod, lighting, dan stabilizer', 'aktif'),
(4, 'Alat Musik & Konser', 'Gitar, drum, keyboard, dan perlengkapan panggung musik', 'aktif'),
(5, 'Perlengkapan Acara', 'Proyektor, layar screen, toa megaphone, dan kabel roll', 'aktif');

-- 7. Insert Data Barang Inventaris (Sesuai Provider SiSEWA)
INSERT INTO `barang` (`id_barang`, `id_kategori`, `id_organisasi`, `nama_barang`, `deskripsi`, `foto_barang`, `stok_total`, `stok_tersedia`, `kondisi`, `status_record`) VALUES
(1, 5, 1, 'Proyektor Epson EB-X400', 'Proyektor 3300 lumens resolusi XGA jernih untuk presentasi dan seminar.', 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&auto=format&fit=crop&q=80', 5, 4, 'baik', 'aktif'),
(2, 1, 2, 'Sound System Portable', 'Paket speaker aktif 12 inch wireless include bluetooth dan jack audio.', 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=600&auto=format&fit=crop&q=80', 3, 2, 'baik', 'aktif'),
(3, 1, 2, 'Mic Wireless Shure SM58', 'Mikrofon vokal nirkabel sensitivitas tinggi jangkauan sinyal hingga 30m.', 'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?w=600&auto=format&fit=crop&q=80', 8, 6, 'baik', 'aktif'),
(4, 2, 4, 'Tenda Dome Pramuka 4P', 'Tenda kemah kapasitas 4 orang bahan waterproof double layer kokoh.', 'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=600&auto=format&fit=crop&q=80', 10, 8, 'baik', 'aktif'),
(5, 3, 3, 'Kamera DSLR Canon 80D', 'Kamera dokumentasi semi-pro lensa kit 18-135mm IS USM sensor 24.2MP.', 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600&auto=format&fit=crop&q=80', 4, 3, 'baik', 'aktif'),
(6, 3, 3, 'Tripod Takara Professional', 'Tripod kamera aluminium kokoh tinggi maks 160cm dengan pan head halus.', 'https://images.unsplash.com/photo-1582533561751-ef6f6ab93a2e?w=600&auto=format&fit=crop&q=80', 8, 7, 'baik', 'aktif'),
(7, 1, 1, 'Sound System BEM 15 Inch', 'Paket speaker aktif 15 inch pro outdoor include 2 mic wireless dan bluetooth.', 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=600&auto=format&fit=crop&q=80', 4, 3, 'baik', 'aktif'),
(8, 1, 1, 'Mic Wireless Dual BEM', 'Set microphone UHF dual receiver anti-noise cocok untuk MC dan moderator.', 'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?w=600&auto=format&fit=crop&q=80', 6, 5, 'baik', 'aktif'),
(9, 5, 1, 'Layar Proyektor Tripod 70"', 'Screen projector 70 inch portable stand tripod mudah dipasang di ruang rapat.', 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&auto=format&fit=crop&q=80', 5, 5, 'baik', 'aktif');

-- 8. Insert Tarif Harga Sewa Harian (untuk level penyewa civitas)
INSERT INTO `harga_sewa` (`id_barang`, `id_level`, `harga_per_hari`, `diskon`) VALUES
(1, 3, 75000.00, 0),
(2, 3, 110000.00, 0),
(3, 3, 35000.00, 0),
(4, 3, 40000.00, 0),
(5, 3, 90000.00, 0),
(6, 3, 25000.00, 0),
(7, 3, 120000.00, 0),
(8, 3, 40000.00, 0),
(9, 3, 30000.00, 0);

-- 9. Insert Sample Transaksi Penyewaan
INSERT INTO `penyewaan` (`id_sewa`, `kode_sewa`, `id_peminjam`, `id_organisasi`, `tanggal_sewa`, `tanggal_rencana_kembali`, `status_penyewaan`, `total_harga`, `dp`, `sisa_bayar`, `catatan`, `id_admin`) VALUES
(1, 'SW-2026-001', 1, 1, NOW() - INTERVAL 1 DAY, NOW() + INTERVAL 2 DAY, 'disetujui', 150000.00, 0, 150000.00, 'Seminar Nasional Teknologi AI & Robotika', 1),
(2, 'SW-2026-002', 2, 2, NOW(), NOW() + INTERVAL 3 DAY, 'disetujui', 220000.00, 0, 220000.00, 'Workshop Web Development & Bootcamp Frontend', NULL),
(3, 'SW-2026-003', 3, 3, NOW() - INTERVAL 2 DAY, NOW() + INTERVAL 1 DAY, 'disetujui', 230000.00, 0, 230000.00, 'Dokumentasi Acara Wisuda Sarjana Universitas', NULL);

-- 10. Insert Detail Penyewaan
INSERT INTO `detail_penyewaan` (`id_sewa`, `id_barang`, `jumlah`, `harga_satuan`, `subtotal`, `kondisi_saat_pinjam`) VALUES
(1, 1, 1, 75000.00, 150000.00, 'Kondisi mulus, kelengkapan kabel power dan HDMI lengkap'),
(2, 2, 1, 110000.00, 220000.00, 'Lengkap dengan kabel power dan stand mic'),
(3, 5, 1, 90000.00, 180000.00, 'Body kamera dan lensa bersih, baterai terisi penuh'),
(3, 6, 1, 25000.00, 50000.00, 'Kaki tripod kokoh');

-- 11. Insert Sample Sirkulasi Pengembalian
INSERT INTO `pengembalian` (`id_pengembalian`, `id_sewa`, `tanggal_dikembalikan`, `status_pengembalian`, `denda`, `catatan`, `id_admin`) VALUES
(1, 1, NOW() + INTERVAL 2 DAY, 'diterima', 0, 'Dikembalikan tepat waktu, alat bekerja normal', 1);

-- 12. Insert Sample Pembayaran
INSERT INTO `pembayaran` (`id_pembayaran`, `id_sewa`, `jenis_pembayaran`, `metode_pembayaran`, `jumlah_bayar`, `tanggal_bayar`, `status_pembayaran`, `keterangan`, `id_admin`) VALUES
(1, 1, 'Pelunasan Sewa', 'QRIS Ormawa', 150000.00, NOW(), 'lunas', 'Pelunasan via QRIS BEM FT terverifikasi', 1);

-- 13. Insert Sample Chat Message (Konsultasi Mahasiswa & Ormawa)
INSERT INTO `chat_message` (`id_sender`, `id_receiver`, `id_organisasi`, `id_sewa`, `message`, `status_baca`, `timestamp`) VALUES
(3, 1, 1, 1, 'Halo Admin BEM FT, apakah proyektor Epson EB-X400 untuk seminar AI bisa saya ambil pagi ini di sekre?', 'dibaca', NOW() - INTERVAL 3 HOUR),
(1, 3, 1, 1, 'Halo Fajar! Ya, unit proyektor dan kabel HDMI sudah kami siapkan di meja sekre BEM. Silakan bawa KTM fisik saat serah terima ya.', 'dibaca', NOW() - INTERVAL 2 HOUR),
(4, 1, 2, 2, 'Permisi min, saya sudah bayar pelunasan via QRIS HMTI untuk sewa sound system & mic ya.', 'belum', NOW() - INTERVAL 30 MINUTE);
