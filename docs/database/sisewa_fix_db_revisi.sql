-- ============================================================================
-- SISEWA Database Schema (Revisi Terintegrasi)
-- Database: `sisewa_fix_db`
-- Target Engine: MariaDB 10.4+ / MySQL 8.0+ (phpMyAdmin / XAMPP)
--
-- Ringkasan Revisi yang Diterapkan:
-- [A1] Tabel terpusat `master_status` dengan `id_status` (FK di semua tabel)
-- [A3] Penambahan `id_status` pada tabel `organisasi` (sinkron dengan ERD)
-- [A4] Penghapusan duplikasi kolom `status` pada tabel `peminjam`
-- [A5.2] Penambahan `riwayat_status_barang` + pembaruan `riwayat_status_sewa`
-- [B1.1] Penggabungan `harga_per_hari` ke tabel `barang` (menghapus `harga_sewa`)
-- [B3] Penambahan `jumlah` pada `kondisi_barang_kembali` + TRIGGER sinkronisasi
--      otomatis stok, kondisi katalog `barang`, dan `riwayat_status_barang`
-- [C1] UNIQUE KEY pada `users.email`, `peminjam.npm`, `pengembalian.id_sewa`
-- [C2] Pemisahan `durasi_hari` dan `harga_per_hari` pada `detail_penyewaan`
-- [C3] Password menggunakan salted SHA-256 (`SHA2(CONCAT('sisewa_salt_2026:', ...), 256)`)
-- [C4] Penyesuaian ukuran VARCHAR & perapihan konsistensi data dummy
-- ============================================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Buat & pilih database
--
CREATE DATABASE IF NOT EXISTS `sisewa_fix_db`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;
USE `sisewa_fix_db`;

--
-- Hapus tabel lama jika melakukan re-import bersih (urutan memperhatikan FK)
--
SET FOREIGN_KEY_CHECKS = 0;
DROP TRIGGER IF EXISTS `trg_sync_barang_setelah_kembali`;
DROP TABLE IF EXISTS `riwayat_status_barang`;
DROP TABLE IF EXISTS `riwayat_status_sewa`;
DROP TABLE IF EXISTS `riwayat_status`;
DROP TABLE IF EXISTS `kondisi_barang_kembali`;
DROP TABLE IF EXISTS `pengembalian`;
DROP TABLE IF EXISTS `pembayaran`;
DROP TABLE IF EXISTS `detail_penyewaan`;
DROP TABLE IF EXISTS `penyewaan`;
DROP TABLE IF EXISTS `harga_sewa`;
DROP TABLE IF EXISTS `barang`;
DROP TABLE IF EXISTS `kategori_barang`;
DROP TABLE IF EXISTS `user_organisasi`;
DROP TABLE IF EXISTS `peminjam`;
DROP TABLE IF EXISTS `organisasi`;
DROP TABLE IF EXISTS `log_aktivitas`;
DROP TABLE IF EXISTS `users`;
DROP TABLE IF EXISTS `master_status`;
SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------------------------------------
-- 1. Tabel `master_status` [A1]
-- --------------------------------------------------------

CREATE TABLE `master_status` (
  `id_status` int(11) NOT NULL AUTO_INCREMENT,
  `grup_status` enum('umum','penyewaan','pengembalian','pembayaran','status_barang') NOT NULL,
  `kode_status` varchar(30) NOT NULL,
  `nama_status` varchar(60) NOT NULL,
  `keterangan` text DEFAULT NULL,
  PRIMARY KEY (`id_status`),
  UNIQUE KEY `uq_grup_kode` (`grup_status`, `kode_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Referensi status terpusat untuk seluruh modul SISEWA';

INSERT INTO `master_status` (`id_status`, `grup_status`, `kode_status`, `nama_status`, `keterangan`) VALUES
-- Grup: umum (users, organisasi, user_organisasi, kategori_barang, barang)
(1, 'umum', 'aktif', 'Aktif', 'Data atau akun dalam kondisi aktif'),
(2, 'umum', 'nonaktif', 'Nonaktif', 'Data atau akun dinonaktifkan'),
-- Grup: penyewaan (penyewaan, riwayat_status_sewa)
(3, 'penyewaan', 'menunggu', 'Menunggu Persetujuan', 'Pengajuan sewa baru menunggu konfirmasi admin'),
(4, 'penyewaan', 'disetujui', 'Disetujui', 'Pengajuan sewa disetujui, siap diambil'),
(5, 'penyewaan', 'ditolak', 'Ditolak', 'Pengajuan sewa ditolak admin'),
(6, 'penyewaan', 'dipinjam', 'Sedang Dipinjam', 'Barang sudah diambil dan sedang disewa'),
(7, 'penyewaan', 'dikembalikan', 'Dikembalikan', 'Barang sudah dikembalikan, menunggu penyelesaian akhir'),
(8, 'penyewaan', 'terlambat', 'Terlambat', 'Melewati batas tanggal rencana kembali'),
(9, 'penyewaan', 'selesai', 'Selesai', 'Transaksi dan pembayaran sewa telah tuntas'),
(10, 'penyewaan', 'dibatalkan', 'Dibatalkan', 'Pengajuan sewa dibatalkan'),
-- Grup: pengembalian
(11, 'pengembalian', 'menunggu_kembali', 'Menunggu Pengembalian', 'Menunggu barang dikembalikan dan dicek admin'),
(12, 'pengembalian', 'diterima', 'Diterima', 'Pengembalian barang telah diterima dan diverifikasi'),
(13, 'pengembalian', 'perlu_ganti_rugi', 'Perlu Ganti Rugi', 'Terdapat kerusakan atau kehilangan yang memerlukan ganti rugi'),
-- Grup: pembayaran
(14, 'pembayaran', 'menunggu_pembayaran', 'Menunggu Pembayaran', 'Tagihan belum dibayar oleh peminjam'),
(15, 'pembayaran', 'menunggu_verifikasi', 'Menunggu Verifikasi', 'Bukti pembayaran sudah diunggah, menunggu cek admin'),
(16, 'pembayaran', 'lunas', 'Lunas', 'Pembayaran telah diverifikasi dan lunas'),
(17, 'pembayaran', 'ditolak', 'Ditolak', 'Bukti pembayaran ditolak admin'),
(18, 'pembayaran', 'gagal', 'Gagal', 'Pembayaran gagal diproses'),
-- Grup: status_barang (kondisi operasional per barang & riwayat_status_barang)
(19, 'status_barang', 'tersedia', 'Tersedia', 'Barang siap disewakan di katalog'),
(20, 'status_barang', 'dipinjam', 'Sedang Dipinjam', 'Seluruh/sebagian unit sedang disewa'),
(21, 'status_barang', 'perbaikan', 'Dalam Perbaikan', 'Unit mengalami kerusakan ringan dan sedang diperbaiki'),
(22, 'status_barang', 'rusak', 'Rusak Berat', 'Barang rusak berat dan tidak layak disewa'),
(23, 'status_barang', 'hilang', 'Hilang', 'Barang dinyatakan hilang');

-- --------------------------------------------------------
-- 2. Tabel `users` [A1, C1, C3, C4]
-- --------------------------------------------------------

CREATE TABLE `users` (
  `id_user` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `nama_lengkap` varchar(100) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `no_telepon` varchar(20) DEFAULT NULL,
  `role` enum('admin','admin_ormawa','penyewa') NOT NULL DEFAULT 'penyewa',
  `id_status` int(11) NOT NULL DEFAULT 1,
  `last_login` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_user`),
  UNIQUE KEY `uq_username` (`username`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `fk_users_status` (`id_status`),
  CONSTRAINT `fk_users_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Akun pengguna aplikasi SISEWA';

-- Password demo seluruh akun awal: 123456 (disimpan dalam bentuk salted SHA-256)
INSERT INTO `users` (`id_user`, `username`, `password_hash`, `nama_lengkap`, `email`, `no_telepon`, `role`, `id_status`, `last_login`, `created_at`, `updated_at`) VALUES
(1, 'admin', SHA2(CONCAT('sisewa_salt_2026:', '123456'), 256), 'Administrator SISEWA', 'admin.sisewa@upnjatim.ac.id', '081234567890', 'admin', 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(2, 'admin_bem', SHA2(CONCAT('sisewa_salt_2026:', '123456'), 256), 'Pengurus BEM FASILKOM', 'bemfasilkom@upnjatim.ac.id', '081298765432', 'admin_ormawa', 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(3, 'civitas1', SHA2(CONCAT('sisewa_salt_2026:', '123456'), 256), 'Alam Dwi Karunia H.', '25082010235@student.upnjatim.ac.id', '081398765432', 'penyewa', 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(4, 'alam', SHA2(CONCAT('sisewa_salt_2026:', '123456'), 256), 'Alam Dwikarunia H', '25082010236@student.upnjatim.ac.id', '081807561888', 'penyewa', 1, NULL, '2026-11-18 14:25:20', '2026-11-18 14:25:20');

-- --------------------------------------------------------
-- 3. Tabel `organisasi` [A1, A3, C4]
-- --------------------------------------------------------

CREATE TABLE `organisasi` (
  `id_organisasi` int(11) NOT NULL AUTO_INCREMENT,
  `nama_organisasi` varchar(100) NOT NULL,
  `singkatan` varchar(20) NOT NULL,
  `fakultas` varchar(100) DEFAULT NULL,
  `jurusan` varchar(100) DEFAULT NULL,
  `alamat` text DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `no_telepon` varchar(20) DEFAULT NULL,
  `id_status` int(11) NOT NULL DEFAULT 1,
  `logo_path` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_organisasi`),
  UNIQUE KEY `uq_nama_organisasi` (`nama_organisasi`),
  UNIQUE KEY `uq_singkatan` (`singkatan`),
  KEY `fk_organisasi_status` (`id_status`),
  CONSTRAINT `fk_organisasi_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Master organisasi mahasiswa (ormawa)';

INSERT INTO `organisasi` (`id_organisasi`, `nama_organisasi`, `singkatan`, `fakultas`, `jurusan`, `alamat`, `email`, `no_telepon`, `id_status`, `logo_path`, `created_at`, `updated_at`) VALUES
(1, 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer', 'BEM FASILKOM', 'FIK', NULL, NULL, NULL, NULL, 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(2, 'Himpunan Mahasiswa Sistem Informasi', 'HIMASIFO', 'FIK', NULL, NULL, NULL, NULL, 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(3, 'UKM Basket', 'BASKET', 'Universitas', NULL, NULL, NULL, NULL, 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(4, 'UKM Mahapala', 'MAHAPALA', 'Universitas', NULL, NULL, NULL, NULL, 1, NULL, '2026-11-18 13:14:54', '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 4. Tabel `user_organisasi` [A1]
-- --------------------------------------------------------

CREATE TABLE `user_organisasi` (
  `id_user_organisasi` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `id_organisasi` int(11) NOT NULL,
  `jabatan` varchar(100) DEFAULT NULL,
  `id_status` int(11) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_user_organisasi`),
  KEY `fk_userorga_user` (`id_user`),
  KEY `fk_userorga_orga` (`id_organisasi`),
  KEY `fk_userorga_status` (`id_status`),
  CONSTRAINT `fk_userorga_orga` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_userorga_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_userorga_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Relasi user dan organisasi (jabatan ormawa)';

INSERT INTO `user_organisasi` (`id_user_organisasi`, `id_user`, `id_organisasi`, `jabatan`, `id_status`, `created_at`) VALUES
(1, 2, 1, 'Koordinator Inventaris', 1, '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 5. Tabel `peminjam` [A4, C1, C4]
-- (Kolom status dihapus karena mengikuti status akun pada `users`)
-- --------------------------------------------------------

CREATE TABLE `peminjam` (
  `id_peminjam` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `npm` varchar(20) DEFAULT NULL,
  `kelas` varchar(20) DEFAULT NULL,
  `fakultas` varchar(100) DEFAULT NULL,
  `jurusan` varchar(100) DEFAULT NULL,
  `kontak` varchar(20) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `alamat` text DEFAULT NULL,
  PRIMARY KEY (`id_peminjam`),
  UNIQUE KEY `uq_peminjam_user` (`id_user`),
  UNIQUE KEY `uq_peminjam_npm` (`npm`),
  CONSTRAINT `fk_peminjam_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Profil mahasiswa penyewa (civitas akademika)';

INSERT INTO `peminjam` (`id_peminjam`, `id_user`, `npm`, `kelas`, `fakultas`, `jurusan`, `kontak`, `email`, `alamat`) VALUES
(1, 3, '25082010235', NULL, 'Fakultas Ilmu Komputer', 'Sistem Informasi', '081398765432', '25082010235@student.upnjatim.ac.id', NULL),
(2, 4, '25082010236', '', 'Ilmu Komputer', 'Sistem Informasi', '081807561888', '25082010236@student.upnjatim.ac.id', NULL);

-- --------------------------------------------------------
-- 6. Tabel `kategori_barang` [A1]
-- --------------------------------------------------------

CREATE TABLE `kategori_barang` (
  `id_kategori` int(11) NOT NULL AUTO_INCREMENT,
  `nama_kategori` varchar(100) NOT NULL,
  `deskripsi` text DEFAULT NULL,
  `id_status` int(11) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_kategori`),
  KEY `fk_kategori_status` (`id_status`),
  CONSTRAINT `fk_kategori_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Kategori/kelompok jenis barang inventaris ormawa';

INSERT INTO `kategori_barang` (`id_kategori`, `nama_kategori`, `deskripsi`, `id_status`, `created_at`) VALUES
(1, 'Elektronik & Audio', NULL, 1, '2026-11-18 13:14:54'),
(2, 'Tenda & Outdoor', NULL, 1, '2026-11-18 13:14:54'),
(3, 'Kamera & Multimedia', NULL, 1, '2026-11-18 13:14:54'),
(4, 'Alat Musik & Konser', NULL, 1, '2026-11-18 13:14:54'),
(5, 'Perlengkapan Acara', NULL, 1, '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 7. Tabel `barang` [A1, B1.1, B3]
-- (`harga_per_hari` digabung ke tabel `barang`; `id_status_barang` memantau status barang)
-- --------------------------------------------------------

CREATE TABLE `barang` (
  `id_barang` int(11) NOT NULL AUTO_INCREMENT,
  `id_kategori` int(11) NOT NULL,
  `id_organisasi` int(11) NOT NULL,
  `nama_barang` varchar(150) NOT NULL,
  `deskripsi` text DEFAULT NULL,
  `foto_barang` varchar(255) DEFAULT NULL,
  `harga_per_hari` decimal(12,2) NOT NULL DEFAULT 0.00,
  `stok_total` int(11) NOT NULL DEFAULT 0,
  `stok_tersedia` int(11) NOT NULL DEFAULT 0,
  `kondisi` enum('sangat_baik','baik','sedikit_lecet','rusak_ringan','rusak_berat','hilang') NOT NULL DEFAULT 'baik',
  `id_status_barang` int(11) NOT NULL DEFAULT 19,
  `id_status` int(11) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_barang`),
  KEY `fk_barang_kategori` (`id_kategori`),
  KEY `fk_barang_org` (`id_organisasi`),
  KEY `fk_barang_status_op` (`id_status_barang`),
  KEY `fk_barang_status` (`id_status`),
  CONSTRAINT `fk_barang_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori_barang` (`id_kategori`) ON UPDATE CASCADE,
  CONSTRAINT `fk_barang_org` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`) ON UPDATE CASCADE,
  CONSTRAINT `fk_barang_status_op` FOREIGN KEY (`id_status_barang`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE,
  CONSTRAINT `fk_barang_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Inventaris dan tarif sewa harian barang milik ormawa';

INSERT INTO `barang` (`id_barang`, `id_kategori`, `id_organisasi`, `nama_barang`, `deskripsi`, `foto_barang`, `harga_per_hari`, `stok_total`, `stok_tersedia`, `kondisi`, `id_status_barang`, `id_status`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'Proyektor Epson TES KONEKSI', 'Proyektor 3600 lumen, HDMI & VGA, untuk seminar', NULL, 75000.00, 3, 3, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 14:02:57'),
(2, 1, 1, 'Speaker Portable JBL hihu', 'Speaker Bluetooth 30W, baterai 12 jam', NULL, 30000.00, 5, 5, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 14:39:03'),
(3, 1, 1, 'Microphone Shure SM58', 'Microphone vokal dinamis profesional', NULL, 25000.00, 4, 4, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(4, 5, 1, 'Meja Lipat Portable', 'Meja lipat 120x60 cm untuk seminar dan pameran', NULL, 5000.00, 10, 10, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(5, 5, 1, 'Kursi Lipat', 'Kursi lipat standar kapasitas 120 kg', NULL, 3000.00, 30, 30, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(6, 3, 2, 'Kamera DSLR Canon EOS 200D', 'Kamera 24.2 MP, kit lensa 18-55mm, touchscreen', NULL, 100000.00, 2, 2, 'sangat_baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(7, 3, 2, 'Tripod Profesional Benro', 'Tripod aluminium, beban max 8 kg, tinggi max 170 cm', NULL, 15000.00, 4, 4, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(8, 1, 2, 'Laptop Presentasi Lenovo IdeaPad', 'Intel Core i5, RAM 8GB, SSD 512GB, Windows 11', NULL, 50000.00, 2, 2, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(9, 4, 2, 'Keyboard MIDI Arturia KeyLab 61', '61 tuts semi-weighted, 16 pad, kompatibel semua DAW', NULL, 35000.00, 1, 1, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(10, 2, 2, 'Tenda Dome 6 Person Coleman', 'Kapasitas 6 orang, waterproof 1500 mm, rangka aluminium', NULL, 60000.00, 3, 3, 'baik', 19, 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 8. Tabel `penyewaan` [A1, C4]
-- --------------------------------------------------------

CREATE TABLE `penyewaan` (
  `id_sewa` int(11) NOT NULL AUTO_INCREMENT,
  `kode_sewa` varchar(30) NOT NULL,
  `id_peminjam` int(11) NOT NULL,
  `id_organisasi` int(11) NOT NULL,
  `tanggal_sewa` datetime NOT NULL,
  `tanggal_rencana_kembali` datetime NOT NULL,
  `tanggal_aktual_kembali` datetime DEFAULT NULL,
  `id_status` int(11) NOT NULL DEFAULT 3,
  `total_harga` decimal(12,2) NOT NULL DEFAULT 0.00,
  `catatan` text DEFAULT NULL,
  `id_admin` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id_sewa`),
  UNIQUE KEY `uq_kode_sewa` (`kode_sewa`),
  KEY `fk_sewa_peminjam` (`id_peminjam`),
  KEY `fk_sewa_organisasi` (`id_organisasi`),
  KEY `fk_sewa_admin` (`id_admin`),
  KEY `fk_sewa_status` (`id_status`),
  CONSTRAINT `fk_sewa_admin` FOREIGN KEY (`id_admin`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_sewa_organisasi` FOREIGN KEY (`id_organisasi`) REFERENCES `organisasi` (`id_organisasi`) ON UPDATE CASCADE,
  CONSTRAINT `fk_sewa_peminjam` FOREIGN KEY (`id_peminjam`) REFERENCES `peminjam` (`id_peminjam`) ON UPDATE CASCADE,
  CONSTRAINT `fk_sewa_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Header transaksi penyewaan barang ormawa';

INSERT INTO `penyewaan` (`id_sewa`, `kode_sewa`, `id_peminjam`, `id_organisasi`, `tanggal_sewa`, `tanggal_rencana_kembali`, `tanggal_aktual_kembali`, `id_status`, `total_harga`, `catatan`, `id_admin`, `created_at`, `updated_at`) VALUES
(1, 'SISEWA-2026-001', 1, 1, '2026-11-01 09:00:00', '2026-11-04 09:00:00', '2026-11-04 08:30:00', 9, 690000.00, 'Seminar Kompetisi Coding tingkat Universitas', 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54'),
(2, 'SISEWA-2026-002', 1, 2, '2026-11-05 10:00:00', '2026-11-07 10:00:00', '2026-11-08 14:00:00', 9, 360000.00, 'Dokumentasi Seminar Nasional HIMASIFO 2026', 1, '2026-11-18 13:14:54', '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 9. Tabel `detail_penyewaan` [C2]
-- (`harga_satuan` dipecah jelas menjadi `durasi_hari` dan `harga_per_hari`)
-- --------------------------------------------------------

CREATE TABLE `detail_penyewaan` (
  `id_detail` int(11) NOT NULL AUTO_INCREMENT,
  `id_sewa` int(11) NOT NULL,
  `id_barang` int(11) NOT NULL,
  `jumlah` int(11) NOT NULL DEFAULT 1,
  `durasi_hari` int(11) NOT NULL DEFAULT 1,
  `harga_per_hari` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `kondisi_saat_pinjam` enum('sangat_baik','baik','sedikit_lecet','rusak_ringan') DEFAULT 'baik',
  `catatan` text DEFAULT NULL,
  PRIMARY KEY (`id_detail`),
  KEY `fk_detail_sewa` (`id_sewa`),
  KEY `fk_detail_barang` (`id_barang`),
  CONSTRAINT `fk_detail_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`) ON UPDATE CASCADE,
  CONSTRAINT `fk_detail_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Detail item barang per transaksi penyewaan (subtotal = jumlah * durasi_hari * harga_per_hari)';

INSERT INTO `detail_penyewaan` (`id_detail`, `id_sewa`, `id_barang`, `jumlah`, `durasi_hari`, `harga_per_hari`, `subtotal`, `kondisi_saat_pinjam`, `catatan`) VALUES
(1, 1, 1, 2, 3, 75000.00, 450000.00, 'baik', NULL),
(2, 1, 2, 1, 3, 30000.00, 90000.00, 'baik', NULL),
(3, 1, 3, 2, 3, 25000.00, 150000.00, 'baik', NULL),
(4, 2, 6, 1, 2, 100000.00, 200000.00, 'sangat_baik', NULL),
(5, 2, 7, 2, 2, 15000.00, 60000.00, 'baik', NULL),
(6, 2, 8, 1, 2, 50000.00, 100000.00, 'baik', NULL);

-- --------------------------------------------------------
-- 10. Tabel `pembayaran` [A1, C4]
-- --------------------------------------------------------

CREATE TABLE `pembayaran` (
  `id_pembayaran` int(11) NOT NULL AUTO_INCREMENT,
  `id_sewa` int(11) NOT NULL,
  `jenis_pembayaran` enum('pelunasan','denda','ganti_rugi') NOT NULL DEFAULT 'pelunasan',
  `metode_pembayaran` enum('qris','tunai','transfer') NOT NULL DEFAULT 'qris',
  `jumlah_bayar` decimal(12,2) NOT NULL,
  `tanggal_bayar` datetime NOT NULL DEFAULT current_timestamp(),
  `id_status` int(11) NOT NULL DEFAULT 14,
  `bukti_bayar` varchar(255) DEFAULT NULL,
  `keterangan` text DEFAULT NULL,
  `id_admin` int(11) DEFAULT NULL,
  PRIMARY KEY (`id_pembayaran`),
  KEY `fk_bayar_sewa` (`id_sewa`),
  KEY `fk_bayar_admin` (`id_admin`),
  KEY `fk_bayar_status` (`id_status`),
  CONSTRAINT `fk_bayar_admin` FOREIGN KEY (`id_admin`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_bayar_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_bayar_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Rekap pembayaran transaksi sewa';

INSERT INTO `pembayaran` (`id_pembayaran`, `id_sewa`, `jenis_pembayaran`, `metode_pembayaran`, `jumlah_bayar`, `tanggal_bayar`, `id_status`, `bukti_bayar`, `keterangan`, `id_admin`) VALUES
(1, 1, 'pelunasan', 'qris', 690000.00, '2026-11-01 10:00:00', 16, NULL, 'Pembayaran sewa lunas setelah pengambilan barang via QRIS BEM FASILKOM', 1),
(2, 2, 'pelunasan', 'qris', 360000.00, '2026-11-05 11:00:00', 16, NULL, 'Pembayaran sewa lunas setelah pengambilan barang via QRIS HIMASIFO', 1),
(3, 2, 'denda', 'qris', 36000.00, '2026-11-08 14:35:00', 16, NULL, 'Pembayaran denda keterlambatan 1 hari via QRIS HIMASIFO', 1);

-- --------------------------------------------------------
-- 11. Tabel `pengembalian` [A1, C1]
-- --------------------------------------------------------

CREATE TABLE `pengembalian` (
  `id_pengembalian` int(11) NOT NULL AUTO_INCREMENT,
  `id_sewa` int(11) NOT NULL,
  `tanggal_dikembalikan` datetime NOT NULL,
  `id_status` int(11) NOT NULL DEFAULT 11,
  `denda` decimal(12,2) NOT NULL DEFAULT 0.00,
  `catatan` text DEFAULT NULL,
  `id_admin` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_pengembalian`),
  UNIQUE KEY `uq_pengembalian_sewa` (`id_sewa`),
  KEY `fk_kembali_admin` (`id_admin`),
  KEY `fk_kembali_status` (`id_status`),
  CONSTRAINT `fk_kembali_admin` FOREIGN KEY (`id_admin`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_kembali_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_kembali_status` FOREIGN KEY (`id_status`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Rekap proses pengembalian barang sewa (1-to-1 dengan penyewaan)';

INSERT INTO `pengembalian` (`id_pengembalian`, `id_sewa`, `tanggal_dikembalikan`, `id_status`, `denda`, `catatan`, `id_admin`, `created_at`) VALUES
(1, 1, '2026-11-04 08:30:00', 12, 0.00, 'Semua barang kembali lengkap dan layak pakai', 1, '2026-11-18 13:14:54'),
(2, 2, '2026-11-08 14:00:00', 12, 36000.00, 'Terlambat 1 hari. Denda Rp 36.000 dikenakan', 1, '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 12. Tabel `kondisi_barang_kembali` [B3]
-- --------------------------------------------------------

CREATE TABLE `kondisi_barang_kembali` (
  `id_kondisi` int(11) NOT NULL AUTO_INCREMENT,
  `id_pengembalian` int(11) NOT NULL,
  `id_barang` int(11) NOT NULL,
  `jumlah` int(11) NOT NULL DEFAULT 1,
  `kondisi` enum('sangat_baik','baik','sedikit_lecet','rusak_ringan','rusak_berat','hilang') NOT NULL DEFAULT 'baik',
  `deskripsi` text DEFAULT NULL,
  `foto_bukti` varchar(255) DEFAULT NULL,
  `biaya_perbaikan` decimal(12,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id_kondisi`),
  KEY `fk_kondisi_kembali` (`id_pengembalian`),
  KEY `fk_kondisi_barang` (`id_barang`),
  CONSTRAINT `fk_kondisi_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`) ON UPDATE CASCADE,
  CONSTRAINT `fk_kondisi_kembali` FOREIGN KEY (`id_pengembalian`) REFERENCES `pengembalian` (`id_pengembalian`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Kondisi fisik per item barang saat dikembalikan';

INSERT INTO `kondisi_barang_kembali` (`id_kondisi`, `id_pengembalian`, `id_barang`, `jumlah`, `kondisi`, `deskripsi`, `foto_bukti`, `biaya_perbaikan`) VALUES
(1, 1, 1, 2, 'baik', 'Proyektor berfungsi normal, lensa bersih', NULL, 0.00),
(2, 1, 2, 1, 'baik', 'Speaker berfungsi normal', NULL, 0.00),
(3, 1, 3, 2, 'sedikit_lecet', 'Goresan halus di bodi, fungsi tidak terganggu', NULL, 0.00),
(4, 2, 6, 1, 'baik', 'Kamera sempurna, lensa bersih, aksesori lengkap', NULL, 0.00),
(5, 2, 7, 2, 'baik', 'Tripod lengkap, semua kunci berfungsi', NULL, 0.00),
(6, 2, 8, 1, 'baik', 'Laptop normal, charger disertakan', NULL, 0.00);

-- --------------------------------------------------------
-- 13. Tabel `riwayat_status_sewa` [A1]
-- --------------------------------------------------------

CREATE TABLE `riwayat_status_sewa` (
  `id_riwayat` int(11) NOT NULL AUTO_INCREMENT,
  `id_sewa` int(11) NOT NULL,
  `id_status_lama` int(11) DEFAULT NULL,
  `id_status_baru` int(11) NOT NULL,
  `keterangan` text DEFAULT NULL,
  `id_user` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_riwayat`),
  KEY `fk_riwayat_sewa` (`id_sewa`),
  KEY `fk_riwayat_user` (`id_user`),
  KEY `fk_riwayat_status_lama` (`id_status_lama`),
  KEY `fk_riwayat_status_baru` (`id_status_baru`),
  CONSTRAINT `fk_riwayat_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_riwayat_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_riwayat_status_lama` FOREIGN KEY (`id_status_lama`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE,
  CONSTRAINT `fk_riwayat_status_baru` FOREIGN KEY (`id_status_baru`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Audit trail perubahan status transaksi penyewaan';

INSERT INTO `riwayat_status_sewa` (`id_riwayat`, `id_sewa`, `id_status_lama`, `id_status_baru`, `keterangan`, `id_user`, `created_at`) VALUES
(1, 1, NULL, 3, 'Pengajuan sewa dibuat oleh civitas', 3, '2026-11-18 13:14:54'),
(2, 1, 3, 4, 'Disetujui oleh admin BEM FASILKOM', 1, '2026-11-18 13:14:54'),
(3, 1, 4, 6, 'Barang diambil di sekretariat BEM FASILKOM', 1, '2026-11-18 13:14:54'),
(4, 1, 6, 7, 'Barang dikembalikan tepat waktu', 1, '2026-11-18 13:14:54'),
(5, 1, 7, 9, 'Pembayaran lunas, transaksi selesai', 1, '2026-11-18 13:14:54'),
(6, 2, NULL, 3, 'Pengajuan sewa dibuat oleh civitas', 3, '2026-11-18 13:14:54'),
(7, 2, 3, 4, 'Disetujui oleh admin HIMASIFO', 1, '2026-11-18 13:14:54'),
(8, 2, 4, 6, 'Barang diambil di sekretariat HIMASIFO', 1, '2026-11-18 13:14:54'),
(9, 2, 6, 7, 'Terlambat 1 hari, denda Rp36.000 dihitung', 1, '2026-11-18 13:14:54'),
(10, 2, 7, 9, 'Semua tagihan lunas', 1, '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 14. Tabel `riwayat_status_barang` [A5.2, B3]
-- --------------------------------------------------------

CREATE TABLE `riwayat_status_barang` (
  `id_riwayat_barang` int(11) NOT NULL AUTO_INCREMENT,
  `id_barang` int(11) NOT NULL,
  `id_sewa` int(11) DEFAULT NULL,
  `id_status_lama` int(11) DEFAULT NULL,
  `id_status_baru` int(11) NOT NULL,
  `kondisi_sebelum` enum('sangat_baik','baik','sedikit_lecet','rusak_ringan','rusak_berat','hilang') DEFAULT NULL,
  `kondisi_sesudah` enum('sangat_baik','baik','sedikit_lecet','rusak_ringan','rusak_berat','hilang') NOT NULL,
  `jumlah` int(11) NOT NULL DEFAULT 1,
  `keterangan` text DEFAULT NULL,
  `id_user` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_riwayat_barang`),
  KEY `fk_rbarang_barang` (`id_barang`),
  KEY `fk_rbarang_sewa` (`id_sewa`),
  KEY `fk_rbarang_status_lama` (`id_status_lama`),
  KEY `fk_rbarang_status_baru` (`id_status_baru`),
  KEY `fk_rbarang_user` (`id_user`),
  CONSTRAINT `fk_rbarang_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_rbarang_sewa` FOREIGN KEY (`id_sewa`) REFERENCES `penyewaan` (`id_sewa`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_rbarang_status_lama` FOREIGN KEY (`id_status_lama`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE,
  CONSTRAINT `fk_rbarang_status_baru` FOREIGN KEY (`id_status_baru`) REFERENCES `master_status` (`id_status`) ON UPDATE CASCADE,
  CONSTRAINT `fk_rbarang_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Audit trail perubahan status dan kondisi fisik barang inventaris';

INSERT INTO `riwayat_status_barang` (`id_riwayat_barang`, `id_barang`, `id_sewa`, `id_status_lama`, `id_status_baru`, `kondisi_sebelum`, `kondisi_sesudah`, `jumlah`, `keterangan`, `id_user`, `created_at`) VALUES
(1, 3, 1, 20, 19, 'baik', 'sedikit_lecet', 2, 'Dikembalikan dengan goresan halus di bodi, masih layak sewa', 1, '2026-11-18 13:14:54'),
(2, 6, 2, 20, 19, 'sangat_baik', 'sangat_baik', 1, 'Kamera kembali dalam kondisi sempurna', 1, '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 15. Tabel `log_aktivitas` [C4]
-- --------------------------------------------------------

CREATE TABLE `log_aktivitas` (
  `id_log` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) DEFAULT NULL,
  `aktivitas` varchar(255) NOT NULL,
  `modul` varchar(100) DEFAULT NULL,
  `deskripsi` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id_log`),
  KEY `fk_log_user` (`id_user`),
  CONSTRAINT `fk_log_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Audit trail semua aktivitas pengguna';

INSERT INTO `log_aktivitas` (`id_log`, `id_user`, `aktivitas`, `modul`, `deskripsi`, `ip_address`, `created_at`) VALUES
(1, 2, 'Inisialisasi', 'Sistem', 'Database sisewa_fix_db berhasil diinisialisasi', NULL, '2026-11-18 13:14:54'),
(2, 1, 'Login', 'Autentikasi', 'admin login ke aplikasi SISEWA', NULL, '2026-11-18 13:14:54'),
(3, 3, 'Login', 'Autentikasi', 'civitas1 login ke aplikasi SISEWA', NULL, '2026-11-18 13:14:54'),
(4, 3, 'Buat Pengajuan', 'Penyewaan', 'Membuat pengajuan SISEWA-2026-001', NULL, '2026-11-18 13:14:54'),
(5, 1, 'Approve Sewa', 'Penyewaan', 'Menyetujui SISEWA-2026-001', NULL, '2026-11-18 13:14:54'),
(6, 1, 'Konfirmasi Kembali', 'Pengembalian', 'Memproses pengembalian SISEWA-2026-001', NULL, '2026-11-18 13:14:54'),
(7, 1, 'Verifikasi Bayar', 'Pembayaran', 'Lunas: SISEWA-2026-001', NULL, '2026-11-18 13:14:54'),
(8, 3, 'Buat Pengajuan', 'Penyewaan', 'Membuat pengajuan SISEWA-2026-002', NULL, '2026-11-18 13:14:54'),
(9, 1, 'Approve Sewa', 'Penyewaan', 'Menyetujui SISEWA-2026-002', NULL, '2026-11-18 13:14:54'),
(10, 1, 'Konfirmasi Kembali', 'Pengembalian', 'Memproses pengembalian SISEWA-2026-002, denda dihitung', NULL, '2026-11-18 13:14:54'),
(11, 1, 'Verifikasi Bayar', 'Pembayaran', 'Lunas + denda: SISEWA-2026-002', NULL, '2026-11-18 13:14:54');

-- --------------------------------------------------------
-- 16. TRIGGER Sinkronisasi Kondisi & Stok Setelah Pengembalian [B3, A5.2]
-- --------------------------------------------------------

DELIMITER $$

CREATE TRIGGER `trg_sync_barang_setelah_kembali`
AFTER INSERT ON `kondisi_barang_kembali`
FOR EACH ROW
BEGIN
  DECLARE v_stok_total INT DEFAULT 0;
  DECLARE v_stok_tersedia INT DEFAULT 0;
  DECLARE v_kondisi_lama VARCHAR(30) DEFAULT 'baik';
  DECLARE v_status_lama INT DEFAULT 19;
  DECLARE v_status_baru INT DEFAULT 19;
  DECLARE v_id_sewa INT DEFAULT NULL;
  DECLARE v_id_admin INT DEFAULT NULL;

  SELECT `stok_total`, `stok_tersedia`, `kondisi`, `id_status_barang`
    INTO v_stok_total, v_stok_tersedia, v_kondisi_lama, v_status_lama
    FROM `barang`
    WHERE `id_barang` = NEW.`id_barang`
    LIMIT 1;

  SELECT `id_sewa`, `id_admin`
    INTO v_id_sewa, v_id_admin
    FROM `pengembalian`
    WHERE `id_pengembalian` = NEW.`id_pengembalian`
    LIMIT 1;

  IF NEW.`kondisi` IN ('sangat_baik', 'baik', 'sedikit_lecet') THEN
    SET v_status_baru = 19; -- tersedia
    UPDATE `barang`
       SET `stok_tersedia` = LEAST(`stok_total`, `stok_tersedia` + NEW.`jumlah`),
           `kondisi` = IF(`stok_total` = 1, NEW.`kondisi`, `kondisi`),
           `id_status_barang` = 19,
           `updated_at` = NOW()
     WHERE `id_barang` = NEW.`id_barang`;
  ELSEIF NEW.`kondisi` = 'rusak_ringan' THEN
    SET v_status_baru = 21; -- perbaikan
    UPDATE `barang`
       SET `kondisi` = IF(`stok_total` = 1 OR `stok_tersedia` = 0, 'rusak_ringan', `kondisi`),
           `id_status_barang` = IF(`stok_total` = 1 OR `stok_tersedia` = 0, 21, `id_status_barang`),
           `updated_at` = NOW()
     WHERE `id_barang` = NEW.`id_barang`;
  ELSE
    SET v_status_baru = IF(NEW.`kondisi` = 'hilang', 23, 22); -- hilang / rusak berat
    UPDATE `barang`
       SET `kondisi` = IF(`stok_total` = 1 OR `stok_tersedia` = 0, NEW.`kondisi`, `kondisi`),
           `id_status_barang` = IF(`stok_total` = 1 OR `stok_tersedia` = 0, v_status_baru, `id_status_barang`),
           `updated_at` = NOW()
     WHERE `id_barang` = NEW.`id_barang`;
  END IF;

  INSERT INTO `riwayat_status_barang` (
    `id_barang`, `id_sewa`, `id_status_lama`, `id_status_baru`,
    `kondisi_sebelum`, `kondisi_sesudah`, `jumlah`, `keterangan`, `id_user`
  ) VALUES (
    NEW.`id_barang`,
    v_id_sewa,
    v_status_lama,
    v_status_baru,
    v_kondisi_lama,
    NEW.`kondisi`,
    NEW.`jumlah`,
    COALESCE(NEW.`deskripsi`, 'Pembaruan otomatis dari pencatatan kondisi barang kembali'),
    v_id_admin
  );
END$$

DELIMITER ;

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
