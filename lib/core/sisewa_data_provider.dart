// ============================================================================
// PUSAT STATE & SINKRONISASI DATA MYSQL SISEWA (SisewaSyncNotifier)
// - Mengambil data real dari MySQL: fetchAllFromDb() (Ormawa, Barang, Sewa, Pengembalian, Pembayaran)
// - Menyimpan transaksi ke MySQL: ajukanSewaBaru, approveSewa, rejectSewa, selesaikanPengembalian,
//   kirimBuktiPembayaran, submitBuktiPembayaran, verifikasiPembayaran, tolakPembayaran, & CRUD Ormawa.
// ============================================================================
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mysql_database.dart';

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
    Future.microtask(() => fetchAllFromDb());

    return SisewaSyncState(
      barangList: [],
      sewaList: [],
      kembaliList: [],
      bayarList: [],
      chatList: [],
      ormawaList: [],
    );
  }

  /// Muat semua data real dari MySQL phpMyAdmin (sisewa_fix_db)
  Future<void> fetchAllFromDb() async {
    await Future.wait([
      fetchOrmawaFromDb(),
      fetchBarangFromDb(),
      fetchPenyewaanFromDb(),
      fetchPengembalianFromDb(),
      fetchPembayaranFromDb(),
    ]);
  }

  /// Ambil data barang real dari MySQL phpMyAdmin
  Future<void> fetchBarangFromDb() async {
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT b.id_barang, b.nama_barang, b.deskripsi, b.foto_barang, "
        "COALESCE(b.harga_per_hari, 0) AS harga_per_hari, "
        "b.stok_total, b.stok_tersedia, b.kondisi, "
        "COALESCE(k.nama_kategori, 'Umum') AS nama_kategori, "
        "COALESCE(o.singkatan, o.nama_organisasi, 'Ormawa') AS unit_ormawa "
        "FROM barang b "
        "LEFT JOIN kategori_barang k ON k.id_kategori = b.id_kategori "
        "LEFT JOIN organisasi o ON o.id_organisasi = b.id_organisasi "
        "JOIN master_status ms ON ms.id_status = b.id_status "
        "WHERE ms.grup_status = 'umum' AND ms.kode_status = 'aktif' "
        "ORDER BY b.id_barang ASC",
      );

      final loaded = result.rows.map((row) {
        return SyncBarang(
          id: int.tryParse(row.colByName('id_barang') ?? '0') ?? 0,
          namaBarang: row.colByName('nama_barang') ?? '',
          kategori: row.colByName('nama_kategori') ?? 'Umum',
          hargaPerHari: double.tryParse(row.colByName('harga_per_hari') ?? '0') ?? 0.0,
          stokTotal: int.tryParse(row.colByName('stok_total') ?? '0') ?? 0,
          stokTersedia: int.tryParse(row.colByName('stok_tersedia') ?? '0') ?? 0,
          kondisi: row.colByName('kondisi') ?? 'baik',
          deskripsi: row.colByName('deskripsi') ?? '',
          unitOrmawa: row.colByName('unit_ormawa') ?? 'Ormawa',
          fotoUrl: row.colByName('foto_barang') ?? '',
        );
      }).toList();
      state = state.copyWith(barangList: loaded);
    } catch (e) {
      debugPrint('⚠️ Info fetchBarangFromDb MySQL: $e');
    }
  }

  /// Ambil data penyewaan real dari MySQL phpMyAdmin
  Future<void> fetchPenyewaanFromDb() async {
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT p.id_sewa, p.kode_sewa, p.tanggal_sewa, p.tanggal_rencana_kembali, "
        "p.total_harga, p.catatan, ms.kode_status AS status_sewa, "
        "u.nama_lengkap, u.username, COALESCE(pm.npm, '') AS npm, "
        "COALESCE(pm.kontak, u.no_telepon, '') AS no_telepon, "
        "COALESCE(o.singkatan, o.nama_organisasi, 'Ormawa') AS ormawa_tujuan, "
        "COALESCE(MIN(dp.id_barang), 0) AS barang_id, "
        "COALESCE(GROUP_CONCAT(b.nama_barang SEPARATOR ', '), 'Barang Sewa') AS nama_barang, "
        "COALESCE(SUM(dp.jumlah), 1) AS total_jumlah, "
        "(SELECT ms_b.kode_status FROM pembayaran pb "
        " JOIN master_status ms_b ON ms_b.id_status = pb.id_status "
        " WHERE pb.id_sewa = p.id_sewa ORDER BY pb.id_pembayaran DESC LIMIT 1) AS status_bayar_kode "
        "FROM penyewaan p "
        "JOIN master_status ms ON ms.id_status = p.id_status "
        "JOIN peminjam pm ON pm.id_peminjam = p.id_peminjam "
        "JOIN users u ON u.id_user = pm.id_user "
        "JOIN organisasi o ON o.id_organisasi = p.id_organisasi "
        "LEFT JOIN detail_penyewaan dp ON dp.id_sewa = p.id_sewa "
        "LEFT JOIN barang b ON b.id_barang = dp.id_barang "
        "GROUP BY p.id_sewa, p.kode_sewa, p.tanggal_sewa, p.tanggal_rencana_kembali, "
        "p.total_harga, p.catatan, ms.kode_status, u.nama_lengkap, u.username, "
        "pm.npm, pm.kontak, u.no_telepon, o.singkatan, o.nama_organisasi "
        "ORDER BY p.id_sewa DESC",
      );

      final loaded = result.rows.map((row) {
        final statusKode = row.colByName('status_sewa') ?? 'menunggu';
        final bayarKode = row.colByName('status_bayar_kode') ?? '';
        String statusBayarLabel = 'Belum Bayar (Setelah Pengembalian)';
        if (bayarKode == 'lunas') {
          statusBayarLabel = 'Lunas';
        } else if (bayarKode == 'menunggu_verifikasi') {
          statusBayarLabel = 'Menunggu Verifikasi';
        } else if (statusKode == 'ditolak' || statusKode == 'dibatalkan') {
          statusBayarLabel = 'Batal';
        }

        return SyncPenyewaan(
          id: row.colByName('id_sewa') ?? '0',
          kodeSewa: row.colByName('kode_sewa') ?? '',
          namaPenyewa: row.colByName('nama_lengkap') ?? '',
          usernamePenyewa: row.colByName('username') ?? '',
          npm: row.colByName('npm') ?? '',
          noTelepon: row.colByName('no_telepon') ?? '',
          ormawaTujuan: row.colByName('ormawa_tujuan') ?? '',
          keperluan: row.colByName('catatan') ?? '-',
          barangId: int.tryParse(row.colByName('barang_id') ?? '0') ?? 0,
          namaBarang: row.colByName('nama_barang') ?? 'Barang Sewa',
          jumlah: int.tryParse(row.colByName('total_jumlah') ?? '1') ?? 1,
          tglMulai: DateTime.tryParse(row.colByName('tanggal_sewa') ?? '') ?? DateTime.now(),
          tglKembali: DateTime.tryParse(row.colByName('tanggal_rencana_kembali') ?? '') ?? DateTime.now(),
          totalHarga: double.tryParse(row.colByName('total_harga') ?? '0') ?? 0.0,
          status: statusKode,
          statusBayar: statusBayarLabel,
          catatan: row.colByName('catatan'),
        );
      }).toList();
      state = state.copyWith(sewaList: loaded);
    } catch (e) {
      debugPrint('⚠️ Info fetchPenyewaanFromDb MySQL: $e');
    }
  }

  /// Ambil data pengembalian real dari MySQL phpMyAdmin
  Future<void> fetchPengembalianFromDb() async {
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT pg.id_pengembalian, p.kode_sewa, p.tanggal_rencana_kembali, "
        "pg.tanggal_dikembalikan, pg.denda, pg.catatan, ms.kode_status AS status_kembali, "
        "u.nama_lengkap, COALESCE(pm.npm, '') AS npm, "
        "COALESCE(o.singkatan, o.nama_organisasi, 'Ormawa') AS unit_ormawa, "
        "COALESCE(GROUP_CONCAT(b.nama_barang SEPARATOR ', '), 'Barang Sewa') AS nama_barang, "
        "COALESCE(SUM(kbk.jumlah), 1) AS total_jumlah, "
        "COALESCE(MAX(kbk.kondisi), 'baik') AS kondisi_fisik, "
        "COALESCE(SUM(kbk.biaya_perbaikan), 0) AS biaya_kerusakan "
        "FROM pengembalian pg "
        "JOIN penyewaan p ON p.id_sewa = pg.id_sewa "
        "JOIN master_status ms ON ms.id_status = pg.id_status "
        "JOIN peminjam pm ON pm.id_peminjam = p.id_peminjam "
        "JOIN users u ON u.id_user = pm.id_user "
        "JOIN organisasi o ON o.id_organisasi = p.id_organisasi "
        "LEFT JOIN kondisi_barang_kembali kbk ON kbk.id_pengembalian = pg.id_pengembalian "
        "LEFT JOIN barang b ON b.id_barang = kbk.id_barang "
        "GROUP BY pg.id_pengembalian, p.kode_sewa, p.tanggal_rencana_kembali, "
        "pg.tanggal_dikembalikan, pg.denda, pg.catatan, ms.kode_status, "
        "u.nama_lengkap, pm.npm, o.singkatan, o.nama_organisasi "
        "ORDER BY pg.id_pengembalian DESC",
      );

      final loaded = result.rows.map((row) {
        return SyncPengembalian(
          id: row.colByName('id_pengembalian') ?? '0',
          kodeSewa: row.colByName('kode_sewa') ?? '',
          namaPenyewa: row.colByName('nama_lengkap') ?? '',
          npm: row.colByName('npm') ?? '',
          namaBarang: row.colByName('nama_barang') ?? 'Barang Sewa',
          jumlah: int.tryParse(row.colByName('total_jumlah') ?? '1') ?? 1,
          tglRencanaKembali: DateTime.tryParse(row.colByName('tanggal_rencana_kembali') ?? '') ?? DateTime.now(),
          tglAktualKembali: DateTime.tryParse(row.colByName('tanggal_dikembalikan') ?? ''),
          kondisiFisik: row.colByName('kondisi_fisik') ?? 'baik',
          dendaKeterlambatan: double.tryParse(row.colByName('denda') ?? '0') ?? 0.0,
          biayaKerusakan: double.tryParse(row.colByName('biaya_kerusakan') ?? '0') ?? 0.0,
          status: row.colByName('status_kembali') ?? 'menunggu_kembali',
          catatanInspeksi: row.colByName('catatan'),
          unitOrmawa: row.colByName('unit_ormawa') ?? '',
        );
      }).toList();
      state = state.copyWith(kembaliList: loaded);
    } catch (e) {
      debugPrint('⚠️ Info fetchPengembalianFromDb MySQL: $e');
    }
  }

  /// Ambil data pembayaran real dari MySQL phpMyAdmin
  Future<void> fetchPembayaranFromDb() async {
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT pb.id_pembayaran, p.kode_sewa, pb.jenis_pembayaran, pb.metode_pembayaran, "
        "pb.jumlah_bayar, pb.tanggal_bayar, pb.keterangan, ms.kode_status AS status_bayar, "
        "u.nama_lengkap, u.username, COALESCE(pm.npm, '') AS npm, "
        "COALESCE(o.singkatan, o.nama_organisasi, 'Ormawa') AS unit_ormawa "
        "FROM pembayaran pb "
        "JOIN penyewaan p ON p.id_sewa = pb.id_sewa "
        "JOIN master_status ms ON ms.id_status = pb.id_status "
        "JOIN peminjam pm ON pm.id_peminjam = p.id_peminjam "
        "JOIN users u ON u.id_user = pm.id_user "
        "JOIN organisasi o ON o.id_organisasi = p.id_organisasi "
        "ORDER BY pb.id_pembayaran DESC",
      );

      final loaded = result.rows.map((row) {
        final idBayar = row.colByName('id_pembayaran') ?? '0';
        final jenisRaw = row.colByName('jenis_pembayaran') ?? 'pelunasan';
        final metodeRaw = row.colByName('metode_pembayaran') ?? 'qris';

        return SyncPembayaran(
          id: idBayar,
          kodePembayaran: 'PAY-${idBayar.padLeft(4, '0')}',
          kodeSewa: row.colByName('kode_sewa') ?? '',
          namaPenyewa: row.colByName('nama_lengkap') ?? '',
          usernamePenyewa: row.colByName('username') ?? '',
          npm: row.colByName('npm') ?? '',
          nominal: double.tryParse(row.colByName('jumlah_bayar') ?? '0') ?? 0.0,
          jenisPembayaran: jenisRaw == 'pelunasan'
              ? 'Pelunasan Sewa'
              : (jenisRaw == 'denda' ? 'Denda Keterlambatan' : 'Ganti Rugi'),
          metodePembayaran: metodeRaw.toUpperCase(),
          tanggalBayar: DateTime.tryParse(row.colByName('tanggal_bayar') ?? '') ?? DateTime.now(),
          status: row.colByName('status_bayar') ?? 'menunggu_pembayaran',
          nomorRef: 'REF-$idBayar',
          catatan: row.colByName('keterangan'),
          unitOrmawa: row.colByName('unit_ormawa') ?? '',
        );
      }).toList();
      state = state.copyWith(bayarList: loaded);
    } catch (e) {
      debugPrint('⚠️ Info fetchPembayaranFromDb MySQL: $e');
    }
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

    _persistAjukanSewaDb(
      kodeSewa: kodeSewa,
      usernamePenyewa: usernamePenyewa,
      barang: barang,
      jumlah: jumlah,
      durasiHari: safeDurasi,
      tglMulai: tglMulai,
      tglKembali: tglKembali,
      totalHarga: total,
      keperluan: keperluan,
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

    _persistKirimBuktiBayarDb(
      kodeSewa: sewa.kodeSewa,
      nominal: nominal,
      metode: metode,
      catatan: '${catatan ?? "Bukti pembayaran dikirim"} (Ref: $nomorRef)',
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

    _persistApproveSewaDb(targetSewa);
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

    if (targetSewa != null) {
      _persistRejectSewaDb(targetSewa!);
    }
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

    _persistSelesaikanPengembalianDb(
      sewaItem: sewaItem,
      kondisiFisik: kondisiFisik,
      denda: denda,
      biayaKerusakan: biayaKerusakan,
      catatan: catatan,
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

    if (kodeSewaTerkait != null) {
      _persistKirimBuktiBayarDb(
        kodeSewa: kodeSewaTerkait!,
        nominal: 0,
        metode: metode,
        catatan: '${catatan ?? "Bukti pembayaran dikirim"} (Ref: $nomorRef)',
        bayarId: bayarId,
      );
    }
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

    _persistStatusPembayaranDb(
      id: id,
      kodeSewa: kodeSewaTerkait,
      statusKode: 'lunas',
      aktivitasLog: 'Verifikasi Bayar',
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

    _persistStatusPembayaranDb(
      id: id,
      kodeSewa: kodeSewaTerkait,
      statusKode: 'ditolak',
      aktivitasLog: 'Tolak Bayar',
    );
  }

  // ===== HELPER PERSISTENSI TRANSAKSI KE MYSQL =====

  String _fmtDt(DateTime dt) =>
      dt.toIso8601String().replaceFirst('T', ' ').split('.').first;

  String _mapMetodeEnum(String raw) {
    final m = raw.toLowerCase();
    if (m.contains('tunai') || m.contains('cash')) return 'tunai';
    if (m.contains('transfer') || m.contains('bank')) return 'transfer';
    return 'qris';
  }

  Future<void> _persistAjukanSewaDb({
    required String kodeSewa,
    required String usernamePenyewa,
    required SyncBarang barang,
    required int jumlah,
    required int durasiHari,
    required DateTime tglMulai,
    required DateTime tglKembali,
    required double totalHarga,
    required String keperluan,
  }) async {
    try {
      final conn = await Database.getConnection();
      final pemRes = await conn.execute(
        "SELECT pm.id_peminjam, u.id_user FROM peminjam pm "
        "JOIN users u ON u.id_user = pm.id_user "
        "WHERE u.username = :username LIMIT 1",
        {"username": usernamePenyewa},
      );
      if (pemRes.rows.isEmpty) return;

      final idPeminjam = int.tryParse(pemRes.rows.first.colByName('id_peminjam') ?? '0') ?? 0;
      final idUser = int.tryParse(pemRes.rows.first.colByName('id_user') ?? '0') ?? 0;

      final brgRes = await conn.execute(
        "SELECT id_organisasi FROM barang WHERE id_barang = :id LIMIT 1",
        {"id": barang.id},
      );
      final idOrg = brgRes.rows.isNotEmpty
          ? (int.tryParse(brgRes.rows.first.colByName('id_organisasi') ?? '1') ?? 1)
          : 1;

      final sewaRes = await conn.execute(
        "INSERT INTO penyewaan (kode_sewa, id_peminjam, id_organisasi, tanggal_sewa, tanggal_rencana_kembali, id_status, total_harga, catatan) "
        "VALUES (:kode, :peminjam, :org, :tglSewa, :tglRencana, "
        "(SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'menunggu' LIMIT 1), "
        ":total, :catatan)",
        {
          "kode": kodeSewa,
          "peminjam": idPeminjam,
          "org": idOrg,
          "tglSewa": _fmtDt(tglMulai),
          "tglRencana": _fmtDt(tglKembali),
          "total": totalHarga,
          "catatan": keperluan,
        },
      );
      final idSewa = sewaRes.lastInsertID.toInt();
      final subtotal = barang.hargaPerHari * jumlah * durasiHari;

      await conn.execute(
        "INSERT INTO detail_penyewaan (id_sewa, id_barang, jumlah, durasi_hari, harga_per_hari, subtotal, kondisi_saat_pinjam) "
        "VALUES (:sewa, :barang, :jml, :durasi, :harga, :sub, 'baik')",
        {
          "sewa": idSewa,
          "barang": barang.id,
          "jml": jumlah,
          "durasi": durasiHari,
          "harga": barang.hargaPerHari,
          "sub": subtotal,
        },
      );

      await conn.execute(
        "INSERT INTO pembayaran (id_sewa, jenis_pembayaran, metode_pembayaran, jumlah_bayar, id_status, keterangan) "
        "VALUES (:sewa, 'pelunasan', 'qris', :total, "
        "(SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = 'menunggu_pembayaran' LIMIT 1), "
        ":ket)",
        {"sewa": idSewa, "total": totalHarga, "ket": 'Tagihan sewa ${barang.namaBarang}'},
      );

      await conn.execute(
        "INSERT INTO riwayat_status_sewa (id_sewa, id_status_lama, id_status_baru, keterangan, id_user) "
        "VALUES (:sewa, NULL, (SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'menunggu' LIMIT 1), "
        "'Pengajuan sewa dibuat oleh civitas', :user)",
        {"sewa": idSewa, "user": idUser},
      );

      await conn.execute(
        "INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) "
        "VALUES (:user, 'Buat Pengajuan', 'Penyewaan', :desc)",
        {"user": idUser, "desc": 'Mengajukan sewa $kodeSewa (${barang.namaBarang})'},
      );

      await fetchAllFromDb();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan pengajuan sewa ke MySQL: $e');
    }
  }

  Future<void> _persistApproveSewaDb(SyncPenyewaan sewa) async {
    try {
      final conn = await Database.getConnection();
      final sewaId = int.tryParse(sewa.id) ?? 0;
      if (sewaId <= 0) return;

      await conn.execute(
        "UPDATE penyewaan SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'disetujui' LIMIT 1), "
        "updated_at = NOW() WHERE id_sewa = :id",
        {"id": sewaId},
      );

      await conn.execute(
        "UPDATE barang SET stok_tersedia = GREATEST(0, stok_tersedia - :jml), "
        "id_status_barang = IF(stok_tersedia - :jml <= 0, "
        "(SELECT id_status FROM master_status WHERE grup_status = 'status_barang' AND kode_status = 'dipinjam' LIMIT 1), id_status_barang), "
        "updated_at = NOW() WHERE id_barang = :barangId",
        {"jml": sewa.jumlah, "barangId": sewa.barangId},
      );

      await conn.execute(
        "INSERT IGNORE INTO pengembalian (id_sewa, tanggal_dikembalikan, id_status, denda, catatan) "
        "VALUES (:sewaId, :tglRencana, "
        "(SELECT id_status FROM master_status WHERE grup_status = 'pengembalian' AND kode_status = 'menunggu_kembali' LIMIT 1), "
        "0, 'Penyewaan disetujui, menunggu jadwal pengembalian barang')",
        {"sewaId": sewaId, "tglRencana": _fmtDt(sewa.tglKembali)},
      );

      await conn.execute(
        "INSERT INTO riwayat_status_sewa (id_sewa, id_status_lama, id_status_baru, keterangan) "
        "VALUES (:sewaId, "
        "(SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'menunggu' LIMIT 1), "
        "(SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'disetujui' LIMIT 1), "
        "'Disetujui oleh admin ormawa')",
        {"sewaId": sewaId},
      );

      await conn.execute(
        "INSERT INTO log_aktivitas (aktivitas, modul, deskripsi) "
        "VALUES ('Approve Sewa', 'Penyewaan', :desc)",
        {"desc": 'Menyetujui pengajuan ${sewa.kodeSewa}'},
      );

      await fetchAllFromDb();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan approve sewa ke MySQL: $e');
    }
  }

  Future<void> _persistRejectSewaDb(SyncPenyewaan sewa) async {
    try {
      final conn = await Database.getConnection();
      final sewaId = int.tryParse(sewa.id) ?? 0;
      if (sewaId <= 0) return;

      await conn.execute(
        "UPDATE penyewaan SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'ditolak' LIMIT 1), "
        "updated_at = NOW() WHERE id_sewa = :id",
        {"id": sewaId},
      );

      await conn.execute(
        "UPDATE pembayaran SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = 'gagal' LIMIT 1) "
        "WHERE id_sewa = :id AND id_status != (SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = 'lunas' LIMIT 1)",
        {"id": sewaId},
      );

      await conn.execute(
        "INSERT INTO riwayat_status_sewa (id_sewa, id_status_lama, id_status_baru, keterangan) "
        "VALUES (:sewaId, "
        "(SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'menunggu' LIMIT 1), "
        "(SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'ditolak' LIMIT 1), "
        "'Pengajuan ditolak oleh admin ormawa')",
        {"sewaId": sewaId},
      );

      await conn.execute(
        "INSERT INTO log_aktivitas (aktivitas, modul, deskripsi) "
        "VALUES ('Tolak Sewa', 'Penyewaan', :desc)",
        {"desc": 'Menolak pengajuan ${sewa.kodeSewa}'},
      );

      await fetchAllFromDb();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan penolakan sewa ke MySQL: $e');
    }
  }

  Future<void> _persistSelesaikanPengembalianDb({
    required SyncPenyewaan sewaItem,
    required String kondisiFisik,
    required double denda,
    required double biayaKerusakan,
    required String catatan,
  }) async {
    try {
      final conn = await Database.getConnection();
      final sewaId = int.tryParse(sewaItem.id) ?? 0;
      if (sewaId <= 0) return;

      final statusKembaliKode = (denda > 0 || biayaKerusakan > 0) ? 'perlu_ganti_rugi' : 'diterima';

      await conn.execute(
        "INSERT INTO pengembalian (id_sewa, tanggal_dikembalikan, id_status, denda, catatan) "
        "VALUES (:sewaId, NOW(), (SELECT id_status FROM master_status WHERE grup_status = 'pengembalian' AND kode_status = :statusKode LIMIT 1), :denda, :catatan) "
        "ON DUPLICATE KEY UPDATE tanggal_dikembalikan = NOW(), "
        "id_status = (SELECT id_status FROM master_status WHERE grup_status = 'pengembalian' AND kode_status = :statusKode LIMIT 1), "
        "denda = :denda, catatan = :catatan",
        {"sewaId": sewaId, "statusKode": statusKembaliKode, "denda": denda, "catatan": catatan},
      );

      final kembaliRes = await conn.execute(
        "SELECT id_pengembalian FROM pengembalian WHERE id_sewa = :sewaId LIMIT 1",
        {"sewaId": sewaId},
      );
      if (kembaliRes.rows.isNotEmpty && sewaItem.barangId > 0) {
        final idPengembalian = int.tryParse(kembaliRes.rows.first.colByName('id_pengembalian') ?? '0') ?? 0;
        if (idPengembalian > 0) {
          await conn.execute(
            "INSERT INTO kondisi_barang_kembali (id_pengembalian, id_barang, jumlah, kondisi, deskripsi, biaya_perbaikan) "
            "VALUES (:idKembali, :idBarang, :jumlah, :kondisi, :desc, :biaya)",
            {
              "idKembali": idPengembalian,
              "idBarang": sewaItem.barangId,
              "jumlah": sewaItem.jumlah,
              "kondisi": kondisiFisik,
              "desc": catatan.isEmpty ? 'Inspeksi pengembalian barang' : catatan,
              "biaya": biayaKerusakan,
            },
          );
        }
      }

      await conn.execute(
        "UPDATE penyewaan SET tanggal_aktual_kembali = NOW(), "
        "id_status = (SELECT id_status FROM master_status WHERE grup_status = 'penyewaan' AND kode_status = 'selesai' LIMIT 1), "
        "updated_at = NOW() WHERE id_sewa = :sewaId",
        {"sewaId": sewaId},
      );

      await conn.execute(
        "INSERT INTO log_aktivitas (aktivitas, modul, deskripsi) "
        "VALUES ('Konfirmasi Kembali', 'Pengembalian', :desc)",
        {"desc": 'Memproses pengembalian ${sewaItem.kodeSewa} (kondisi: $kondisiFisik)'},
      );

      await fetchAllFromDb();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan pengembalian ke MySQL: $e');
    }
  }

  Future<void> _persistKirimBuktiBayarDb({
    required String kodeSewa,
    required double nominal,
    required String metode,
    required String catatan,
    String? bayarId,
  }) async {
    try {
      final conn = await Database.getConnection();
      final numericBayarId = int.tryParse((bayarId ?? '').replaceFirst('pay_', '')) ?? 0;
      final metodeEnum = _mapMetodeEnum(metode);

      if (numericBayarId > 0) {
        await conn.execute(
          "UPDATE pembayaran SET metode_pembayaran = :metode, tanggal_bayar = NOW(), keterangan = :ket, "
          "id_status = (SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = 'menunggu_verifikasi' LIMIT 1) "
          "WHERE id_pembayaran = :id",
          {"metode": metodeEnum, "ket": catatan, "id": numericBayarId},
        );
      } else {
        await conn.execute(
          "INSERT INTO pembayaran (id_sewa, jenis_pembayaran, metode_pembayaran, jumlah_bayar, id_status, keterangan) "
          "SELECT id_sewa, 'pelunasan', :metode, IF(:nominal > 0, :nominal, total_harga), "
          "(SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = 'menunggu_verifikasi' LIMIT 1), :ket "
          "FROM penyewaan WHERE kode_sewa = :kode LIMIT 1",
          {"metode": metodeEnum, "nominal": nominal, "ket": catatan, "kode": kodeSewa},
        );
      }

      await conn.execute(
        "INSERT INTO log_aktivitas (aktivitas, modul, deskripsi) "
        "VALUES ('Kirim Bukti Bayar', 'Pembayaran', :desc)",
        {"desc": 'Mengunggah bukti pembayaran untuk $kodeSewa'},
      );

      await fetchAllFromDb();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan bukti pembayaran ke MySQL: $e');
    }
  }

  Future<void> _persistStatusPembayaranDb({
    required String id,
    String? kodeSewa,
    required String statusKode,
    required String aktivitasLog,
  }) async {
    try {
      final conn = await Database.getConnection();
      final numericId = int.tryParse(id.replaceFirst('pay_', '')) ?? 0;

      if (numericId > 0) {
        await conn.execute(
          "UPDATE pembayaran SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = :statusKode LIMIT 1) "
          "WHERE id_pembayaran = :id",
          {"statusKode": statusKode, "id": numericId},
        );
      } else if (kodeSewa != null && kodeSewa.isNotEmpty) {
        await conn.execute(
          "UPDATE pembayaran pb JOIN penyewaan p ON p.id_sewa = pb.id_sewa "
          "SET pb.id_status = (SELECT id_status FROM master_status WHERE grup_status = 'pembayaran' AND kode_status = :statusKode LIMIT 1) "
          "WHERE p.kode_sewa = :kode",
          {"statusKode": statusKode, "kode": kodeSewa},
        );
      }

      await conn.execute(
        "INSERT INTO log_aktivitas (aktivitas, modul, deskripsi) "
        "VALUES (:akt, 'Pembayaran', :desc)",
        {"akt": aktivitasLog, "desc": 'Status pembayaran $statusKode (${kodeSewa ?? id})'},
      );

      await fetchAllFromDb();
    } catch (e) {
      debugPrint('⚠️ Gagal simpan status pembayaran ke MySQL: $e');
    }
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
        "o.alamat, o.email, o.no_telepon, ms.kode_status AS status, "
        "COUNT(DISTINCT uo.id_user) as jumlah_admin "
        "FROM organisasi o "
        "JOIN master_status ms ON ms.id_status = o.id_status "
        "LEFT JOIN user_organisasi uo ON uo.id_organisasi = o.id_organisasi "
        "GROUP BY o.id_organisasi, o.nama_organisasi, o.singkatan, o.fakultas, o.jurusan, "
        "o.alamat, o.email, o.no_telepon, ms.kode_status "
        "ORDER BY o.id_organisasi ASC",
      );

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
      "email = :email, no_telepon = :telp, alamat = :alamat, "
      "id_status = (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = :status LIMIT 1), "
      "updated_at = NOW() "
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
      "INSERT INTO organisasi (nama_organisasi, singkatan, fakultas, jurusan, email, no_telepon, alamat, id_status) "
      "VALUES (:nama, :singkatan, :fakultas, :jurusan, :email, :telp, :alamat, "
      "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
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
      "UPDATE organisasi SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = :status LIMIT 1), "
      "updated_at = NOW() WHERE id_organisasi = :id",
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
