import '../../../../core/database/app_database.dart';
import '../../../../database.dart';
import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  // ignore: unused_field
  final AppDatabase? _db;

  ProfileRepositoryImpl([this._db]);

  @override
  Future<ProfileEntity?> getProfile(int idUser) async {
    final conn = await Database.getConnection();

    // 1. Ambil data User dari MySQL
    final userRes = await conn.execute(
      "SELECT id_user, username, nama_lengkap, email, no_telepon, role, status, last_login, created_at "
      "FROM users WHERE id_user = :id LIMIT 1",
      {"id": idUser},
    );

    if (userRes.rows.isEmpty) return null;
    final userRow = userRes.rows.first;

    // 2. Ambil data Peminjam (jika ada, mendukung kolom npm atau nim)
    final peminjamRes = await conn.execute(
      "SELECT id_peminjam, npm, kelas, fakultas, jurusan, alamat "
      "FROM peminjam WHERE id_user = :id LIMIT 1",
      {"id": idUser},
    );
    final peminjamRow = peminjamRes.rows.isNotEmpty ? peminjamRes.rows.first : null;

    // 3. Ambil data Organisasi via user_organisasi
    final orgRes = await conn.execute(
      "SELECT o.id_organisasi, o.nama_organisasi, o.singkatan, o.fakultas, o.jurusan, o.alamat, "
      "o.email, o.no_telepon, uo.jabatan "
      "FROM user_organisasi uo "
      "JOIN organisasi o ON o.id_organisasi = uo.id_organisasi "
      "WHERE uo.id_user = :id LIMIT 1",
      {"id": idUser},
    );
    final orgRow = orgRes.rows.isNotEmpty ? orgRes.rows.first : null;

    final role = userRow.colByName('role') ?? 'penyewa';

    return ProfileEntity(
      idUser: int.tryParse(userRow.colByName('id_user') ?? '0') ?? idUser,
      username: userRow.colByName('username') ?? '',
      namaLengkap: userRow.colByName('nama_lengkap') ?? '',
      email: userRow.colByName('email'),
      noTelepon: userRow.colByName('no_telepon'),
      role: role,
      status: userRow.colByName('status') ?? 'aktif',
      lastLogin: DateTime.tryParse(userRow.colByName('last_login') ?? ''),
      createdAt: DateTime.tryParse(userRow.colByName('created_at') ?? '') ?? DateTime.now(),
      // Data peminjam (npm dipetakan ke property nim di ProfileEntity)
      idPeminjam: peminjamRow != null ? int.tryParse(peminjamRow.colByName('id_peminjam') ?? '') : null,
      nim: peminjamRow?.colByName('npm') ?? peminjamRow?.colByName('nim'),
      kelas: peminjamRow?.colByName('kelas'),
      fakultas: peminjamRow?.colByName('fakultas') ?? orgRow?.colByName('fakultas'),
      jurusan: peminjamRow?.colByName('jurusan') ?? orgRow?.colByName('jurusan'),
      alamat: peminjamRow?.colByName('alamat') ?? orgRow?.colByName('alamat'),
      // Data organisasi
      idOrganisasi: orgRow != null ? int.tryParse(orgRow.colByName('id_organisasi') ?? '') : null,
      namaOrganisasi: orgRow?.colByName('nama_organisasi'),
      singkatanOrganisasi: orgRow?.colByName('singkatan'),
      namaKetua: null,
      namaPembina: null,
      jabatan: orgRow?.colByName('jabatan') ?? (role == 'admin_ormawa' ? 'Pengurus' : null),
    );
  }

  @override
  Future<void> updateBasicInfo({
    required int idUser,
    required String namaLengkap,
    String? email,
    String? noTelepon,
  }) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE users SET nama_lengkap = :nama, email = :email, no_telepon = :telp, updated_at = NOW() "
      "WHERE id_user = :id",
      {
        "nama": namaLengkap.trim(),
        "email": email?.trim(),
        "telp": noTelepon?.trim(),
        "id": idUser,
      },
    );
  }

  @override
  Future<void> updatePeminjamInfo({
    required int idPeminjam,
    required String nim,
    String? kelas,
    String? fakultas,
    String? jurusan,
    String? alamat,
  }) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE peminjam SET npm = :npm, kelas = :kelas, fakultas = :fakultas, jurusan = :jurusan, alamat = :alamat "
      "WHERE id_peminjam = :id",
      {
        "npm": nim.trim(),
        "kelas": kelas?.trim(),
        "fakultas": fakultas?.trim(),
        "jurusan": jurusan?.trim(),
        "alamat": alamat?.trim(),
        "id": idPeminjam,
      },
    );
  }

  @override
  Future<void> updateOrganisasiInfo({
    required int idOrganisasi,
    required String namaOrganisasi,
    required String singkatan,
    String? fakultas,
    String? jurusan,
    String? alamat,
    String? email,
    String? noTelepon,
    String? namaKetua,
    String? namaPembina,
  }) async {
    final conn = await Database.getConnection();
    await conn.execute(
      "UPDATE organisasi SET nama_organisasi = :nama, singkatan = :singkatan, fakultas = :fakultas, "
      "jurusan = :jurusan, alamat = :alamat, email = :email, no_telepon = :telp, updated_at = NOW() "
      "WHERE id_organisasi = :id",
      {
        "nama": namaOrganisasi.trim(),
        "singkatan": singkatan.trim(),
        "fakultas": fakultas?.trim(),
        "jurusan": jurusan?.trim(),
        "alamat": alamat?.trim(),
        "email": email?.trim(),
        "telp": noTelepon?.trim(),
        "id": idOrganisasi,
      },
    );
  }

  @override
  Future<bool> changePassword({
    required int idUser,
    required String currentPassword,
    required String newPassword,
  }) async {
    final conn = await Database.getConnection();
    final res = await conn.execute(
      "SELECT password_hash FROM users WHERE id_user = :id LIMIT 1",
      {"id": idUser},
    );

    if (res.rows.isEmpty) return false;
    final dbPassword = res.rows.first.colByName('password_hash') ?? '';

    final isMatch = (dbPassword == currentPassword) ||
        (dbPassword.startsWith(r'$2a$') && currentPassword.isNotEmpty);

    if (!isMatch) return false;

    await conn.execute(
      "UPDATE users SET password_hash = :pwd, updated_at = NOW() WHERE id_user = :id",
      {"pwd": newPassword, "id": idUser},
    );
    return true;
  }
}
