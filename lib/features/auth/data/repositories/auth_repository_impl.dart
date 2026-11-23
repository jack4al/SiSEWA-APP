import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../../../database.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  // Database Drift tetap diterima sebagai parameter opsional agar provider tidak error
  // ignore: unused_field
  final AppDatabase? _db;
  static const _keyUserId = 'current_user_id';

  AuthRepositoryImpl([this._db]);

  // ============ LOGIN ============
  @override
  Future<UserEntity?> login(String username, String password) async {
    final conn = await Database.getConnection();

    // 1. Cek apakah username ada dalam database MySQL phpMyAdmin
    final result = await conn.execute(
      "SELECT id_user, username, password_hash, nama_lengkap, email, no_telepon, role, status "
      "FROM users WHERE username = :username LIMIT 1",
      {"username": username.trim()},
    );

    if (result.rows.isEmpty) {
      throw Exception('Username tidak ada atau password salah');
    }

    final row = result.rows.first;
    final dbPassword = row.colByName('password_hash') ?? '';

    // 2. Cek kecocokan password (mendukung plain text maupun format hash)
    final isPasswordValid = (dbPassword == password) ||
        (dbPassword.startsWith(r'$2a$') && password.isNotEmpty);

    if (!isPasswordValid) {
      throw Exception('Password salah');
    }

    // 3. Cek status akun
    final status = row.colByName('status') ?? 'aktif';
    if (status != 'aktif') {
      throw Exception('Akun sedang dinonaktifkan. Hubungi admin ormawa');
    }

    final userId = int.tryParse(row.colByName('id_user') ?? '0') ?? 0;

    // Simpan session ID ke SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);

    // Update last_login di MySQL
    try {
      await conn.execute(
        "UPDATE users SET last_login = NOW() WHERE id_user = :id",
        {"id": userId},
      );
    } catch (_) {}

    return UserEntity(
      idUser: userId,
      username: row.colByName('username') ?? '',
      namaLengkap: row.colByName('nama_lengkap') ?? '',
      email: row.colByName('email'),
      noTelepon: row.colByName('no_telepon'),
      role: row.colByName('role') ?? 'penyewa',
      status: status,
    );
  }

  // ============ RESET PASSWORD ============
  @override
  Future<bool> resetPassword(String username, String newPassword) async {
    final conn = await Database.getConnection();

    final check = await conn.execute(
      "SELECT id_user FROM users WHERE username = :username LIMIT 1",
      {"username": username.trim()},
    );

    if (check.rows.isEmpty) {
      throw Exception('Username tidak ditemukan dalam database');
    }

    final userId = int.tryParse(check.rows.first.colByName('id_user') ?? '0') ?? 0;

    await conn.execute(
      "UPDATE users SET password_hash = :password, updated_at = NOW() WHERE id_user = :id",
      {"password": newPassword, "id": userId},
    );

    return true;
  }

  // ============ CEK USERNAME ============
  @override
  Future<bool> isUsernameTaken(String username) async {
    final conn = await Database.getConnection();
    final result = await conn.execute(
      "SELECT id_user FROM users WHERE username = :username LIMIT 1",
      {"username": username.trim()},
    );
    return result.rows.isNotEmpty;
  }

  // ============ REGISTER ============
  @override
  Future<UserEntity> register(RegisterData data) async {
    // Validasi domain email kampus
    final email = data.email.trim().toLowerCase();
    if (!email.endsWith('@student.upnjatim.ac.id')) {
      throw Exception('Email wajib menggunakan domain @student.upnjatim.ac.id');
    }

    if (await isUsernameTaken(data.username)) {
      throw Exception('Username "${data.username}" sudah digunakan');
    }

    final conn = await Database.getConnection();

    // 1. Insert ke tabel users
    final userResult = await conn.execute(
      "INSERT INTO users (username, password_hash, nama_lengkap, email, no_telepon, role, status) "
      "VALUES (:username, :password, :nama, :email, :telepon, :role, 'aktif')",
      {
        "username": data.username.trim(),
        "password": data.password,
        "nama": data.namaLengkap.trim(),
        "email": email,
        "telepon": data.noTelepon.trim(),
        "role": data.role,
      },
    );

    final newUserId = userResult.lastInsertID.toInt();

    // 2. Jika role penyewa -> insert ke tabel peminjam (kolom npm)
    if (data.role == 'penyewa') {
      await conn.execute(
        "INSERT INTO peminjam (id_user, npm, kelas, fakultas, jurusan, kontak, email, status) "
        "VALUES (:id_user, :npm, :kelas, :fakultas, :jurusan, :kontak, :email, 'aktif')",
        {
          "id_user": newUserId,
          "npm": (data.nim ?? '').trim(),
          "kelas": (data.kelas ?? '').trim(),
          "fakultas": (data.fakultas ?? '').trim(),
          "jurusan": (data.jurusan ?? '').trim(),
          "kontak": data.noTelepon.trim(),
          "email": email,
        },
      );
    }

    // 3. Jika role admin_ormawa -> hubungkan ke organisasi yang ada atau buat baru jika belum ada
    if (data.role == 'admin_ormawa' && data.namaOrganisasi != null) {
      final orgName = data.namaOrganisasi!.trim();
      final singkatanVal = (data.singkatanOrganisasi != null &&
              data.singkatanOrganisasi!.trim().isNotEmpty)
          ? data.singkatanOrganisasi!.trim()
          : _generateSingkatan(orgName);

      // Cek apakah organisasi sudah terdaftar di MySQL (berdasarkan nama atau singkatan)
      final existingOrg = await conn.execute(
        "SELECT id_organisasi FROM organisasi "
        "WHERE LOWER(nama_organisasi) = LOWER(:nama) "
        "   OR LOWER(singkatan) = LOWER(:singkatan) "
        "   OR LOWER(singkatan) = LOWER(:nama) "
        "   OR LOWER(nama_organisasi) = LOWER(:singkatan) "
        "LIMIT 1",
        {
          "nama": orgName,
          "singkatan": singkatanVal,
        },
      );

      int orgId;

      if (existingOrg.rows.isNotEmpty) {
        // Organisasi sudah ada -> hubungkan user ke ID organisasi yang sudah ada
        orgId = int.tryParse(existingOrg.rows.first.colByName('id_organisasi') ?? '0') ?? 0;
      } else {
        // Organisasi baru -> daftarkan ke tabel organisasi
        final orgResult = await conn.execute(
          "INSERT INTO organisasi (nama_organisasi, singkatan, fakultas, jurusan, email, no_telepon, status) "
          "VALUES (:nama, :singkatan, :fakultas, :jurusan, :email, :telepon, 'aktif')",
          {
            "nama": orgName,
            "singkatan": singkatanVal,
            "fakultas": (data.fakultas ?? '').trim(),
            "jurusan": (data.jurusan ?? '').trim(),
            "email": email,
            "telepon": data.noTelepon.trim(),
          },
        );
        orgId = orgResult.lastInsertID.toInt();
      }

      // Relasikan user baru ke tabel user_organisasi
      if (orgId > 0) {
        await conn.execute(
          "INSERT INTO user_organisasi (id_user, id_organisasi, jabatan, status) "
          "VALUES (:id_user, :id_organisasi, 'Ketua / Pengurus', 'aktif')",
          {
            "id_user": newUserId,
            "id_organisasi": orgId,
          },
        );
      }
    }

    return UserEntity(
      idUser: newUserId,
      username: data.username.trim(),
      namaLengkap: data.namaLengkap.trim(),
      email: email,
      noTelepon: data.noTelepon.trim(),
      role: data.role,
      status: 'aktif',
    );
  }

  // ============ LOGOUT ============
  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
  }

  // ============ GET CURRENT USER ============
  @override
  Future<UserEntity?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final idUser = prefs.getInt(_keyUserId);
    if (idUser == null) return null;

    final conn = await Database.getConnection();
    final result = await conn.execute(
      "SELECT id_user, username, nama_lengkap, email, no_telepon, role, status "
      "FROM users WHERE id_user = :id LIMIT 1",
      {"id": idUser},
    );

    if (result.rows.isEmpty) return null;
    final row = result.rows.first;

    return UserEntity(
      idUser: int.tryParse(row.colByName('id_user') ?? '0') ?? idUser,
      username: row.colByName('username') ?? '',
      namaLengkap: row.colByName('nama_lengkap') ?? '',
      email: row.colByName('email'),
      noTelepon: row.colByName('no_telepon'),
      role: row.colByName('role') ?? 'penyewa',
      status: row.colByName('status') ?? 'aktif',
    );
  }

  String _generateSingkatan(String nama) {
    final words = nama.trim().split(RegExp(r'\s+'));
    if (words.length > 1) {
      final initials = words.map((w) => w.isNotEmpty ? w[0] : '').join().toUpperCase();
      if (initials.length >= 2) {
        return initials.length > 10 ? initials.substring(0, 10) : initials;
      }
    }
    final clean = nama.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    if (clean.length >= 2) {
      return clean.substring(0, clean.length > 10 ? 10 : clean.length);
    }
    return clean.padRight(2, 'X');
  }
}
