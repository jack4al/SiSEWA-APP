// ============================================================================
// KONEKSI DATABASE MYSQL (phpMyAdmin / XAMPP)
// Mengelola singleton koneksi ke database `sisewa_fix_db` pada port 3306.
// ============================================================================
import 'package:flutter/foundation.dart';
import 'package:mysql_client_plus/mysql_client_plus.dart';

class Database {
  static MySQLConnection? _connection;

  /// Mengambil koneksi aktif atau membuat koneksi baru (Singleton)
  static Future<MySQLConnection> getConnection() async {
    if (_connection != null && _connection!.connected) {
      try {
        // Ping ringan untuk memastikan soket benar-benar masih aktif
        await _connection!.execute("SELECT 1");
        return _connection!;
      } catch (e) {
        debugPrint('⚠️ Koneksi MySQL terputus/stale, mencoba menyambung ulang... ($e)');
        try {
          await _connection!.close();
        } catch (_) {}
        _connection = null;
      }
    }

    try {
      _connection = await MySQLConnection.createConnection(
        host: '127.0.0.1',
        port: 3306,
        userName: 'sisewa_user',
        password: '123456',
        databaseName: 'sisewa_fix_db',
        secure: false, // WAJIB false untuk MySQL XAMPP lokal
      );

      await _connection!.connect();
      debugPrint('🔌 Berhasil terhubung ke MySQL (sisewa_db) phpMyAdmin!');
      return _connection!;
    } catch (e) {
      _connection = null;
      debugPrint('❌ Gagal konek ke MySQL: $e');
      rethrow;
    }
  }

  /// Menutup koneksi saat aplikasi ditutup
  static Future<void> close() async {
    if (_connection != null && _connection!.connected) {
      await _connection!.close();
      _connection = null;
    }
  }
}
