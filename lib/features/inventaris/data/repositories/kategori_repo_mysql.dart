// ============================================================================
// REPOSITORY MYSQL KATEGORI BARANG
// CRUD tabel `kategori_barang` dengan status aktif/nonaktif terpusat dari `master_status`.
// ============================================================================
import '../../../../core/mysql_database.dart';
import '../../domain/entities/kategori_entitas.dart';
import '../../domain/repositories/kategori_repo.dart';

class KategoriRepositoryImpl implements KategoriRepository {
  KategoriRepositoryImpl();

  @override
  Future<List<KategoriEntity>> getAll({String? search}) async {
    final conn = await Database.getConnection();

    String query =
        "SELECT k.id_kategori, k.nama_kategori, k.deskripsi, ms.kode_status AS status_record "
        "FROM kategori_barang k "
        "JOIN master_status ms ON ms.id_status = k.id_status "
        "WHERE ms.grup_status = 'umum' AND ms.kode_status = 'aktif'";
    final params = <String, dynamic>{};

    if (search != null && search.trim().isNotEmpty) {
      query += " AND k.nama_kategori LIKE :search";
      params["search"] = "%${search.trim()}%";
    }

    query += " ORDER BY k.nama_kategori ASC";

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
      "SELECT k.id_kategori, k.nama_kategori, k.deskripsi, ms.kode_status AS status_record "
      "FROM kategori_barang k "
      "JOIN master_status ms ON ms.id_status = k.id_status "
      "WHERE k.id_kategori = :id LIMIT 1",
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
      "INSERT INTO kategori_barang (nama_kategori, deskripsi, id_status) "
      "VALUES (:nama, :deskripsi, (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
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
      "UPDATE kategori_barang SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'nonaktif' LIMIT 1) "
      "WHERE id_kategori = :id",
      {"id": idKategori},
    );
  }

  @override
  Future<bool> isNamaTaken(String namaKategori, {int? excludeId}) async {
    final conn = await Database.getConnection();
    String query =
        "SELECT k.id_kategori FROM kategori_barang k "
        "JOIN master_status ms ON ms.id_status = k.id_status "
        "WHERE k.nama_kategori = :nama AND ms.grup_status = 'umum' AND ms.kode_status = 'aktif'";
    final params = <String, dynamic>{"nama": namaKategori.trim()};

    if (excludeId != null) {
      query += " AND k.id_kategori != :excludeId";
      params["excludeId"] = excludeId;
    }
    query += " LIMIT 1";

    final result = await conn.execute(query, params);
    return result.rows.isNotEmpty;
  }
}
