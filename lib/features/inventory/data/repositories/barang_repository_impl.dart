import '../../../../core/database/app_database.dart';
import '../../../../database.dart';
import '../../domain/entities/barang_entity.dart';
import '../../domain/repositories/barang_repository.dart';

class BarangRepositoryImpl implements BarangRepository {
  // ignore: unused_field
  final AppDatabase? _db;

  BarangRepositoryImpl([this._db]);

  @override
  Future<List<BarangEntity>> getAll({String? search, int? idKategori}) async {
    final conn = await Database.getConnection();

    String query =
        "SELECT b.id_barang, b.id_kategori, b.id_organisasi, b.nama_barang, b.deskripsi, "
        "b.foto_barang, b.stok_total, b.stok_tersedia, b.kondisi, b.status_record, "
        "k.nama_kategori, o.nama_organisasi, COALESCE(h.harga_per_hari, 50000.0) AS harga_sewa "
        "FROM barang b "
        "LEFT JOIN kategori_barang k ON k.id_kategori = b.id_kategori "
        "LEFT JOIN organisasi o ON o.id_organisasi = b.id_organisasi "
        "LEFT JOIN harga_sewa h ON h.id_barang = b.id_barang AND h.status_record = 'aktif' "
        "WHERE b.status_record = 'aktif'";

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
        "b.foto_barang, b.stok_total, b.stok_tersedia, b.kondisi, b.status_record, "
        "k.nama_kategori, o.nama_organisasi, COALESCE(h.harga_per_hari, 50000.0) AS harga_sewa "
        "FROM barang b "
        "LEFT JOIN kategori_barang k ON k.id_kategori = b.id_kategori "
        "LEFT JOIN organisasi o ON o.id_organisasi = b.id_organisasi "
        "LEFT JOIN harga_sewa h ON h.id_barang = b.id_barang AND h.status_record = 'aktif' "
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

  @override
  Future<int> create({
    required int idKategori,
    required int idOrganisasi,
    required String namaBarang,
    String? deskripsi,
    String? fotoBarang,
    required int stokTotal,
    required int stokTersedia,
    required String kondisi,
  }) async {
    final conn = await Database.getConnection();

    final result = await conn.execute(
      "INSERT INTO barang (id_kategori, id_organisasi, nama_barang, deskripsi, foto_barang, "
      "stok_total, stok_tersedia, kondisi, status_record) "
      "VALUES (:kategori, :organisasi, :nama, :deskripsi, :foto, :total, :tersedia, :kondisi, 'aktif')",
      {
        "kategori": idKategori,
        "organisasi": idOrganisasi,
        "nama": namaBarang.trim(),
        "deskripsi": deskripsi?.trim(),
        "foto": fotoBarang,
        "total": stokTotal,
        "tersedia": stokTersedia,
        "kondisi": kondisi,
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
    required int stokTotal,
    required int stokTersedia,
    required String kondisi,
  }) async {
    final conn = await Database.getConnection();

    await conn.execute(
      "UPDATE barang SET id_kategori = :kategori, nama_barang = :nama, deskripsi = :deskripsi, "
      "foto_barang = :foto, stok_total = :total, stok_tersedia = :tersedia, kondisi = :kondisi, "
      "updated_at = NOW() WHERE id_barang = :id",
      {
        "kategori": idKategori,
        "nama": namaBarang.trim(),
        "deskripsi": deskripsi?.trim(),
        "foto": fotoBarang,
        "total": stokTotal,
        "tersedia": stokTersedia,
        "kondisi": kondisi,
        "id": idBarang,
      },
    );
  }

  @override
  Future<void> softDelete(int idBarang) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE barang SET status_record = 'nonaktif', updated_at = NOW() WHERE id_barang = :id",
      {"id": idBarang},
    );
  }

  @override
  Future<bool> isNamaTaken(String namaBarang, {int? excludeId}) async {
    final conn = await Database.getConnection();

    String query =
        "SELECT id_barang FROM barang WHERE nama_barang = :nama AND status_record = 'aktif'";
    final params = <String, dynamic>{"nama": namaBarang.trim()};

    if (excludeId != null) {
      query += " AND id_barang != :excludeId";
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
      "SELECT COALESCE(SUM(stok_total), 0) AS total FROM barang WHERE status_record = 'aktif'",
    );

    if (result.rows.isEmpty) return 0;
    return int.tryParse(result.rows.first.colByName('total') ?? '0') ?? 0;
  }
}
