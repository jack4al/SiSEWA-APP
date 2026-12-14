// ============================================================================
// REPOSITORY MYSQL AUTENTIKASI (Login, Register, Reset Password, Session)
// Terhubung ke tabel `users`, `peminjam`, `organisasi`, `user_organisasi`, `master_status`, & `log_aktivitas`.
// ============================================================================
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/mysql_database.dart';
import '../../domain/entities/user_entitas.dart';
import '../../domain/repositories/autentikasi_repo.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const _keyUserId = 'current_user_id';

  AuthRepositoryImpl();

  // ============ LOGIN ============
  @override
  Future<UserEntity?> login(String username, String password) async {
    final conn = await Database.getConnection();

    // 1. Cek apakah username ada dan verifikasi salted SHA-256 password hash di MySQL
    final result = await conn.execute(
      "SELECT u.id_user, u.username, u.nama_lengkap, u.email, u.no_telepon, u.role, "
      "ms.kode_status AS status, "
      "(u.password_hash = SHA2(CONCAT('sisewa_salt_2026:', :password), 256)) AS is_password_valid "
      "FROM users u "
      "JOIN master_status ms ON ms.id_status = u.id_status "
      "WHERE u.username = :username LIMIT 1",
      {
        "username": username.trim(),
        "password": password,
      },
    );

    if (result.rows.isEmpty) {
      throw Exception('Username tidak ada atau password salah');
    }

    final row = result.rows.first;
    final isPasswordValid = (row.colByName('is_password_valid') ?? '0') == '1';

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

    // Update last_login dan catat ke log_aktivitas di MySQL
    try {
      await conn.execute(
        "UPDATE users SET last_login = NOW() WHERE id_user = :id",
        {"id": userId},
      );
      await conn.execute(
        "INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) "
        "VALUES (:id, 'Login', 'Autentikasi', :desc)",
        {"id": userId, "desc": '${row.colByName('username') ?? ''} login ke aplikasi SISEWA'},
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
      "UPDATE users SET password_hash = SHA2(CONCAT('sisewa_salt_2026:', :password), 256), "
      "updated_at = NOW() WHERE id_user = :id",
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

    // Validasi keunikan email & NPM sebelum insert (sesuai UNIQUE KEY di database)
    final emailCheck = await conn.execute(
      "SELECT id_user FROM users WHERE email = :email LIMIT 1",
      {"email": email},
    );
    if (emailCheck.rows.isNotEmpty) {
      throw Exception('Email "$email" sudah terdaftar pada akun lain');
    }

    final npmTrimmed = (data.nim ?? '').trim();
    if (data.role == 'penyewa' && npmTrimmed.isNotEmpty) {
      final npmCheck = await conn.execute(
        "SELECT id_peminjam FROM peminjam WHERE npm = :npm LIMIT 1",
        {"npm": npmTrimmed},
      );
      if (npmCheck.rows.isNotEmpty) {
        throw Exception('NPM "$npmTrimmed" sudah terdaftar pada akun lain');
      }
    }

    // 1. Insert ke tabel users (salted SHA-256 + id_status aktif dari master_status)
    final userResult = await conn.execute(
      "INSERT INTO users (username, password_hash, nama_lengkap, email, no_telepon, role, id_status) "
      "VALUES (:username, SHA2(CONCAT('sisewa_salt_2026:', :password), 256), :nama, :email, :telepon, :role, "
      "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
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

    // 2. Jika role penyewa -> insert ke tabel peminjam (tanpa kolom status karena mengikuti users)
    if (data.role == 'penyewa') {
      await conn.execute(
        "INSERT INTO peminjam (id_user, npm, kelas, fakultas, jurusan, kontak, email) "
        "VALUES (:id_user, :npm, :kelas, :fakultas, :jurusan, :kontak, :email)",
        {
          "id_user": newUserId,
          "npm": npmTrimmed.isEmpty ? null : npmTrimmed,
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
          "INSERT INTO organisasi (nama_organisasi, singkatan, fakultas, jurusan, email, no_telepon, id_status) "
          "VALUES (:nama, :singkatan, :fakultas, :jurusan, :email, :telepon, "
          "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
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
          "INSERT INTO user_organisasi (id_user, id_organisasi, jabatan, id_status) "
          "VALUES (:id_user, :id_organisasi, 'Ketua / Pengurus', "
          "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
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
      "SELECT u.id_user, u.username, u.nama_lengkap, u.email, u.no_telepon, u.role, ms.kode_status AS status "
      "FROM users u "
      "JOIN master_status ms ON ms.id_status = u.id_status "
      "WHERE u.id_user = :id LIMIT 1",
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
