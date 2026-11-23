import '../../../../core/database/app_database.dart';
import '../../../../database.dart';
import '../../domain/entities/kategori_entity.dart';
import '../../domain/repositories/kategori_repository.dart';

class KategoriRepositoryImpl implements KategoriRepository {
  // ignore: unused_field
  final AppDatabase? _db;

  KategoriRepositoryImpl([this._db]);

  @override
  Future<List<KategoriEntity>> getAll({String? search}) async {
    final conn = await Database.getConnection();

    String query =
        "SELECT id_kategori, nama_kategori, deskripsi, status_record "
        "FROM kategori_barang WHERE status_record = 'aktif'";
    final params = <String, dynamic>{};

    if (search != null && search.trim().isNotEmpty) {
      query += " AND nama_kategori LIKE :search";
      params["search"] = "%${search.trim()}%";
    }

    query += " ORDER BY nama_kategori ASC";

    final result = await conn.execute(query, params);

    return result.rows.map((row) {
      return KategoriEntity(
        idKategori: int.tryParse(row.colByName('id_kategori') ?? '0') ?? 0,
        namaKategori: row.colByName('nama_kategori') ?? '',
        deskripsi: row.colByName('deskripsi'),
        statusRecord: row.colByName('status_record') ?? 'aktif',
      );
    }).toList();
  }

  @override
  Future<KategoriEntity?> getById(int id) async {
    final conn = await Database.getConnection();
    final result = await conn.execute(
      "SELECT id_kategori, nama_kategori, deskripsi, status_record "
      "FROM kategori_barang WHERE id_kategori = :id LIMIT 1",
      {"id": id},
    );

    if (result.rows.isEmpty) return null;
    final row = result.rows.first;

    return KategoriEntity(
      idKategori: int.tryParse(row.colByName('id_kategori') ?? '0') ?? id,
      namaKategori: row.colByName('nama_kategori') ?? '',
      deskripsi: row.colByName('deskripsi'),
      statusRecord: row.colByName('status_record') ?? 'aktif',
    );
  }

  @override
  Future<int> create({required String namaKategori, String? deskripsi}) async {
    final conn = await Database.getConnection();
    final result = await conn.execute(
      "INSERT INTO kategori_barang (nama_kategori, deskripsi, status_record) "
      "VALUES (:nama, :deskripsi, 'aktif')",
      {
        "nama": namaKategori.trim(),
        "deskripsi": deskripsi?.trim(),
      },
    );

    return result.lastInsertID.toInt();
  }

  @override
  Future<void> update({
    required int idKategori,
    required String namaKategori,
    String? deskripsi,
  }) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE kategori_barang SET nama_kategori = :nama, deskripsi = :deskripsi "
      "WHERE id_kategori = :id",
      {
        "nama": namaKategori.trim(),
        "deskripsi": deskripsi?.trim(),
        "id": idKategori,
      },
    );
  }

  @override
  Future<void> softDelete(int idKategori) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE kategori_barang SET status_record = 'nonaktif' WHERE id_kategori = :id",
      {"id": idKategori},
    );
  }

  @override
  Future<bool> isNamaTaken(String namaKategori, {int? excludeId}) async {
    final conn = await Database.getConnection();
    String query =
        "SELECT id_kategori FROM kategori_barang WHERE nama_kategori = :nama AND status_record = 'aktif'";
    final params = <String, dynamic>{"nama": namaKategori.trim()};

    if (excludeId != null) {
      query += " AND id_kategori != :excludeId";
      params["excludeId"] = excludeId;
    }
    query += " LIMIT 1";

    final result = await conn.execute(query, params);
    return result.rows.isNotEmpty;
  }
}
