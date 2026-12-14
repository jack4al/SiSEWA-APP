// ============================================================================
// REPOSITORY MYSQL INVENTARIS BARANG
// CRUD tabel `barang` (termasuk `harga_per_hari`, `id_status`, & `id_status_barang` via `master_status`).
// ============================================================================
import '../../../../core/mysql_database.dart';
import '../../domain/entities/barang_entitas.dart';
import '../../domain/repositories/barang_repo.dart';

class BarangRepositoryImpl implements BarangRepository {
  BarangRepositoryImpl();

  @override
  Future<List<BarangEntity>> getAll({String? search, int? idKategori}) async {
    final conn = await Database.getConnection();

    String query =
        "SELECT b.id_barang, b.id_kategori, b.id_organisasi, b.nama_barang, b.deskripsi, "
        "b.foto_barang, b.stok_total, b.stok_tersedia, b.kondisi, ms.kode_status AS status_record, "
        "k.nama_kategori, o.nama_organisasi, COALESCE(b.harga_per_hari, 50000.0) AS harga_sewa "
        "FROM barang b "
        "LEFT JOIN kategori_barang k ON k.id_kategori = b.id_kategori "
        "LEFT JOIN organisasi o ON o.id_organisasi = b.id_organisasi "
        "JOIN master_status ms ON ms.id_status = b.id_status "
        "WHERE ms.grup_status = 'umum' AND ms.kode_status = 'aktif'";

    final params = <String, dynamic>{};

    if (search != null && search.trim().isNotEmpty) {
      query += " AND b.nama_barang LIKE :search";
      params["search"] = "%${search.trim()}%";
    }

    if (idKategori != null) {
      query += " AND b.id_kategori = :idKategori";
      params["idKategori"] = idKategori;
    }

    query += " ORDER BY b.nama_barang ASC";

    final result = await conn.execute(query, params);

    return result.rows.map((row) {
      return BarangEntity(
        idBarang: int.tryParse(row.colByName('id_barang') ?? '0') ?? 0,
        idKategori: int.tryParse(row.colByName('id_kategori') ?? '0') ?? 0,
        idOrganisasi: int.tryParse(row.colByName('id_organisasi') ?? '0') ?? 0,
        namaBarang: row.colByName('nama_barang') ?? '',
        deskripsi: row.colByName('deskripsi'),
        fotoBarang: row.colByName('foto_barang'),
        stokTotal: int.tryParse(row.colByName('stok_total') ?? '0') ?? 0,
        stokTersedia: int.tryParse(row.colByName('stok_tersedia') ?? '0') ?? 0,
        kondisi: row.colByName('kondisi') ?? 'baik',
        statusRecord: row.colByName('status_record') ?? 'aktif',
        hargaSewa: double.tryParse(row.colByName('harga_sewa') ?? '50000.0') ?? 50000.0,
        namaKategori: row.colByName('nama_kategori'),
        namaOrganisasi: row.colByName('nama_organisasi'),
      );
    }).toList();
  }

  @override
  Future<BarangEntity?> getById(int id) async {
    final conn = await Database.getConnection();

    final query =
        "SELECT b.id_barang, b.id_kategori, b.id_organisasi, b.nama_barang, b.deskripsi, "
        "b.foto_barang, b.stok_total, b.stok_tersedia, b.kondisi, ms.kode_status AS status_record, "
        "k.nama_kategori, o.nama_organisasi, COALESCE(b.harga_per_hari, 50000.0) AS harga_sewa "
        "FROM barang b "
        "LEFT JOIN kategori_barang k ON k.id_kategori = b.id_kategori "
        "LEFT JOIN organisasi o ON o.id_organisasi = b.id_organisasi "
        "JOIN master_status ms ON ms.id_status = b.id_status "
        "WHERE b.id_barang = :id LIMIT 1";

    final result = await conn.execute(query, {"id": id});
    if (result.rows.isEmpty) return null;

    final row = result.rows.first;
    return BarangEntity(
      idBarang: int.tryParse(row.colByName('id_barang') ?? '0') ?? id,
      idKategori: int.tryParse(row.colByName('id_kategori') ?? '0') ?? 0,
      idOrganisasi: int.tryParse(row.colByName('id_organisasi') ?? '0') ?? 0,
      namaBarang: row.colByName('nama_barang') ?? '',
      deskripsi: row.colByName('deskripsi'),
      fotoBarang: row.colByName('foto_barang'),
      stokTotal: int.tryParse(row.colByName('stok_total') ?? '0') ?? 0,
      stokTersedia: int.tryParse(row.colByName('stok_tersedia') ?? '0') ?? 0,
      kondisi: row.colByName('kondisi') ?? 'baik',
      statusRecord: row.colByName('status_record') ?? 'aktif',
      hargaSewa: double.tryParse(row.colByName('harga_sewa') ?? '50000.0') ?? 50000.0,
      namaKategori: row.colByName('nama_kategori'),
      namaOrganisasi: row.colByName('nama_organisasi'),
    );
  }

  String _statusBarangKodeFromKondisi(String kondisi) {
    switch (kondisi) {
      case 'rusak_ringan':
        return 'perbaikan';
      case 'rusak_berat':
        return 'rusak';
      case 'hilang':
        return 'hilang';
      default:
        return 'tersedia';
    }
  }

  @override
  Future<int> create({
    required int idKategori,
    required int idOrganisasi,
    required String namaBarang,
    String? deskripsi,
    String? fotoBarang,
    double hargaPerHari = 50000.0,
    required int stokTotal,
    required int stokTersedia,
    required String kondisi,
  }) async {
    final conn = await Database.getConnection();
    final statusBarangKode = _statusBarangKodeFromKondisi(kondisi);

    final result = await conn.execute(
      "INSERT INTO barang (id_kategori, id_organisasi, nama_barang, deskripsi, foto_barang, "
      "harga_per_hari, stok_total, stok_tersedia, kondisi, id_status_barang, id_status) "
      "VALUES (:kategori, :organisasi, :nama, :deskripsi, :foto, :harga, :total, :tersedia, :kondisi, "
      "(SELECT id_status FROM master_status WHERE grup_status = 'status_barang' AND kode_status = :statusBarangKode LIMIT 1), "
      "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
      {
        "kategori": idKategori,
        "organisasi": idOrganisasi,
        "nama": namaBarang.trim(),
        "deskripsi": deskripsi?.trim(),
        "foto": fotoBarang,
        "harga": hargaPerHari,
        "total": stokTotal,
        "tersedia": stokTersedia,
        "kondisi": kondisi,
        "statusBarangKode": statusBarangKode,
      },
    );

    return result.lastInsertID.toInt();
  }

  @override
  Future<void> update({
    required int idBarang,
    required int idKategori,
    required String namaBarang,
    String? deskripsi,
    String? fotoBarang,
    double hargaPerHari = 50000.0,
    required int stokTotal,
    required int stokTersedia,
    required String kondisi,
  }) async {
    final conn = await Database.getConnection();
    final statusBarangKode = _statusBarangKodeFromKondisi(kondisi);

    await conn.execute(
      "UPDATE barang SET id_kategori = :kategori, nama_barang = :nama, deskripsi = :deskripsi, "
      "foto_barang = :foto, harga_per_hari = :harga, stok_total = :total, stok_tersedia = :tersedia, "
      "kondisi = :kondisi, "
      "id_status_barang = (SELECT id_status FROM master_status WHERE grup_status = 'status_barang' AND kode_status = :statusBarangKode LIMIT 1), "
      "updated_at = NOW() WHERE id_barang = :id",
      {
        "kategori": idKategori,
        "nama": namaBarang.trim(),
        "deskripsi": deskripsi?.trim(),
        "foto": fotoBarang,
        "harga": hargaPerHari,
        "total": stokTotal,
        "tersedia": stokTersedia,
        "kondisi": kondisi,
        "statusBarangKode": statusBarangKode,
        "id": idBarang,
      },
    );
  }

  @override
  Future<void> softDelete(int idBarang) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE barang SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'nonaktif' LIMIT 1), "
      "updated_at = NOW() WHERE id_barang = :id",
      {"id": idBarang},
    );
  }

  @override
  Future<bool> isNamaTaken(String namaBarang, {int? excludeId}) async {
    final conn = await Database.getConnection();

    String query =
        "SELECT b.id_barang FROM barang b "
        "JOIN master_status ms ON ms.id_status = b.id_status "
        "WHERE b.nama_barang = :nama AND ms.grup_status = 'umum' AND ms.kode_status = 'aktif'";
    final params = <String, dynamic>{"nama": namaBarang.trim()};

    if (excludeId != null) {
      query += " AND b.id_barang != :excludeId";
      params["excludeId"] = excludeId;
    }
    query += " LIMIT 1";

    final result = await conn.execute(query, params);
    return result.rows.isNotEmpty;
  }

  @override
  Future<int> getTotalStok() async {
    final conn = await Database.getConnection();
    final result = await conn.execute(
      "SELECT COALESCE(SUM(b.stok_total), 0) AS total FROM barang b "
      "JOIN master_status ms ON ms.id_status = b.id_status "
      "WHERE ms.grup_status = 'umum' AND ms.kode_status = 'aktif'",
    );

    if (result.rows.isEmpty) return 0;
    return int.tryParse(result.rows.first.colByName('total') ?? '0') ?? 0;
  }
}
