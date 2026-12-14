-- ============================================================
-- SISEWA — Sistem Informasi Sewa & Inventaris Ormawa Kampus
-- UPN "Veteran" Jawa Timur
--
-- Referensi : lib/core/database/app_database.dart (Drift / Flutter Desktop)
-- Database  : sisewa_db
-- Engine    : MySQL 8.x / MariaDB (InnoDB) | Charset: utf8mb4
-- Total Tabel: 14 Tabel (Bersih, Rapi & Seluruhnya Berelasi)
--
-- Penyesuaian Skema & Aturan Bisnis:
--   1. Tabel level dihapus (role ditangani langsung pada kolom users.role: admin, admin_ormawa, penyewa)
--   2. Tabel dokumen_pendukung & notifikasi dihapus (tidak diperlukan pada proses sewa)
--   3. Kolom diskon dihapus dari harga_sewa (tarif sewa flat/seragam per barang)
--   4. Kolom nim diganti menjadi npm pada tabel peminjam
--   5. Kolom dp & sisa_bayar dihapus dari tabel penyewaan
--      (konsep: sewa dibayar lunas setelah pengambilan barang, denda dibayar saat pengembalian jika ada)
--   6. Pembayaran menggunakan QRIS
--
-- Tim Penyusun (Kelompok 3):
--   1. Irwansyah Ragil W. S  (25082010191)
--   2. Dyah Ayu Novita C.    (25082010213)
--   3. Naurah Qurrotu'ain    (25082010234)
--   4. Alam Dwi Karunia H.   (25082010235)
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;


-- ============================================================
-- 1. BUAT / RESET DATABASE
-- ============================================================
DROP DATABASE IF EXISTS sisewa_db;
CREATE DATABASE sisewa_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sisewa_db;


-- ============================================================
-- 2. DDL — 14 TABEL (urutan mengikuti dependensi FK)
-- ============================================================

-- -------------------------------------------------------
-- Tabel 1: organisasi
-- Master organisasi mahasiswa (BEM, HIMA, UKM, dsb.)
-- -------------------------------------------------------
CREATE TABLE organisasi (
    id_organisasi   INT          NOT NULL AUTO_INCREMENT,
    nama_organisasi VARCHAR(100) NOT NULL,
    singkatan       VARCHAR(20)  NOT NULL,
    fakultas        VARCHAR(255) NULL,
    jurusan         VARCHAR(255) NULL,
    alamat          TEXT         NULL,
    email           VARCHAR(255) NULL,
    no_telepon      VARCHAR(255) NULL,
    logo_path       VARCHAR(255) NULL,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                          ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_organisasi),
    UNIQUE KEY uq_nama_organisasi (nama_organisasi),
    UNIQUE KEY uq_singkatan       (singkatan)
) ENGINE=InnoDB COMMENT='Master organisasi mahasiswa (ormawa)';


-- -------------------------------------------------------
-- Tabel 2: users
-- Akun pengguna aplikasi (role: admin, admin_ormawa, penyewa)
-- -------------------------------------------------------
CREATE TABLE users (
    id_user       INT          NOT NULL AUTO_INCREMENT,
    username      VARCHAR(50)  NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    nama_lengkap  VARCHAR(100) NOT NULL,
    email         VARCHAR(255) NULL,
    no_telepon    VARCHAR(255) NULL,
    role          VARCHAR(50)  NOT NULL,
    status        VARCHAR(10)  NOT NULL DEFAULT 'aktif',
    last_login    DATETIME     NULL,
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_user),
    UNIQUE KEY uq_username (username)
) ENGINE=InnoDB COMMENT='Akun pengguna aplikasi SISEWA';


-- -------------------------------------------------------
-- Tabel 3: user_organisasi
-- Relasi user ↔ organisasi (jabatan pengurus ormawa)
-- -------------------------------------------------------
CREATE TABLE user_organisasi (
    id_user_organisasi INT          NOT NULL AUTO_INCREMENT,
    id_user            INT          NOT NULL,
    id_organisasi      INT          NOT NULL,
    jabatan            VARCHAR(255) NULL,
    status             VARCHAR(10)  NOT NULL DEFAULT 'aktif',
    created_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_user_organisasi),
    CONSTRAINT fk_userorga_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_userorga_orga FOREIGN KEY (id_organisasi)
        REFERENCES organisasi (id_organisasi) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Relasi user dan organisasi (jabatan ormawa)';


-- -------------------------------------------------------
-- Tabel 4: kategori_barang
-- Pengelompokan jenis barang inventaris
-- -------------------------------------------------------
CREATE TABLE kategori_barang (
    id_kategori   INT          NOT NULL AUTO_INCREMENT,
    nama_kategori VARCHAR(100) NOT NULL,
    deskripsi     TEXT         NULL,
    status_record VARCHAR(10)  NOT NULL DEFAULT 'aktif',
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_kategori)
) ENGINE=InnoDB COMMENT='Kategori/kelompok jenis barang inventaris ormawa';


-- -------------------------------------------------------
-- Tabel 5: barang
-- Inventaris barang milik ormawa yang dapat disewakan
-- -------------------------------------------------------
CREATE TABLE barang (
    id_barang     INT          NOT NULL AUTO_INCREMENT,
    id_kategori   INT          NOT NULL,
    id_organisasi INT          NOT NULL,
    nama_barang   VARCHAR(150) NOT NULL,
    deskripsi     TEXT         NULL,
    foto_barang   VARCHAR(255) NULL,
    stok_total    INT          NOT NULL DEFAULT 0,
    stok_tersedia INT          NOT NULL DEFAULT 0,
    kondisi       VARCHAR(50)  NOT NULL DEFAULT 'baik',
    status_record VARCHAR(10)  NOT NULL DEFAULT 'aktif',
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
                                        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_barang),
    CONSTRAINT fk_barang_kategori FOREIGN KEY (id_kategori)
        REFERENCES kategori_barang (id_kategori) ON UPDATE CASCADE,
    CONSTRAINT fk_barang_org      FOREIGN KEY (id_organisasi)
        REFERENCES organisasi (id_organisasi) ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Inventaris barang milik ormawa';


-- -------------------------------------------------------
-- Tabel 6: harga_sewa
-- Tarif sewa harian per barang (FLAT / satu harga untuk semua)
-- -------------------------------------------------------
CREATE TABLE harga_sewa (
    id_harga        INT           NOT NULL AUTO_INCREMENT,
    id_barang       INT           NOT NULL,
    harga_per_hari  DECIMAL(12,2) NOT NULL,
    tanggal_berlaku DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_record   VARCHAR(10)   NOT NULL DEFAULT 'aktif',
    PRIMARY KEY (id_harga),
    CONSTRAINT fk_harga_barang FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Tarif sewa harian per barang (flat, tanpa level & diskon)';


-- -------------------------------------------------------
-- Tabel 7: peminjam
-- Profil akademik civitas mahasiswa penyewa
-- -------------------------------------------------------
CREATE TABLE peminjam (
    id_peminjam INT          NOT NULL AUTO_INCREMENT,
    id_user     INT          NOT NULL,
    npm         VARCHAR(255) NULL,
    kelas       VARCHAR(255) NULL,
    fakultas    VARCHAR(255) NULL,
    jurusan     VARCHAR(255) NULL,
    kontak      VARCHAR(255) NULL,
    email       VARCHAR(255) NULL,
    alamat      TEXT         NULL,
    status      VARCHAR(10)  NOT NULL DEFAULT 'aktif',
    PRIMARY KEY (id_peminjam),
    UNIQUE KEY uq_peminjam_user (id_user),
    CONSTRAINT fk_peminjam_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Profil mahasiswa penyewa (civitas akademika)';


-- -------------------------------------------------------
-- Tabel 8: penyewaan
-- Header transaksi penyewaan barang
-- (pembayaran lunas dilakukan setelah barang diambil)
-- -------------------------------------------------------
CREATE TABLE penyewaan (
    id_sewa                  INT           NOT NULL AUTO_INCREMENT,
    kode_sewa                VARCHAR(255)  NOT NULL,
    id_peminjam              INT           NOT NULL,
    id_organisasi            INT           NOT NULL,
    tanggal_sewa             DATETIME      NOT NULL,
    tanggal_rencana_kembali  DATETIME      NOT NULL,
    tanggal_aktual_kembali   DATETIME      NULL,
    status_penyewaan         VARCHAR(50)   NOT NULL DEFAULT 'menunggu',
    total_harga              DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    catatan                  TEXT          NULL,
    id_admin                 INT           NULL,
    created_at               DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at               DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
                                                    ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id_sewa),
    UNIQUE KEY uq_kode_sewa (kode_sewa),
    CONSTRAINT fk_sewa_peminjam   FOREIGN KEY (id_peminjam)
        REFERENCES peminjam (id_peminjam) ON UPDATE CASCADE,
    CONSTRAINT fk_sewa_organisasi FOREIGN KEY (id_organisasi)
        REFERENCES organisasi (id_organisasi) ON UPDATE CASCADE,
    CONSTRAINT fk_sewa_admin      FOREIGN KEY (id_admin)
        REFERENCES users (id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Header transaksi penyewaan barang ormawa';


-- -------------------------------------------------------
-- Tabel 9: detail_penyewaan
-- Rincian item barang per transaksi penyewaan
-- -------------------------------------------------------
CREATE TABLE detail_penyewaan (
    id_detail           INT           NOT NULL AUTO_INCREMENT,
    id_sewa             INT           NOT NULL,
    id_barang           INT           NOT NULL,
    jumlah              INT           NOT NULL DEFAULT 1,
    harga_satuan        DECIMAL(12,2) NOT NULL,
    subtotal            DECIMAL(12,2) NOT NULL,
    kondisi_saat_pinjam VARCHAR(255)  NULL,
    catatan             TEXT          NULL,
    PRIMARY KEY (id_detail),
    CONSTRAINT fk_detail_sewa   FOREIGN KEY (id_sewa)
        REFERENCES penyewaan (id_sewa) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_detail_barang FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang) ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Detail item barang per transaksi penyewaan';


-- -------------------------------------------------------
-- Tabel 10: pengembalian
-- Rekap proses pengembalian barang sewa
-- -------------------------------------------------------
CREATE TABLE pengembalian (
    id_pengembalian      INT           NOT NULL AUTO_INCREMENT,
    id_sewa              INT           NOT NULL,
    tanggal_dikembalikan DATETIME      NOT NULL,
    status_pengembalian  VARCHAR(50)   NOT NULL DEFAULT 'diterima',
    denda                DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    catatan              TEXT          NULL,
    id_admin             INT           NULL,
    created_at           DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_pengembalian),
    CONSTRAINT fk_kembali_sewa  FOREIGN KEY (id_sewa)
        REFERENCES penyewaan (id_sewa) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_kembali_admin FOREIGN KEY (id_admin)
        REFERENCES users (id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Rekap proses pengembalian barang sewa';


-- -------------------------------------------------------
-- Tabel 11: kondisi_barang_kembali
-- Kondisi fisik per item barang saat dikembalikan
-- -------------------------------------------------------
CREATE TABLE kondisi_barang_kembali (
    id_kondisi      INT           NOT NULL AUTO_INCREMENT,
    id_pengembalian INT           NOT NULL,
    id_barang       INT           NOT NULL,
    kondisi         VARCHAR(50)   NOT NULL,
    deskripsi       TEXT          NULL,
    foto_bukti      VARCHAR(255)  NULL,
    biaya_perbaikan DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id_kondisi),
    CONSTRAINT fk_kondisi_kembali FOREIGN KEY (id_pengembalian)
        REFERENCES pengembalian (id_pengembalian) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_kondisi_barang  FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang) ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Kondisi fisik per item barang saat dikembalikan';


-- -------------------------------------------------------
-- Tabel 12: pembayaran
-- Rekap pembayaran transaksi sewa via QRIS
-- -------------------------------------------------------
CREATE TABLE pembayaran (
    id_pembayaran     INT           NOT NULL AUTO_INCREMENT,
    id_sewa           INT           NOT NULL,
    jenis_pembayaran  VARCHAR(50)   NOT NULL,
    metode_pembayaran VARCHAR(50)   NOT NULL,
    jumlah_bayar      DECIMAL(12,2) NOT NULL,
    tanggal_bayar     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_pembayaran VARCHAR(20)   NOT NULL DEFAULT 'pending',
    bukti_bayar       VARCHAR(255)  NULL,
    keterangan        TEXT          NULL,
    id_admin          INT           NULL,
    PRIMARY KEY (id_pembayaran),
    CONSTRAINT fk_bayar_sewa  FOREIGN KEY (id_sewa)
        REFERENCES penyewaan (id_sewa) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_bayar_admin FOREIGN KEY (id_admin)
        REFERENCES users (id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Rekap pembayaran transaksi sewa via QRIS';


-- -------------------------------------------------------
-- Tabel 13: riwayat_status
-- Audit trail perubahan status transaksi sewa
-- -------------------------------------------------------
CREATE TABLE riwayat_status (
    id_riwayat  INT          NOT NULL AUTO_INCREMENT,
    id_sewa     INT          NOT NULL,
    status_lama VARCHAR(50)  NULL,
    status_baru VARCHAR(50)  NOT NULL,
    keterangan  TEXT         NULL,
    id_user     INT          NULL,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_riwayat),
    CONSTRAINT fk_riwayat_sewa FOREIGN KEY (id_sewa)
        REFERENCES penyewaan (id_sewa) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_riwayat_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Audit trail perubahan status transaksi sewa';


-- -------------------------------------------------------
-- Tabel 14: log_aktivitas
-- Audit trail seluruh aktivitas pengguna di sistem
-- -------------------------------------------------------
CREATE TABLE log_aktivitas (
    id_log     INT          NOT NULL AUTO_INCREMENT,
    id_user    INT          NULL,
    aktivitas  VARCHAR(255) NOT NULL,
    modul      VARCHAR(100) NULL,
    deskripsi  TEXT         NULL,
    ip_address VARCHAR(45)  NULL,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_log),
    CONSTRAINT fk_log_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB COMMENT='Audit trail semua aktivitas pengguna';


-- ============================================================
-- 3. DML — DATA AWAL / SEED DATA
-- (Mencerminkan data awal aplikasi SISEWA)
-- ============================================================

-- -------------------------------------------------------
-- D.1  Seed: Organisasi (4 ormawa)
-- -------------------------------------------------------
INSERT INTO organisasi (nama_organisasi, singkatan, fakultas) VALUES
('Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer', 'BEM FASILKOM', 'FIK'),
('Himpunan Mahasiswa Teknik Informatika',            'HMTI',         'FIK'),
('UKM Multimedia',                                   'MULTIMEDIA',   'Universitas'),
('UKM Musik UPNVJT',                                 'MUSIK',        'Universitas');


-- -------------------------------------------------------
-- D.2  Seed: Users (3 akun: admin, admin ormawa, penyewa)
-- Password hash: bcrypt placeholder
-- -------------------------------------------------------
INSERT INTO users
    (username, password_hash, nama_lengkap, email, no_telepon, role, status)
VALUES
('admin',
 '$2a$12$e8wF4M5K9Z1N2O3P4Q5R6u7S8T9U0V1W2X3Y4Z5A6B7C8D9E0F1G2',
 'Administrator SISEWA',
 'admin.sisewa@upnjatim.ac.id',
 '081234567890',
 'admin',
 'aktif'),

('admin_bem',
 '$2a$12$e8wF4M5K9Z1N2O3P4Q5R6u7S8T9U0V1W2X3Y4Z5A6B7C8D9E0F1G2',
 'Pengurus BEM FASILKOM',
 'bemfasilkom@upnjatim.ac.id',
 '081298765432',
 'admin_ormawa',
 'aktif'),

('civitas1',
 '$2a$12$e8wF4M5K9Z1N2O3P4Q5R6u7S8T9U0V1W2X3Y4Z5A6B7C8D9E0F1G2',
 'Alam Dwi Karunia H.',
 '25082010235@student.upnjatim.ac.id',
 '081398765432',
 'penyewa',
 'aktif');


-- -------------------------------------------------------
-- D.3  Seed: User Organisasi (admin_bem mengelola BEM FASILKOM)
-- -------------------------------------------------------
INSERT INTO user_organisasi (id_user, id_organisasi, jabatan, status) VALUES
(2, 1, 'Koordinator Inventaris', 'aktif');


-- -------------------------------------------------------
-- D.4  Seed: Peminjam (civitas = id_user 3)
-- -------------------------------------------------------
INSERT INTO peminjam (id_user, npm, fakultas, jurusan, kontak, email) VALUES
(3, '25082010235', 'Fakultas Ilmu Komputer', 'Sistem Informasi',
 '081398765432', '25082010235@student.upnjatim.ac.id');


-- -------------------------------------------------------
-- D.5  Seed: Kategori Barang (5 kategori)
-- -------------------------------------------------------
INSERT INTO kategori_barang (nama_kategori, status_record) VALUES
('Elektronik & Audio',  'aktif'),
('Tenda & Outdoor',     'aktif'),
('Kamera & Multimedia', 'aktif'),
('Alat Musik & Konser', 'aktif'),
('Perlengkapan Acara',  'aktif');


-- -------------------------------------------------------
-- D.6  Seed: Barang Inventaris (10 barang, 2 ormawa)
-- -------------------------------------------------------
-- Milik BEM FASILKOM (id_organisasi = 1)
INSERT INTO barang
    (id_kategori, id_organisasi, nama_barang, deskripsi,
     stok_total, stok_tersedia, kondisi, status_record)
VALUES
(1, 1, 'Proyektor Epson EB-X41',
 'Proyektor 3600 lumen, HDMI & VGA, untuk seminar',  3, 3, 'baik',        'aktif'),
(1, 1, 'Speaker Portable JBL PartyBox',
 'Speaker Bluetooth 30W, baterai 12 jam',            5, 5, 'baik',        'aktif'),
(1, 1, 'Microphone Shure SM58',
 'Microphone vokal dinamis profesional',             4, 4, 'sangat_baik', 'aktif'),
(5, 1, 'Meja Lipat Portable',
 'Meja lipat 120x60 cm untuk seminar dan pameran',  10,10, 'baik',        'aktif'),
(5, 1, 'Kursi Lipat',
 'Kursi lipat standar kapasitas 120 kg',            30,30, 'baik',        'aktif');

-- Milik HMTI (id_organisasi = 2)
INSERT INTO barang
    (id_kategori, id_organisasi, nama_barang, deskripsi,
     stok_total, stok_tersedia, kondisi, status_record)
VALUES
(3, 2, 'Kamera DSLR Canon EOS 200D',
 'Kamera 24.2 MP, kit lensa 18-55mm, touchscreen',   2, 2, 'sangat_baik', 'aktif'),
(3, 2, 'Tripod Profesional Benro',
 'Tripod aluminium, beban max 8 kg, tinggi max 170 cm', 4, 4, 'baik',     'aktif'),
(1, 2, 'Laptop Presentasi Lenovo IdeaPad',
 'Intel Core i5, RAM 8GB, SSD 512GB, Windows 11',    2, 2, 'baik',        'aktif'),
(4, 2, 'Keyboard MIDI Arturia KeyLab 61',
 '61 tuts semi-weighted, 16 pad, kompatibel semua DAW', 1, 1, 'baik',     'aktif'),
(2, 2, 'Tenda Dome 6 Person Coleman',
 'Kapasitas 6 orang, waterproof 1500 mm, rangka aluminium', 3, 3, 'baik', 'aktif');


-- -------------------------------------------------------
-- D.7  Seed: Harga Sewa (tarif FLAT per barang, tanpa diskon)
-- -------------------------------------------------------
INSERT INTO harga_sewa (id_barang, harga_per_hari, status_record) VALUES
(1,   75000.00, 'aktif'),  -- Proyektor Epson
(2,   30000.00, 'aktif'),  -- Speaker JBL
(3,   25000.00, 'aktif'),  -- Microphone Shure
(4,    5000.00, 'aktif'),  -- Meja Lipat
(5,    3000.00, 'aktif'),  -- Kursi Lipat
(6,  100000.00, 'aktif'),  -- Kamera DSLR Canon
(7,   15000.00, 'aktif'),  -- Tripod Benro
(8,   50000.00, 'aktif'),  -- Laptop Lenovo
(9,   35000.00, 'aktif'),  -- Keyboard MIDI
(10,  60000.00, 'aktif');  -- Tenda Dome Coleman


-- -------------------------------------------------------
-- D.8  Seed: Transaksi Penyewaan
--   Transaksi 1 (SISEWA-2025-001): 3 hari, tepat waktu
--   Transaksi 2 (SISEWA-2025-002): 2 hari, terlambat 1 hari
-- -------------------------------------------------------
INSERT INTO penyewaan
    (kode_sewa, id_peminjam, id_organisasi,
     tanggal_sewa, tanggal_rencana_kembali, tanggal_aktual_kembali,
     status_penyewaan, total_harga, catatan, id_admin)
VALUES
-- Transaksi 1: 3 hari sewa, 3 barang
-- Proyektor x2 (75rb×3=225rb/unit → 450rb) + Speaker x1 (30rb×3=90rb)
-- + Mic x2 (25rb×3=75rb/unit → 150rb) = 690.000
('SISEWA-2025-001', 1, 1,
 '2025-11-01 09:00:00', '2025-11-04 09:00:00', '2025-11-04 08:30:00',
 'selesai', 690000.00,
 'Seminar Kompetisi Coding tingkat Universitas', 1),

-- Transaksi 2: 2 hari sewa, 3 barang
-- Kamera x1 (100rb×2=200rb) + Tripod x2 (15rb×2=30rb/unit → 60rb)
-- + Laptop x1 (50rb×2=100rb) = 360.000 (+denda 36.000 di pengembalian)
('SISEWA-2025-002', 1, 2,
 '2025-11-05 10:00:00', '2025-11-07 10:00:00', '2025-11-08 14:00:00',
 'selesai', 360000.00,
 'Dokumentasi Seminar Nasional HMTI 2025', 1);


-- -------------------------------------------------------
-- D.9  Seed: Detail Penyewaan (3 item per transaksi)
-- -------------------------------------------------------
-- Transaksi 1 (id_sewa=1) — 3 hari
INSERT INTO detail_penyewaan
    (id_sewa, id_barang, jumlah, harga_satuan, subtotal, kondisi_saat_pinjam)
VALUES
(1, 1, 2, 225000.00, 450000.00, 'baik'),   -- Proyektor ×2 (75rb/hr × 3 hr)
(1, 2, 1,  90000.00,  90000.00, 'baik'),   -- Speaker   ×1 (30rb/hr × 3 hr)
(1, 3, 2,  75000.00, 150000.00, 'baik');   -- Mic       ×2 (25rb/hr × 3 hr)

-- Transaksi 2 (id_sewa=2) — 2 hari
INSERT INTO detail_penyewaan
    (id_sewa, id_barang, jumlah, harga_satuan, subtotal, kondisi_saat_pinjam)
VALUES
(2, 6, 1, 200000.00, 200000.00, 'sangat_baik'), -- Kamera ×1 (100rb/hr × 2 hr)
(2, 7, 2,  30000.00,  60000.00, 'baik'),          -- Tripod ×2 ( 15rb/hr × 2 hr)
(2, 8, 1, 100000.00, 100000.00, 'baik');           -- Laptop ×1 ( 50rb/hr × 2 hr)


-- -------------------------------------------------------
-- D.10 Seed: Pengembalian
-- -------------------------------------------------------
INSERT INTO pengembalian
    (id_sewa, tanggal_dikembalikan, status_pengembalian, denda, catatan, id_admin)
VALUES
(1, '2025-11-04 08:30:00', 'diterima',  0.00,
 'Semua barang kembali lengkap dan dalam kondisi baik', 1),
(2, '2025-11-08 14:00:00', 'diterima', 36000.00,
 'Terlambat 1 hari. Denda Rp 36.000 dikenakan', 1);


-- -------------------------------------------------------
-- D.11 Seed: Kondisi Barang Kembali
-- -------------------------------------------------------
INSERT INTO kondisi_barang_kembali
    (id_pengembalian, id_barang, kondisi, deskripsi, biaya_perbaikan)
VALUES
(1, 1, 'baik',          'Proyektor berfungsi normal, lensa bersih',        0.00),
(1, 2, 'baik',          'Speaker berfungsi normal',                        0.00),
(1, 3, 'sedikit_lecet', 'Goresan halus di bodi, fungsi tidak terganggu',   0.00),
(2, 6, 'baik',          'Kamera sempurna, lensa bersih, aksesori lengkap', 0.00),
(2, 7, 'baik',          'Tripod lengkap, semua kunci berfungsi',           0.00),
(2, 8, 'baik',          'Laptop normal, charger disertakan',               0.00);


-- -------------------------------------------------------
-- D.12 Seed: Pembayaran (QRIS — Lunas setelah pengambilan + Denda jika ada)
-- -------------------------------------------------------
INSERT INTO pembayaran
    (id_sewa, jenis_pembayaran, metode_pembayaran,
     jumlah_bayar, tanggal_bayar, status_pembayaran, keterangan, id_admin)
VALUES
-- Transaksi 1 (Lunas dibayar setelah pengambilan barang)
(1, 'pelunasan', 'qris', 690000.00, '2025-11-01 10:00:00', 'lunas',
 'Pembayaran sewa lunas setelah pengambilan barang via QRIS BEM FASILKOM', 1),

-- Transaksi 2 (Sewa lunas setelah barang diambil, denda dibayar saat pengembalian)
(2, 'pelunasan', 'qris', 360000.00, '2025-11-05 11:00:00', 'lunas',
 'Pembayaran sewa lunas setelah pengambilan barang via QRIS HMTI', 1),
(2, 'denda',     'qris',  36000.00, '2025-11-08 14:35:00', 'lunas',
 'Pembayaran denda keterlambatan 1 hari via QRIS HMTI', 1);


-- -------------------------------------------------------
-- D.13 Seed: Riwayat Status (audit trail penuh)
-- -------------------------------------------------------
INSERT INTO riwayat_status (id_sewa, status_lama, status_baru, keterangan, id_user) VALUES
(1, NULL,           'menunggu',     'Pengajuan sewa dibuat oleh civitas',          3),
(1, 'menunggu',     'disetujui',    'Disetujui oleh admin BEM FASILKOM',           1),
(1, 'disetujui',    'aktif',        'Barang diambil di sekretariat',               1),
(1, 'aktif',        'dikembalikan', 'Barang dikembalikan tepat waktu',             1),
(1, 'dikembalikan', 'selesai',      'Pembayaran lunas, transaksi selesai',         1),
(2, NULL,           'menunggu',     'Pengajuan sewa dibuat oleh civitas',          3),
(2, 'menunggu',     'disetujui',    'Disetujui oleh admin HMTI',                   1),
(2, 'disetujui',    'aktif',        'Barang diambil di sekretariat HMTI',          1),
(2, 'aktif',        'dikembalikan', 'Terlambat 1 hari, denda Rp36.000 dihitung',  1),
(2, 'dikembalikan', 'selesai',      'Semua tagihan lunas',                         1);


-- -------------------------------------------------------
-- D.14 Seed: Log Aktivitas
-- -------------------------------------------------------
INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) VALUES
(2, 'Inisialisasi',       'Sistem',       'Database sisewa_db berhasil diinisialisasi'),
(1, 'Login',              'Autentikasi',  'admin login ke aplikasi SISEWA'),
(3, 'Login',              'Autentikasi',  'civitas login ke aplikasi SISEWA'),
(3, 'Buat Pengajuan',     'Penyewaan',    'Membuat pengajuan SISEWA-2025-001'),
(1, 'Approve Sewa',       'Penyewaan',    'Menyetujui SISEWA-2025-001'),
(1, 'Konfirmasi Kembali', 'Pengembalian', 'Memproses pengembalian SISEWA-2025-001'),
(1, 'Verifikasi Bayar',   'Pembayaran',   'Lunas: SISEWA-2025-001'),
(3, 'Buat Pengajuan',     'Penyewaan',    'Membuat pengajuan SISEWA-2025-002'),
(1, 'Approve Sewa',       'Penyewaan',    'Menyetujui SISEWA-2025-002'),
(1, 'Konfirmasi Kembali', 'Pengembalian', 'Memproses pengembalian SISEWA-2025-002, denda dihitung'),
(1, 'Verifikasi Bayar',   'Pembayaran',   'Lunas + denda: SISEWA-2025-002');


SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- SELESAI — sisewa_db (14 Tabel sesuai aplikasi SISEWA)
-- ============================================================
