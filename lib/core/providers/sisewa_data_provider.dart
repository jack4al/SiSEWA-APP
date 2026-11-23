import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database.dart';

// ============================================================
// 1. DATA MODELS SINKRONISASI SISEWA
// ============================================================

class SyncOrmawa {
  final String id;
  final String namaOrganisasi;
  final String singkatan;
  final String fakultas;
  final String jurusan;
  final String email;
  final String noTelepon;
  final String alamat;
  final String status; // 'aktif', 'nonaktif'
  final int jumlahAdmin;
  final DateTime createdAt;

  SyncOrmawa({
    required this.id,
    required this.namaOrganisasi,
    required this.singkatan,
    required this.fakultas,
    required this.jurusan,
    required this.email,
    required this.noTelepon,
    required this.alamat,
    required this.status,
    required this.jumlahAdmin,
    required this.createdAt,
  });

  SyncOrmawa copyWith({
    String? id,
    String? namaOrganisasi,
    String? singkatan,
    String? fakultas,
    String? jurusan,
    String? email,
    String? noTelepon,
    String? alamat,
    String? status,
    int? jumlahAdmin,
    DateTime? createdAt,
  }) {
    return SyncOrmawa(
      id: id ?? this.id,
      namaOrganisasi: namaOrganisasi ?? this.namaOrganisasi,
      singkatan: singkatan ?? this.singkatan,
      fakultas: fakultas ?? this.fakultas,
      jurusan: jurusan ?? this.jurusan,
      email: email ?? this.email,
      noTelepon: noTelepon ?? this.noTelepon,
      alamat: alamat ?? this.alamat,
      status: status ?? this.status,
      jumlahAdmin: jumlahAdmin ?? this.jumlahAdmin,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SyncBarang {
  final int id;
  final String namaBarang;
  final String kategori;
  final double hargaPerHari;
  final int stokTotal;
  int stokTersedia;
  final String kondisi;
  final String deskripsi;
  final String unitOrmawa;
  final String fotoUrl;

  SyncBarang({
    required this.id,
    required this.namaBarang,
    required this.kategori,
    required this.hargaPerHari,
    required this.stokTotal,
    required this.stokTersedia,
    required this.kondisi,
    required this.deskripsi,
    required this.unitOrmawa,
    required this.fotoUrl,
  });

  int get stokDipinjam => stokTotal - stokTersedia;
  bool get stokHabis => stokTersedia <= 0;
}

class SyncChatMessage {
  final String id;
  final String senderRole; // 'penyewa' atau 'admin_ormawa'
  final String senderName;
  final String senderUsername;
  final String receiverUsername;
  final String ormawaName;
  final String message;
  final DateTime timestamp;
  final String? kodeSewaTerkait;

  SyncChatMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.senderUsername,
    required this.receiverUsername,
    required this.ormawaName,
    required this.message,
    required this.timestamp,
    this.kodeSewaTerkait,
  });
}

class SyncPenyewaan {
  final String id;
  final String kodeSewa;
  final String namaPenyewa;
  final String usernamePenyewa;
  final String npm;
  final String noTelepon;
  final String ormawaTujuan;
  final String keperluan;
  final int barangId;
  final String namaBarang;
  final int jumlah;
  final DateTime tglMulai;
  final DateTime tglKembali;
  final double totalHarga;
  String status; // 'menunggu', 'disetujui', 'selesai', 'ditolak'
  String statusBayar; // 'Belum Bayar (Setelah Pengembalian)', 'Menunggu Verifikasi', 'Lunas', 'Batal'
  final String? catatan;

  SyncPenyewaan({
    required this.id,
    required this.kodeSewa,
    required this.namaPenyewa,
    required this.usernamePenyewa,
    required this.npm,
    required this.noTelepon,
    required this.ormawaTujuan,
    required this.keperluan,
    required this.barangId,
    required this.namaBarang,
    required this.jumlah,
    required this.tglMulai,
    required this.tglKembali,
    required this.totalHarga,
    required this.status,
    required this.statusBayar,
    this.catatan,
  });
}

class SyncPengembalian {
  final String id;
  final String kodeSewa;
  final String namaPenyewa;
  final String npm;
  final String namaBarang;
  final int jumlah;
  final DateTime tglRencanaKembali;
  DateTime? tglAktualKembali;
  String kondisiFisik; // 'baik', 'rusak_ringan', 'rusak_berat'
  double dendaKeterlambatan;
  double biayaKerusakan;
  String status; // 'menunggu_kembali', 'diterima', 'perlu_ganti_rugi'
  String? catatanInspeksi;
  final String unitOrmawa;

  SyncPengembalian({
    required this.id,
    required this.kodeSewa,
    required this.namaPenyewa,
    required this.npm,
    required this.namaBarang,
    required this.jumlah,
    required this.tglRencanaKembali,
    this.tglAktualKembali,
    required this.kondisiFisik,
    required this.dendaKeterlambatan,
    required this.biayaKerusakan,
    required this.status,
    this.catatanInspeksi,
    this.unitOrmawa = '',
  });
}

class SyncPembayaran {
  final String id;
  final String kodePembayaran;
  final String kodeSewa;
  final String namaPenyewa;
  final String usernamePenyewa;
  final String npm;
  final double nominal;
  final String jenisPembayaran; // 'Pelunasan Sewa', 'Ganti Rugi / Denda'
  String metodePembayaran; // 'QRIS Ormawa'
  final DateTime tanggalBayar;
  String status; // 'lunas', 'menunggu_verifikasi', 'ditolak', 'menunggu_pembayaran', 'batal'
  final String nomorRef;
  final String? catatan;
  final String unitOrmawa;

  SyncPembayaran({
    required this.id,
    required this.kodePembayaran,
    required this.kodeSewa,
    required this.namaPenyewa,
    required this.usernamePenyewa,
    required this.npm,
    required this.nominal,
    required this.jenisPembayaran,
    required this.metodePembayaran,
    required this.tanggalBayar,
    required this.status,
    required this.nomorRef,
    this.catatan,
    this.unitOrmawa = '',
  });
}

// ============================================================
// 2. STATE CONTAINER SINKRONISASI
// ============================================================

class SisewaSyncState {
  final List<SyncBarang> barangList;
  final List<SyncPenyewaan> sewaList;
  final List<SyncPengembalian> kembaliList;
  final List<SyncPembayaran> bayarList;
  final List<SyncChatMessage> chatList;
  final List<SyncOrmawa> ormawaList;

  SisewaSyncState({
    required this.barangList,
    required this.sewaList,
    required this.kembaliList,
    required this.bayarList,
    required this.chatList,
    required this.ormawaList,
  });

  SisewaSyncState copyWith({
    List<SyncBarang>? barangList,
    List<SyncPenyewaan>? sewaList,
    List<SyncPengembalian>? kembaliList,
    List<SyncPembayaran>? bayarList,
    List<SyncChatMessage>? chatList,
    List<SyncOrmawa>? ormawaList,
  }) {
    return SisewaSyncState(
      barangList: barangList ?? this.barangList,
      sewaList: sewaList ?? this.sewaList,
      kembaliList: kembaliList ?? this.kembaliList,
      bayarList: bayarList ?? this.bayarList,
      chatList: chatList ?? this.chatList,
      ormawaList: ormawaList ?? this.ormawaList,
    );
  }
}

// ============================================================
// 3. NOTIFIER SINKRONISASI UTAMA
// ============================================================

class SisewaSyncNotifier extends Notifier<SisewaSyncState> {
  @override
  SisewaSyncState build() {
    // Inisialisasi data terpadu & sinkron awal
    final initialBarang = [
      SyncBarang(
        id: 1,
        namaBarang: 'Proyektor Epson EB-X400',
        kategori: 'Elektronik & Audio',
        hargaPerHari: 75000,
        stokTotal: 5,
        stokTersedia: 4,
        kondisi: 'baik',
        deskripsi: 'Proyektor 3300 lumens resolusi XGA jernih untuk presentasi dan seminar.',
        unitOrmawa: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        fotoUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 2,
        namaBarang: 'Sound System Portable',
        kategori: 'Elektronik & Audio',
        hargaPerHari: 110000,
        stokTotal: 3,
        stokTersedia: 2,
        kondisi: 'baik',
        deskripsi: 'Paket speaker aktif 12 inch wireless include bluetooth dan jack audio.',
        unitOrmawa: 'Himpunan Mahasiswa Sistem Informasi',
        fotoUrl: 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 3,
        namaBarang: 'Mic Wireless Shure SM58',
        kategori: 'Elektronik & Audio',
        hargaPerHari: 35000,
        stokTotal: 8,
        stokTersedia: 6,
        kondisi: 'baik',
        deskripsi: 'Mikrofon vokal nirkabel sensitivitas tinggi jangkauan sinyal hingga 30m.',
        unitOrmawa: 'Himpunan Mahasiswa Sistem Informasi',
        fotoUrl: 'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 4,
        namaBarang: 'Tenda Dome Camping 4P',
        kategori: 'Tenda & Outdoor',
        hargaPerHari: 40000,
        stokTotal: 10,
        stokTersedia: 8,
        kondisi: 'baik',
        deskripsi: 'Tenda kemah kapasitas 4 orang bahan waterproof double layer kokoh.',
        unitOrmawa: 'UKM Mahapala',
        fotoUrl: 'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 5,
        namaBarang: 'Bola Basket Molten GG7X Official',
        kategori: 'Olahraga & Lapangan',
        hargaPerHari: 25000,
        stokTotal: 12,
        stokTersedia: 10,
        kondisi: 'baik',
        deskripsi: 'Bola basket kulit composite official match FIBA approved.',
        unitOrmawa: 'UKM Basket',
        fotoUrl: 'https://images.unsplash.com/photo-1519861531473-9200262188bf?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 6,
        namaBarang: 'Papan Skor Digital Portable',
        kategori: 'Olahraga & Lapangan',
        hargaPerHari: 80000,
        stokTotal: 3,
        stokTersedia: 2,
        kondisi: 'baik',
        deskripsi: 'Scoreboard digital LED include remote control dan timer pertandingan.',
        unitOrmawa: 'UKM Basket',
        fotoUrl: 'https://images.unsplash.com/photo-1546519638-68e109498ffc?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 7,
        namaBarang: 'Sound System BEM 15 Inch',
        kategori: 'Elektronik & Audio',
        hargaPerHari: 120000,
        stokTotal: 4,
        stokTersedia: 3,
        kondisi: 'baik',
        deskripsi: 'Paket speaker aktif 15 inch pro outdoor include 2 mic wireless dan bluetooth.',
        unitOrmawa: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        fotoUrl: 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 8,
        namaBarang: 'Mic Wireless Dual BEM',
        kategori: 'Elektronik & Audio',
        hargaPerHari: 40000,
        stokTotal: 6,
        stokTersedia: 5,
        kondisi: 'baik',
        deskripsi: 'Set microphone UHF dual receiver anti-noise cocok untuk MC dan moderator.',
        unitOrmawa: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        fotoUrl: 'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?w=600&auto=format&fit=crop&q=80',
      ),
      SyncBarang(
        id: 9,
        namaBarang: 'Layar Proyektor Tripod 70"',
        kategori: 'Elektronik & Audio',
        hargaPerHari: 30000,
        stokTotal: 5,
        stokTersedia: 5,
        kondisi: 'baik',
        deskripsi: 'Screen projector 70 inch portable stand tripod mudah dipasang di ruang rapat.',
        unitOrmawa: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        fotoUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&auto=format&fit=crop&q=80',
      ),
    ];

    final initialSewa = [
      SyncPenyewaan(
        id: '1',
        kodeSewa: 'SW-2026-001',
        namaPenyewa: 'Fajar Ramadhan',
        usernamePenyewa: 'fajar.ramadhan',
        npm: '2110631170012',
        noTelepon: '081234567890',
        ormawaTujuan: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        keperluan: 'Seminar Nasional Teknologi AI & Robotika',
        barangId: 1,
        namaBarang: '1x Proyektor Epson EB-X400',
        jumlah: 1,
        tglMulai: DateTime.now().subtract(const Duration(days: 1)),
        tglKembali: DateTime.now().add(const Duration(days: 2)),
        totalHarga: 150000,
        status: 'disetujui',
        statusBayar: 'Belum Bayar (Setelah Pengembalian)',
      ),
      SyncPenyewaan(
        id: '2',
        kodeSewa: 'SW-2026-002',
        namaPenyewa: 'Annisa Rahmawati',
        usernamePenyewa: 'annisa.rahma',
        npm: '2210631170045',
        noTelepon: '085712349876',
        ormawaTujuan: 'Himpunan Mahasiswa Sistem Informasi',
        keperluan: 'Workshop Web Development & Bootcamp Frontend',
        barangId: 2,
        namaBarang: '1x Sound System Portable & 2x Mic Wireless',
        jumlah: 1,
        tglMulai: DateTime.now(),
        tglKembali: DateTime.now().add(const Duration(days: 3)),
        totalHarga: 220000,
        status: 'disetujui',
        statusBayar: 'Belum Bayar (Setelah Pengembalian)',
      ),
      SyncPenyewaan(
        id: '3',
        kodeSewa: 'SW-2026-003',
        namaPenyewa: 'Dewi Anggraini',
        usernamePenyewa: 'dewi.ang',
        npm: '2110631170088',
        noTelepon: '081399887766',
        ormawaTujuan: 'UKM Basket',
        keperluan: 'Turnamen Eksternal Liga Mahasiswa',
        barangId: 5,
        namaBarang: '2x Bola Basket Molten GG7X Official',
        jumlah: 2,
        tglMulai: DateTime.now().add(const Duration(days: 1)),
        tglKembali: DateTime.now().add(const Duration(days: 4)),
        totalHarga: 150000,
        status: 'menunggu',
        statusBayar: 'Belum Bayar (Setelah Pengembalian)',
      ),
      SyncPenyewaan(
        id: '4',
        kodeSewa: 'SW-2026-004',
        namaPenyewa: 'Rian Pratama',
        usernamePenyewa: 'rian.pratama',
        npm: '2010631170034',
        noTelepon: '082155443322',
        ormawaTujuan: 'UKM Mahapala',
        keperluan: 'Kemah Bakti Mahasiswa di Gunung Puntang',
        barangId: 4,
        namaBarang: '2x Tenda Dome Camping 4P',
        jumlah: 2,
        tglMulai: DateTime.now().subtract(const Duration(days: 5)),
        tglKembali: DateTime.now().subtract(const Duration(days: 1)),
        totalHarga: 260000,
        status: 'selesai',
        statusBayar: 'Lunas',
      ),
      SyncPenyewaan(
        id: '5',
        kodeSewa: 'SW-2026-005',
        namaPenyewa: 'Budi Santoso',
        usernamePenyewa: 'budi.santoso',
        npm: '2210631170090',
        noTelepon: '087811223344',
        ormawaTujuan: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        keperluan: 'Peminjaman Pribadi di Luar Kampus',
        barangId: 1,
        namaBarang: '1x Proyektor Epson EB-X400',
        jumlah: 1,
        tglMulai: DateTime.now().subtract(const Duration(days: 7)),
        tglKembali: DateTime.now().subtract(const Duration(days: 6)),
        totalHarga: 75000,
        status: 'ditolak',
        statusBayar: 'Batal',
      ),
    ];

    final initialKembali = [
      SyncPengembalian(
        id: '1',
        kodeSewa: 'SW-2026-001',
        namaPenyewa: 'Fajar Ramadhan',
        npm: '2110631170012',
        namaBarang: 'Proyektor Epson EB-X400 (1 Unit)',
        jumlah: 1,
        tglRencanaKembali: DateTime.now().add(const Duration(days: 2)),
        kondisiFisik: 'baik',
        dendaKeterlambatan: 0,
        biayaKerusakan: 0,
        status: 'menunggu_kembali',
        catatanInspeksi: 'Belum dikembalikan ke sekretariat ormawa',
        unitOrmawa: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
      ),
      SyncPengembalian(
        id: '2',
        kodeSewa: 'SW-2026-002',
        namaPenyewa: 'Annisa Rahmawati',
        npm: '2210631170045',
        namaBarang: 'Sound System Portable & 2 Mic Wireless',
        jumlah: 1,
        tglRencanaKembali: DateTime.now().subtract(const Duration(days: 1)),
        tglAktualKembali: DateTime.now(),
        kondisiFisik: 'rusak_ringan',
        dendaKeterlambatan: 25000,
        biayaKerusakan: 50000,
        status: 'perlu_ganti_rugi',
        catatanInspeksi: 'Terlambat 1 hari. 1 mic baret di bagian switch. Menunggu verifikasi bukti ganti rugi.',
        unitOrmawa: 'Himpunan Mahasiswa Sistem Informasi',
      ),
      SyncPengembalian(
        id: '3',
        kodeSewa: 'SW-2026-004',
        namaPenyewa: 'Rian Pratama',
        npm: '2010631170034',
        namaBarang: 'Tenda Dome Camping 4P (2 Unit)',
        jumlah: 2,
        tglRencanaKembali: DateTime.now().subtract(const Duration(days: 1)),
        tglAktualKembali: DateTime.now().subtract(const Duration(days: 1)),
        kondisiFisik: 'baik',
        dendaKeterlambatan: 0,
        biayaKerusakan: 0,
        status: 'diterima',
        catatanInspeksi: 'Kondisi pasak & frame lengkap, bersih, siap disimpan kembali di gudang.',
        unitOrmawa: 'UKM Mahapala',
      ),
    ];

    final initialBayar = [
      SyncPembayaran(
        id: '1',
        kodePembayaran: 'PAY-2026-001',
        kodeSewa: 'SW-2026-001',
        namaPenyewa: 'Fajar Ramadhan',
        usernamePenyewa: 'fajar.ramadhan',
        npm: '2110631170012',
        nominal: 150000,
        jenisPembayaran: 'Pelunasan Sewa',
        metodePembayaran: 'QRIS Ormawa (BEM FASILKOM)',
        tanggalBayar: DateTime.now().subtract(const Duration(days: 1)),
        status: 'lunas',
        nomorRef: 'QRIS-NMID-8849201',
        catatan: 'Pembayaran sewa proyektor seminar AI',
        unitOrmawa: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
      ),
      SyncPembayaran(
        id: '2',
        kodePembayaran: 'PAY-2026-002',
        kodeSewa: 'SW-2026-002',
        namaPenyewa: 'Annisa Rahmawati',
        usernamePenyewa: 'annisa.rahma',
        npm: '2210631170045',
        nominal: 220000,
        jenisPembayaran: 'Pelunasan Sewa',
        metodePembayaran: 'QRIS Ormawa (HIMASIFO)',
        tanggalBayar: DateTime.now().subtract(const Duration(days: 2)),
        status: 'menunggu_verifikasi',
        nomorRef: 'QRIS-NMID-99238',
        catatan: 'Pelunasan sewa sound system & 2 mic setelah barang dikembalikan',
        unitOrmawa: 'Himpunan Mahasiswa Sistem Informasi',
      ),
      SyncPembayaran(
        id: '3',
        kodePembayaran: 'PAY-2026-004',
        kodeSewa: 'SW-2026-004',
        namaPenyewa: 'Rian Pratama',
        usernamePenyewa: 'rian.pratama',
        npm: '2010631170034',
        nominal: 260000,
        jenisPembayaran: 'Pelunasan Sewa',
        metodePembayaran: 'QRIS Ormawa (MAHAPALA)',
        tanggalBayar: DateTime.now().subtract(const Duration(days: 1)),
        status: 'lunas',
        nomorRef: 'QRIS-NMID-01492',
        catatan: 'Diterima tunai di sekretariat ormawa saat serah terima tenda',
        unitOrmawa: 'UKM Mahapala',
      ),
      SyncPembayaran(
        id: '4',
        kodePembayaran: 'PAY-2026-005',
        kodeSewa: 'SW-2026-002',
        namaPenyewa: 'Annisa Rahmawati',
        usernamePenyewa: 'annisa.rahma',
        npm: '2210631170045',
        nominal: 75000,
        jenisPembayaran: 'Ganti Rugi / Denda',
        metodePembayaran: 'QRIS Ormawa',
        tanggalBayar: DateTime.now(),
        status: 'menunggu_verifikasi',
        nomorRef: 'QRIS-NMID-01823',
        catatan: 'Kompensasi perbaikan mic wireless baret & denda telat 1 hari',
        unitOrmawa: 'Himpunan Mahasiswa Sistem Informasi',
      ),
    ];

    final initialChat = [
      SyncChatMessage(
        id: '1',
        senderRole: 'penyewa',
        senderName: 'Fajar Ramadhan',
        senderUsername: 'fajar.ramadhan',
        receiverUsername: 'bem_fasilkom',
        ormawaName: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        message:
            'Halo Admin BEM FASILKOM, apakah proyektor Epson EB-X400 untuk seminar AI bisa saya ambil pagi ini di sekre?',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        kodeSewaTerkait: 'SW-2026-001',
      ),
      SyncChatMessage(
        id: '2',
        senderRole: 'admin_ormawa',
        senderName: 'Admin BEM FASILKOM',
        senderUsername: 'bem_fasilkom',
        receiverUsername: 'fajar.ramadhan',
        ormawaName: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        message:
            'Halo Fajar! Ya, unit proyektor dan kabel roll sudah kami siapkan di meja sekre BEM. Silakan bawa KTM fisik saat serah terima ya.',
        timestamp:
            DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
        kodeSewaTerkait: 'SW-2026-001',
      ),
      SyncChatMessage(
        id: '3',
        senderRole: 'penyewa',
        senderName: 'Annisa Rahmawati',
        senderUsername: 'annisa.rahma',
        receiverUsername: 'himasifo',
        ormawaName: 'Himpunan Mahasiswa Sistem Informasi',
        message:
            'Permisi min, saya sudah bayar pelunasan via QRIS HIMASIFO untuk sewa sound system & kompensasi mic ya.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 50)),
        kodeSewaTerkait: 'SW-2026-002',
      ),
      SyncChatMessage(
        id: '4',
        senderRole: 'admin_ormawa',
        senderName: 'Bendahara HIMASIFO',
        senderUsername: 'himasifo',
        receiverUsername: 'annisa.rahma',
        ormawaName: 'Himpunan Mahasiswa Sistem Informasi',
        message:
            'Baik Annisa, bukti pembayaran QRIS sudah masuk dan terverifikasi di pembukuan kami.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
        kodeSewaTerkait: 'SW-2026-002',
      ),
      SyncChatMessage(
        id: '5',
        senderRole: 'penyewa',
        senderName: 'Dewi Anggraini',
        senderUsername: 'dewi.ang',
        receiverUsername: 'ukm_basket',
        ormawaName: 'UKM Basket',
        message:
            'Halo UKM Basket, untuk peminjaman bola basket Molten GG7X apakah sudah termasuk pompa & tas bola?',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        kodeSewaTerkait: 'SW-2026-003',
      ),
      SyncChatMessage(
        id: '6',
        senderRole: 'admin_ormawa',
        senderName: 'Pengurus UKM Basket',
        senderUsername: 'ukm_basket',
        receiverUsername: 'dewi.ang',
        ormawaName: 'UKM Basket',
        message:
            'Sudah include tas bola dan pompa portable kak. Siap dipakai untuk pertandingan.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 40)),
        kodeSewaTerkait: 'SW-2026-003',
      ),
    ];

    final initialOrmawa = [
      SyncOrmawa(
        id: '1',
        namaOrganisasi: 'Badan Eksekutif Mahasiswa Fakultas Ilmu Komputer',
        singkatan: 'BEM FASILKOM',
        fakultas: 'FIK',
        jurusan: 'Fakultas Ilmu Komputer',
        email: 'bem.fasilkom@univ.ac.id',
        noTelepon: '081234567890',
        alamat: 'Gedung FIK Lt. 1, Ruang 102',
        status: 'aktif',
        jumlahAdmin: 1,
        createdAt: DateTime(2026, 1, 10),
      ),
      SyncOrmawa(
        id: '2',
        namaOrganisasi: 'Himpunan Mahasiswa Sistem Informasi',
        singkatan: 'HIMASIFO',
        fakultas: 'FIK',
        jurusan: 'Sistem Informasi',
        email: 'himasifo@univ.ac.id',
        noTelepon: '082211445566',
        alamat: 'Gedung FIK Lt. 2, Ruang 204',
        status: 'aktif',
        jumlahAdmin: 0,
        createdAt: DateTime(2026, 1, 15),
      ),
      SyncOrmawa(
        id: '3',
        namaOrganisasi: 'UKM Basket',
        singkatan: 'BASKET',
        fakultas: 'Universitas',
        jurusan: 'Lintas Fakultas',
        email: 'basket@univ.ac.id',
        noTelepon: '085711223344',
        alamat: 'Gedung PKM & Lapangan Olahraga',
        status: 'aktif',
        jumlahAdmin: 0,
        createdAt: DateTime(2026, 2, 1),
      ),
      SyncOrmawa(
        id: '4',
        namaOrganisasi: 'UKM Mahapala',
        singkatan: 'MAHAPALA',
        fakultas: 'Universitas',
        jurusan: 'Lintas Fakultas',
        email: 'mahapala@univ.ac.id',
        noTelepon: '081399887766',
        alamat: 'Sekretariat Mahapala PKM',
        status: 'aktif',
        jumlahAdmin: 0,
        createdAt: DateTime(2026, 2, 14),
      ),
    ];

    Future.microtask(() => fetchOrmawaFromDb());

    return SisewaSyncState(
      barangList: initialBarang,
      sewaList: initialSewa,
      kembaliList: initialKembali,
      bayarList: initialBayar,
      chatList: initialChat,
      ormawaList: initialOrmawa,
    );
  }

  // ===== FITUR CHAT SINKRON (CIVITAS & ORMAWA) =====

  /// Kirim pesan chat secara real-time
  void kirimPesan({
    required String senderRole,
    required String senderName,
    required String senderUsername,
    required String receiverUsername,
    required String ormawaName,
    required String message,
    String? kodeSewaTerkait,
  }) {
    final newChat = SyncChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderRole: senderRole,
      senderName: senderName,
      senderUsername: senderUsername,
      receiverUsername: receiverUsername,
      ormawaName: ormawaName,
      message: message,
      timestamp: DateTime.now(),
      kodeSewaTerkait: kodeSewaTerkait,
    );

    state = state.copyWith(
      chatList: [...state.chatList, newChat],
    );
  }

  static const double biayaLayananSisewa = 2500.0;

  // ===== AKSI DARI SISI CIVITAS (PENYEWA) =====

  /// Civitas mengajukan permohonan sewa baru
  void ajukanSewaBaru({
    required SyncBarang barang,
    required String namaPenyewa,
    required String usernamePenyewa,
    required String npm,
    required String noTelepon,
    required String keperluan,
    required DateTime tglMulai,
    required DateTime tglKembali,
    required int jumlah,
  }) {
    final durasiHari = tglKembali.difference(tglMulai).inDays + 1;
    final safeDurasi = durasiHari > 0 ? durasiHari : 1;
    final subtotalSewa = barang.hargaPerHari * jumlah * safeDurasi;
    final total = subtotalSewa + biayaLayananSisewa;
    final kodeSewa = 'SW-2026-00${state.sewaList.length + 1}';

    final newSewa = SyncPenyewaan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      kodeSewa: kodeSewa,
      namaPenyewa: namaPenyewa,
      usernamePenyewa: usernamePenyewa,
      npm: npm,
      noTelepon: noTelepon,
      ormawaTujuan: barang.unitOrmawa,
      keperluan: keperluan,
      barangId: barang.id,
      namaBarang: '${jumlah}x ${barang.namaBarang}',
      jumlah: jumlah,
      tglMulai: tglMulai,
      tglKembali: tglKembali,
      totalHarga: total,
      status: 'menunggu',
      statusBayar: 'Menunggu Persetujuan Ormawa',
    );

    // Terbitkan tagihan pembayaran terkait
    final newBayar = SyncPembayaran(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      kodePembayaran: 'PAY-2026-00${state.bayarList.length + 1}',
      kodeSewa: kodeSewa,
      namaPenyewa: namaPenyewa,
      usernamePenyewa: usernamePenyewa,
      npm: npm,
      nominal: total,
      jenisPembayaran: 'Pelunasan Sewa',
      metodePembayaran: 'QRIS Ormawa (${barang.unitOrmawa})',
      tanggalBayar: DateTime.now(),
      status: 'menunggu_pembayaran',
      nomorRef: 'INV-$kodeSewa',
      catatan: 'Tagihan sewa ${barang.namaBarang} ke ${barang.unitOrmawa}',
      unitOrmawa: barang.unitOrmawa,
    );

    // Pengembalian TIDAK dibuat sebelum disetujui (mencegah data hantu jika ditolak)
    state = state.copyWith(
      sewaList: [newSewa, ...state.sewaList],
      bayarList: [newBayar, ...state.bayarList],
    );
  }

  /// Civitas mengirim bukti pembayaran (Transfer / QRIS)
  void kirimBuktiPembayaran({
    required SyncPenyewaan sewa,
    required double nominal,
    required String metode,
    required String nomorRef,
    String? catatan,
  }) {
    final kodePay = 'PAY-2026-00${state.bayarList.length + 1}';
    final newBayar = SyncPembayaran(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      kodePembayaran: kodePay,
      kodeSewa: sewa.kodeSewa,
      namaPenyewa: sewa.namaPenyewa,
      usernamePenyewa: sewa.usernamePenyewa,
      npm: sewa.npm,
      nominal: nominal,
      jenisPembayaran: 'Pelunasan Sewa',
      metodePembayaran: metode,
      tanggalBayar: DateTime.now(),
      status: 'menunggu_verifikasi',
      nomorRef: nomorRef,
      catatan: catatan ?? 'Bukti pembayaran dikirimkan oleh civitas via aplikasi SISEWA',
      unitOrmawa: sewa.ormawaTujuan,
    );

    // Update status bayar di sewaList
    final updatedSewa = state.sewaList.map((s) {
      if (s.id == sewa.id) {
        s.statusBayar = 'Menunggu Verifikasi';
      }
      return s;
    }).toList();

    state = state.copyWith(
      sewaList: updatedSewa,
      bayarList: [newBayar, ...state.bayarList],
    );
  }

  // ===== AKSI DARI SISI ORMAWA (ADMIN) =====

  /// Ormawa menyetujui pengajuan sewa civitas
  bool approveSewa(String id) {
    SyncPenyewaan? targetSewa;
    for (final s in state.sewaList) {
      if (s.id == id) {
        targetSewa = s;
        break;
      }
    }
    if (targetSewa == null) return false;

    // Cek ketersediaan stok
    SyncBarang? targetBarang;
    for (final b in state.barangList) {
      if (b.id == targetSewa.barangId) {
        targetBarang = b;
        break;
      }
    }

    if (targetBarang != null && targetBarang.stokTersedia < targetSewa.jumlah) {
      // Stok tidak cukup, tidak bisa disetujui (mencegah overbooking)
      return false;
    }

    // Kurangi stok barang secara immutable
    final updatedBarangList = state.barangList.map((b) {
      if (b.id == targetSewa!.barangId) {
        final newTersedia = (b.stokTersedia - targetSewa.jumlah).clamp(0, b.stokTotal);
        return SyncBarang(
          id: b.id,
          namaBarang: b.namaBarang,
          kategori: b.kategori,
          hargaPerHari: b.hargaPerHari,
          stokTotal: b.stokTotal,
          stokTersedia: newTersedia,
          kondisi: b.kondisi,
          deskripsi: b.deskripsi,
          unitOrmawa: b.unitOrmawa,
          fotoUrl: b.fotoUrl,
        );
      }
      return b;
    }).toList();

    final updatedSewa = state.sewaList.map((s) {
      if (s.id == id) {
        s.status = 'disetujui';
        if (s.statusBayar != 'Lunas' && s.statusBayar != 'Menunggu Verifikasi') {
          s.statusBayar = 'Belum Bayar (Setelah Pengembalian)';
        }
      }
      return s;
    }).toList();

    // Buat entri pengembalian otomatis setelah sewa resmi disetujui
    final existingKembali = state.kembaliList.any((k) => k.kodeSewa == targetSewa!.kodeSewa);
    List<SyncPengembalian> updatedKembali = state.kembaliList;
    if (!existingKembali) {
      final newKembali = SyncPengembalian(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        kodeSewa: targetSewa.kodeSewa,
        namaPenyewa: targetSewa.namaPenyewa,
        npm: targetSewa.npm,
        namaBarang: targetSewa.namaBarang,
        jumlah: targetSewa.jumlah,
        tglRencanaKembali: targetSewa.tglKembali,
        kondisiFisik: 'baik',
        dendaKeterlambatan: 0,
        biayaKerusakan: 0,
        status: 'menunggu_kembali',
        catatanInspeksi: 'Penyewaan telah disetujui, menunggu jadwal pengembalian barang.',
        unitOrmawa: targetSewa.ormawaTujuan,
      );
      updatedKembali = [newKembali, ...state.kembaliList];
    }

    state = state.copyWith(
      sewaList: updatedSewa,
      barangList: updatedBarangList,
      kembaliList: updatedKembali,
    );
    return true;
  }

  /// Ormawa menolak pengajuan sewa civitas
  void rejectSewa(String id) {
    SyncPenyewaan? targetSewa;
    final updatedSewa = state.sewaList.map((s) {
      if (s.id == id) {
        targetSewa = s;
        s.status = 'ditolak';
        s.statusBayar = 'Batal';
      }
      return s;
    }).toList();

    List<SyncPengembalian> updatedKembali = state.kembaliList;
    List<SyncPembayaran> updatedBayar = state.bayarList;

    if (targetSewa != null) {
      final kode = targetSewa!.kodeSewa;
      // Hapus entri pengembalian jika ada
      updatedKembali = state.kembaliList.where((k) => k.kodeSewa != kode).toList();
      // Batalkan tagihan pembayaran yang belum lunas
      updatedBayar = state.bayarList.map((b) {
        if (b.kodeSewa == kode && b.status != 'lunas') {
          return SyncPembayaran(
            id: b.id,
            kodePembayaran: b.kodePembayaran,
            kodeSewa: b.kodeSewa,
            namaPenyewa: b.namaPenyewa,
            usernamePenyewa: b.usernamePenyewa,
            npm: b.npm,
            nominal: b.nominal,
            jenisPembayaran: b.jenisPembayaran,
            metodePembayaran: b.metodePembayaran,
            tanggalBayar: b.tanggalBayar,
            status: 'batal',
            nomorRef: b.nomorRef,
            catatan: 'Permohonan sewa ditolak oleh ormawa',
            unitOrmawa: b.unitOrmawa,
          );
        }
        return b;
      }).toList();
    }

    state = state.copyWith(
      sewaList: updatedSewa,
      kembaliList: updatedKembali,
      bayarList: updatedBayar,
    );
  }

  /// Ormawa mencatat inspeksi fisik & penerimaan barang kembali
  void selesaikanPengembalian({
    required String kodeSewa,
    required String kondisiFisik,
    required double denda,
    required double biayaKerusakan,
    required String catatan,
  }) {
    final updatedKembali = state.kembaliList.map((k) {
      if (k.kodeSewa == kodeSewa) {
        k.tglAktualKembali = DateTime.now();
        k.kondisiFisik = kondisiFisik;
        k.dendaKeterlambatan = denda;
        k.biayaKerusakan = biayaKerusakan;
        k.status = (denda > 0 || biayaKerusakan > 0) ? 'perlu_ganti_rugi' : 'diterima';
        k.catatanInspeksi = catatan;
      }
      return k;
    }).toList();

    // Pulihkan stok barang secara immutable dan tandai sewa selesai
    SyncPenyewaan? targetSewa;
    final updatedSewa = state.sewaList.map((s) {
      if (s.kodeSewa == kodeSewa) {
        targetSewa = s;
        s.status = 'selesai';
        if (s.statusBayar != 'Lunas' && s.statusBayar != 'Menunggu Verifikasi') {
          s.statusBayar = 'Menunggu Pembayaran';
        }
      }
      return s;
    }).toList();

    final sewaItem = targetSewa ??
        state.sewaList.firstWhere(
          (s) => s.kodeSewa == kodeSewa,
          orElse: () => state.sewaList.first,
        );

    final updatedBarangList = state.barangList.map((b) {
      if (b.id == sewaItem.barangId) {
        final restored = (b.stokTersedia + sewaItem.jumlah).clamp(0, b.stokTotal);
        return SyncBarang(
          id: b.id,
          namaBarang: b.namaBarang,
          kategori: b.kategori,
          hargaPerHari: b.hargaPerHari,
          stokTotal: b.stokTotal,
          stokTersedia: restored,
          kondisi: b.kondisi,
          deskripsi: b.deskripsi,
          unitOrmawa: b.unitOrmawa,
          fotoUrl: b.fotoUrl,
        );
      }
      return b;
    }).toList();

    // Otomatis terbitkan / perbarui tagihan pembayaran pasca-pengembalian
    final totalTagihan = sewaItem.totalHarga + denda + biayaKerusakan;

    final existingBayarIndex =
        state.bayarList.indexWhere((b) => b.kodeSewa == kodeSewa);
    final List<SyncPembayaran> updatedBayarList = List.from(state.bayarList);

    if (existingBayarIndex >= 0) {
      final existing = state.bayarList[existingBayarIndex];
      if (existing.status != 'lunas') {
        updatedBayarList[existingBayarIndex] = SyncPembayaran(
          id: existing.id,
          kodePembayaran: existing.kodePembayaran,
          kodeSewa: existing.kodeSewa,
          namaPenyewa: existing.namaPenyewa,
          usernamePenyewa: existing.usernamePenyewa,
          npm: existing.npm,
          nominal: totalTagihan,
          jenisPembayaran: (denda > 0 || biayaKerusakan > 0)
              ? 'Pelunasan Sewa & Denda / Kerusakan'
              : 'Pelunasan Sewa',
          metodePembayaran: existing.metodePembayaran,
          tanggalBayar: DateTime.now(),
          status: existing.status == 'menunggu_verifikasi'
              ? 'menunggu_verifikasi'
              : 'menunggu_pembayaran',
          nomorRef: existing.nomorRef,
          catatan: catatan.isNotEmpty ? catatan : existing.catatan,
          unitOrmawa: sewaItem.ormawaTujuan,
        );
      }
    } else {
      final newBayar = SyncPembayaran(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        kodePembayaran: 'PAY-2026-00${state.bayarList.length + 1}',
        kodeSewa: kodeSewa,
        namaPenyewa: sewaItem.namaPenyewa,
        usernamePenyewa: sewaItem.usernamePenyewa,
        npm: sewaItem.npm,
        nominal: totalTagihan,
        jenisPembayaran: (denda > 0 || biayaKerusakan > 0)
            ? 'Pelunasan Sewa & Denda / Kerusakan'
            : 'Pelunasan Sewa',
        metodePembayaran: 'QRIS Ormawa (${sewaItem.ormawaTujuan})',
        tanggalBayar: DateTime.now(),
        status: 'menunggu_pembayaran',
        nomorRef: 'INV-${sewaItem.kodeSewa}',
        catatan: (denda > 0 || biayaKerusakan > 0)
            ? 'Termasuk denda: Rp ${denda.toInt()} & ganti rugi: Rp ${biayaKerusakan.toInt()}. $catatan'
            : (catatan.isNotEmpty
                ? catatan
                : 'Pelunasan sewa setelah pengembalian barang fisik ke ormawa'),
        unitOrmawa: sewaItem.ormawaTujuan,
      );
      updatedBayarList.insert(0, newBayar);
    }

    state = state.copyWith(
      barangList: updatedBarangList,
      kembaliList: updatedKembali,
      sewaList: updatedSewa,
      bayarList: updatedBayarList,
    );
  }

  /// Civitas mengirimkan bukti pembayaran via QRIS untuk tagihan yang ada
  void submitBuktiPembayaran({
    required String bayarId,
    required String metode,
    required String nomorRef,
    String? catatan,
  }) {
    String? kodeSewaTerkait;
    bool found = false;
    final updatedBayar = state.bayarList.map((b) {
      if (b.id == bayarId || (bayarId.startsWith('pay_') && (b.id == bayarId.replaceFirst('pay_', '') || b.kodeSewa == bayarId.replaceFirst('pay_', '')))) {
        found = true;
        kodeSewaTerkait = b.kodeSewa;
        return SyncPembayaran(
          id: b.id,
          kodePembayaran: b.kodePembayaran,
          kodeSewa: b.kodeSewa,
          namaPenyewa: b.namaPenyewa,
          usernamePenyewa: b.usernamePenyewa,
          npm: b.npm,
          nominal: b.nominal,
          jenisPembayaran: b.jenisPembayaran,
          metodePembayaran: metode,
          tanggalBayar: DateTime.now(),
          status: 'menunggu_verifikasi',
          nomorRef: nomorRef,
          catatan: catatan ?? b.catatan,
          unitOrmawa: b.unitOrmawa,
        );
      }
      return b;
    }).toList();

    if (!found) {
      final sewaMatch = state.sewaList.where((s) =>
          s.id == bayarId ||
          'pay_${s.id}' == bayarId ||
          'pay_${s.kodeSewa}' == bayarId ||
          s.kodeSewa == bayarId).firstOrNull;
      if (sewaMatch != null) {
        kodeSewaTerkait = sewaMatch.kodeSewa;
        final newBayar = SyncPembayaran(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          kodePembayaran: 'PAY-${sewaMatch.kodeSewa}',
          kodeSewa: sewaMatch.kodeSewa,
          namaPenyewa: sewaMatch.namaPenyewa,
          usernamePenyewa: sewaMatch.usernamePenyewa,
          npm: sewaMatch.npm,
          nominal: sewaMatch.totalHarga,
          jenisPembayaran: 'Pelunasan Sewa',
          metodePembayaran: metode,
          tanggalBayar: DateTime.now(),
          status: 'menunggu_verifikasi',
          nomorRef: nomorRef,
          catatan: catatan ?? 'Bukti pembayaran QRIS dikirimkan',
          unitOrmawa: sewaMatch.ormawaTujuan,
        );
        updatedBayar.insert(0, newBayar);
      }
    }

    List<SyncPenyewaan> updatedSewa = state.sewaList;
    if (kodeSewaTerkait != null) {
      updatedSewa = state.sewaList.map((s) {
        if (s.kodeSewa == kodeSewaTerkait) {
          s.statusBayar = 'Menunggu Verifikasi';
        }
        return s;
      }).toList();
    }

    state = state.copyWith(
      bayarList: updatedBayar,
      sewaList: updatedSewa,
    );
  }

  /// Ormawa memverifikasi pembayaran kas
  void verifikasiPembayaran(String id) {
    String? kodeSewaTerkait;
    bool found = false;
    final updatedBayar = state.bayarList.map((b) {
      if (b.id == id || (id.startsWith('pay_') && (b.id == id.replaceFirst('pay_', '') || b.kodeSewa == id.replaceFirst('pay_', '')))) {
        found = true;
        kodeSewaTerkait = b.kodeSewa;
        return SyncPembayaran(
          id: b.id,
          kodePembayaran: b.kodePembayaran,
          kodeSewa: b.kodeSewa,
          namaPenyewa: b.namaPenyewa,
          usernamePenyewa: b.usernamePenyewa,
          npm: b.npm,
          nominal: b.nominal,
          jenisPembayaran: b.jenisPembayaran,
          metodePembayaran: b.metodePembayaran,
          tanggalBayar: b.tanggalBayar,
          status: 'lunas',
          nomorRef: b.nomorRef,
          catatan: b.catatan,
          unitOrmawa: b.unitOrmawa,
        );
      }
      return b;
    }).toList();

    if (!found) {
      final sewaMatch = state.sewaList.where((s) =>
          s.id == id ||
          'pay_${s.id}' == id ||
          'pay_${s.kodeSewa}' == id ||
          s.kodeSewa == id).firstOrNull;
      if (sewaMatch != null) {
        kodeSewaTerkait = sewaMatch.kodeSewa;
        final newBayar = SyncPembayaran(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          kodePembayaran: 'PAY-${sewaMatch.kodeSewa}',
          kodeSewa: sewaMatch.kodeSewa,
          namaPenyewa: sewaMatch.namaPenyewa,
          usernamePenyewa: sewaMatch.usernamePenyewa,
          npm: sewaMatch.npm,
          nominal: sewaMatch.totalHarga,
          jenisPembayaran: 'Pelunasan Sewa',
          metodePembayaran: 'QRIS Ormawa (${sewaMatch.ormawaTujuan})',
          tanggalBayar: DateTime.now(),
          status: 'lunas',
          nomorRef: 'INV-${sewaMatch.kodeSewa}',
          catatan: 'Pembayaran diverifikasi lunas oleh ormawa',
          unitOrmawa: sewaMatch.ormawaTujuan,
        );
        updatedBayar.insert(0, newBayar);
      }
    }

    List<SyncPenyewaan> updatedSewa = state.sewaList;
    if (kodeSewaTerkait != null) {
      updatedSewa = state.sewaList.map((s) {
        if (s.kodeSewa == kodeSewaTerkait) {
          s.statusBayar = 'Lunas';
        }
        return s;
      }).toList();
    }

    state = state.copyWith(
      bayarList: updatedBayar,
      sewaList: updatedSewa,
    );
  }

  /// Ormawa menolak pembayaran (bukti transfer palsu/buram)
  void tolakPembayaran(String id) {
    String? kodeSewaTerkait;
    bool found = false;
    final updatedBayar = state.bayarList.map((b) {
      if (b.id == id || (id.startsWith('pay_') && (b.id == id.replaceFirst('pay_', '') || b.kodeSewa == id.replaceFirst('pay_', '')))) {
        found = true;
        kodeSewaTerkait = b.kodeSewa;
        return SyncPembayaran(
          id: b.id,
          kodePembayaran: b.kodePembayaran,
          kodeSewa: b.kodeSewa,
          namaPenyewa: b.namaPenyewa,
          usernamePenyewa: b.usernamePenyewa,
          npm: b.npm,
          nominal: b.nominal,
          jenisPembayaran: b.jenisPembayaran,
          metodePembayaran: b.metodePembayaran,
          tanggalBayar: b.tanggalBayar,
          status: 'ditolak',
          nomorRef: b.nomorRef,
          catatan: b.catatan,
          unitOrmawa: b.unitOrmawa,
        );
      }
      return b;
    }).toList();

    if (!found) {
      final sewaMatch = state.sewaList.where((s) =>
          s.id == id ||
          'pay_${s.id}' == id ||
          'pay_${s.kodeSewa}' == id ||
          s.kodeSewa == id).firstOrNull;
      if (sewaMatch != null) {
        kodeSewaTerkait = sewaMatch.kodeSewa;
        final newBayar = SyncPembayaran(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          kodePembayaran: 'PAY-${sewaMatch.kodeSewa}',
          kodeSewa: sewaMatch.kodeSewa,
          namaPenyewa: sewaMatch.namaPenyewa,
          usernamePenyewa: sewaMatch.usernamePenyewa,
          npm: sewaMatch.npm,
          nominal: sewaMatch.totalHarga,
          jenisPembayaran: 'Pelunasan Sewa',
          metodePembayaran: 'QRIS Ormawa (${sewaMatch.ormawaTujuan})',
          tanggalBayar: DateTime.now(),
          status: 'ditolak',
          nomorRef: 'INV-${sewaMatch.kodeSewa}',
          catatan: 'Pembayaran ditolak ormawa',
          unitOrmawa: sewaMatch.ormawaTujuan,
        );
        updatedBayar.insert(0, newBayar);
      }
    }

    List<SyncPenyewaan> updatedSewa = state.sewaList;
    if (kodeSewaTerkait != null) {
      updatedSewa = state.sewaList.map((s) {
        if (s.kodeSewa == kodeSewaTerkait) {
          s.statusBayar = 'Pembayaran Ditolak';
        }
        return s;
      }).toList();
    }

    state = state.copyWith(
      bayarList: updatedBayar,
      sewaList: updatedSewa,
    );
  }

  // ===== FITUR KELOLA INVENTARIS BARANG SINKRON =====

  /// Tambah barang inventaris baru
  void tambahBarang({
    required String namaBarang,
    required String kategori,
    required double hargaPerHari,
    required int stokTotal,
    required int stokTersedia,
    required String kondisi,
    required String deskripsi,
    required String unitOrmawa,
    String? fotoUrl,
  }) {
    final nextId = (state.barangList.isNotEmpty
            ? state.barangList.map((b) => b.id).reduce((a, b) => a > b ? a : b)
            : 0) +
        1;

    final newBarang = SyncBarang(
      id: nextId,
      namaBarang: namaBarang,
      kategori: kategori,
      hargaPerHari: hargaPerHari,
      stokTotal: stokTotal,
      stokTersedia: stokTersedia,
      kondisi: kondisi,
      deskripsi: deskripsi,
      unitOrmawa: unitOrmawa,
      fotoUrl: (fotoUrl != null && fotoUrl.isNotEmpty)
          ? fotoUrl
          : 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600&auto=format&fit=crop&q=80',
    );

    state = state.copyWith(
      barangList: [newBarang, ...state.barangList],
    );
  }

  /// Update barang inventaris
  void updateBarang({
    required int id,
    required String namaBarang,
    required String kategori,
    required double hargaPerHari,
    required int stokTotal,
    required int stokTersedia,
    required String kondisi,
    required String deskripsi,
    String? fotoUrl,
  }) {
    final updatedList = state.barangList.map((b) {
      if (b.id == id) {
        return SyncBarang(
          id: id,
          namaBarang: namaBarang,
          kategori: kategori,
          hargaPerHari: hargaPerHari,
          stokTotal: stokTotal,
          stokTersedia: stokTersedia,
          kondisi: kondisi,
          deskripsi: deskripsi,
          unitOrmawa: b.unitOrmawa,
          fotoUrl: fotoUrl ?? b.fotoUrl,
        );
      }
      return b;
    }).toList();

    state = state.copyWith(barangList: updatedList);
  }

  /// Hapus barang inventaris
  void deleteBarang(int id) {
    state = state.copyWith(
      barangList: state.barangList.where((b) => b.id != id).toList(),
    );
  }

  /// Update nama ormawa di seluruh ekosistem transaksi, barang, pembayaran, dan pengembalian
  void updateOrmawaName({
    required String oldName,
    required String newName,
    required String oldSingkatan,
    required String newSingkatan,
  }) {
    bool matches(String target) {
      final t = target.toLowerCase().trim();
      final o = oldName.toLowerCase().trim();
      final s = oldSingkatan.toLowerCase().trim();
      if (t.isEmpty) return false;
      return t.contains(o) || o.contains(t) || t.contains(s) || s.contains(t);
    }

    final updatedBarang = state.barangList.map((b) {
      if (matches(b.unitOrmawa)) {
        return SyncBarang(
          id: b.id,
          namaBarang: b.namaBarang,
          kategori: b.kategori,
          hargaPerHari: b.hargaPerHari,
          stokTotal: b.stokTotal,
          stokTersedia: b.stokTersedia,
          kondisi: b.kondisi,
          deskripsi: b.deskripsi,
          unitOrmawa: newName,
          fotoUrl: b.fotoUrl,
        );
      }
      return b;
    }).toList();

    final updatedSewa = state.sewaList.map((s) {
      if (matches(s.ormawaTujuan)) {
        return SyncPenyewaan(
          id: s.id,
          kodeSewa: s.kodeSewa,
          namaPenyewa: s.namaPenyewa,
          usernamePenyewa: s.usernamePenyewa,
          npm: s.npm,
          noTelepon: s.noTelepon,
          ormawaTujuan: newName,
          keperluan: s.keperluan,
          barangId: s.barangId,
          namaBarang: s.namaBarang,
          jumlah: s.jumlah,
          tglMulai: s.tglMulai,
          tglKembali: s.tglKembali,
          totalHarga: s.totalHarga,
          status: s.status,
          statusBayar: s.statusBayar,
          catatan: s.catatan,
        );
      }
      return s;
    }).toList();

    final updatedBayar = state.bayarList.map((b) {
      if (matches(b.unitOrmawa)) {
        return SyncPembayaran(
          id: b.id,
          kodePembayaran: b.kodePembayaran,
          kodeSewa: b.kodeSewa,
          namaPenyewa: b.namaPenyewa,
          usernamePenyewa: b.usernamePenyewa,
          npm: b.npm,
          nominal: b.nominal,
          jenisPembayaran: b.jenisPembayaran,
          metodePembayaran: b.metodePembayaran
              .replaceAll(oldSingkatan, newSingkatan)
              .replaceAll(oldName, newName),
          tanggalBayar: b.tanggalBayar,
          status: b.status,
          nomorRef: b.nomorRef,
          catatan: b.catatan,
          unitOrmawa: newName,
        );
      }
      return b;
    }).toList();

    final updatedKembali = state.kembaliList.map((k) {
      if (matches(k.unitOrmawa)) {
        return SyncPengembalian(
          id: k.id,
          kodeSewa: k.kodeSewa,
          namaPenyewa: k.namaPenyewa,
          npm: k.npm,
          namaBarang: k.namaBarang,
          jumlah: k.jumlah,
          tglRencanaKembali: k.tglRencanaKembali,
          tglAktualKembali: k.tglAktualKembali,
          kondisiFisik: k.kondisiFisik,
          dendaKeterlambatan: k.dendaKeterlambatan,
          biayaKerusakan: k.biayaKerusakan,
          status: k.status,
          catatanInspeksi: k.catatanInspeksi,
          unitOrmawa: newName,
        );
      }
      return k;
    }).toList();

    state = state.copyWith(
      barangList: updatedBarang,
      sewaList: updatedSewa,
      bayarList: updatedBayar,
      kembaliList: updatedKembali,
    );
  }

  /// Ambil data unit ormawa langsung dari MySQL phpMyAdmin
  Future<void> fetchOrmawaFromDb() async {
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT o.id_organisasi, o.nama_organisasi, o.singkatan, o.fakultas, o.jurusan, "
        "o.alamat, o.email, o.no_telepon, o.status, "
        "COUNT(DISTINCT uo.id_user) as jumlah_admin "
        "FROM organisasi o "
        "LEFT JOIN user_organisasi uo ON uo.id_organisasi = o.id_organisasi "
        "GROUP BY o.id_organisasi "
        "ORDER BY o.id_organisasi ASC",
      );

      if (result.rows.isNotEmpty) {
        final loaded = result.rows.map((row) {
          final rawStatus = row.colByName('status') ?? 'aktif';
          return SyncOrmawa(
            id: row.colByName('id_organisasi') ?? '0',
            namaOrganisasi: row.colByName('nama_organisasi') ?? '',
            singkatan: row.colByName('singkatan') ?? '',
            fakultas: (row.colByName('fakultas') != null && row.colByName('fakultas')!.isNotEmpty)
                ? row.colByName('fakultas')!
                : 'Fakultas',
            jurusan: row.colByName('jurusan') ?? '',
            email: row.colByName('email') ?? '',
            noTelepon: row.colByName('no_telepon') ?? '',
            alamat: (row.colByName('alamat') != null && row.colByName('alamat')!.isNotEmpty)
                ? row.colByName('alamat')!
                : 'Sekretariat Kampus',
            status: rawStatus.isEmpty ? 'aktif' : rawStatus,
            jumlahAdmin: int.tryParse(row.colByName('jumlah_admin') ?? '0') ?? 0,
            createdAt: DateTime.now(),
          );
        }).toList();

        state = state.copyWith(ormawaList: loaded);
      }
    } catch (e) {
      debugPrint('⚠️ Info fetchOrmawaFromDb MySQL: $e');
    }
  }

  /// Update data ormawa secara permanen di database MySQL phpMyAdmin dan memory Riverpod
  Future<void> updateOrmawaFull({
    required String id,
    required String namaOrganisasi,
    required String singkatan,
    required String email,
    required String noTelepon,
    required String alamat,
    required String status,
  }) async {
    final orgId = int.tryParse(id) ?? 0;

    // Cari nama lama untuk sinkronisasi relasi barang/sewa/bayar
    final currentOrg = state.ormawaList.where((o) => o.id == id).firstOrNull;
    final oldName = currentOrg?.namaOrganisasi ?? '';
    final oldSingkatan = currentOrg?.singkatan ?? '';

    // 1. Eksekusi UPDATE langsung ke MySQL phpMyAdmin
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE organisasi SET nama_organisasi = :nama, singkatan = :singkatan, "
      "email = :email, no_telepon = :telp, alamat = :alamat, status = :status, updated_at = NOW() "
      "WHERE id_organisasi = :id",
      {
        "nama": namaOrganisasi.trim(),
        "singkatan": singkatan.trim(),
        "email": email.trim(),
        "telp": noTelepon.trim(),
        "alamat": alamat.trim(),
        "status": status.trim(),
        "id": orgId,
      },
    );

    // 2. Perbarui state ormawaList di Riverpod
    final updatedOrmawaList = state.ormawaList.map((o) {
      if (o.id == id) {
        return SyncOrmawa(
          id: o.id,
          namaOrganisasi: namaOrganisasi.trim(),
          singkatan: singkatan.trim(),
          fakultas: o.fakultas,
          jurusan: o.jurusan,
          email: email.trim(),
          noTelepon: noTelepon.trim(),
          alamat: alamat.trim(),
          status: status,
          jumlahAdmin: o.jumlahAdmin,
          createdAt: o.createdAt,
        );
      }
      return o;
    }).toList();

    state = state.copyWith(ormawaList: updatedOrmawaList);

    // 3. Sinkronkan perubahan nama ke seluruh transaksi, inventaris, dan pembayaran
    if (oldName.isNotEmpty || oldSingkatan.isNotEmpty) {
      updateOrmawaName(
        oldName: oldName,
        newName: namaOrganisasi.trim(),
        oldSingkatan: oldSingkatan,
        newSingkatan: singkatan.trim(),
      );
    }
  }

  /// Tambah data ormawa baru ke database MySQL phpMyAdmin dan memory Riverpod
  Future<void> addOrmawaFull({
    required String nama,
    required String singkatan,
    required String fakultas,
    required String jurusan,
    required String email,
    required String telp,
    required String alamat,
  }) async {
    final conn = await Database.getConnection();
    final insertRes = await conn.execute(
      "INSERT INTO organisasi (nama_organisasi, singkatan, fakultas, jurusan, email, no_telepon, alamat, status) "
      "VALUES (:nama, :singkatan, :fakultas, :jurusan, :email, :telp, :alamat, 'aktif')",
      {
        "nama": nama.trim(),
        "singkatan": singkatan.trim(),
        "fakultas": fakultas.trim(),
        "jurusan": jurusan.trim(),
        "email": email.trim(),
        "telp": telp.trim(),
        "alamat": alamat.trim(),
      },
    );

    final newId = insertRes.lastInsertID.toString();
    final newOrmawa = SyncOrmawa(
      id: newId,
      namaOrganisasi: nama.trim(),
      singkatan: singkatan.trim(),
      fakultas: fakultas.trim(),
      jurusan: jurusan.trim(),
      email: email.trim(),
      noTelepon: telp.trim(),
      alamat: alamat.trim(),
      status: 'aktif',
      jumlahAdmin: 0,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(
      ormawaList: [newOrmawa, ...state.ormawaList],
    );
  }

  /// Toggle status kelembagaan aktif/nonaktif di database MySQL phpMyAdmin
  Future<void> toggleOrmawaStatusFull(String id, String newStatus) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE organisasi SET status = :status, updated_at = NOW() WHERE id_organisasi = :id",
      {
        "status": newStatus,
        "id": int.tryParse(id) ?? 0,
      },
    );

    final updated = state.ormawaList.map((o) {
      if (o.id == id) {
        return o.copyWith(status: newStatus);
      }
      return o;
    }).toList();

    state = state.copyWith(ormawaList: updated);
  }
}

// ============================================================
// 4. GLOBAL RIVERPOD PROVIDER
// ============================================================
final sisewaSyncProvider =
    NotifierProvider<SisewaSyncNotifier, SisewaSyncState>(() {
  return SisewaSyncNotifier();
});
