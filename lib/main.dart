import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/dashboard/presentation/screens/main_shell.dart';

import 'package:intl/date_symbol_data_local.dart';

// 1. Tambahkan import database MySQL
import 'database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  // ============================================================
  // TES KONEKSI KE PHPMYADMIN (MySQL)
  // ============================================================
  try {
    final conn = await Database.getConnection();
    final result = await conn.execute(
      "SELECT nama_barang, stok_tersedia FROM barang LIMIT 2",
    );
    debugPrint('----------------------------------------------------');
    debugPrint('🔌 STATUS: BERHASIL TERHUBUNG KE PHPMYADMIN!');
    for (final row in result.rows) {
      debugPrint(
        '📦 Barang: ${row.colByName("nama_barang")} | Stok: ${row.colByName("stok_tersedia")}',
      );
    }
    debugPrint('----------------------------------------------------');
  } catch (e) {
    debugPrint('❌ GAGAL TERHUBUNG KE PHPMYADMIN: $e');
  }
  // ============================================================

  // Inisialisasi database lokal (sementara masih dipertahankan agar tidak error)
  final db = AppDatabase();
  await db.seedDefaultData();
  debugPrint('✅ Database SISEWA siap digunakan!');

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const SisewaApp(),
    ),
  );
}

// ============================================================
// KODE DI BAWAH INI TETAP DIPERTAHANKAN (JANGAN DIHAPUS)
// ============================================================

class SisewaApp extends ConsumerStatefulWidget {
  const SisewaApp({super.key});

  @override
  ConsumerState<SisewaApp> createState() => _SisewaAppState();
}

class _SisewaAppState extends ConsumerState<SisewaApp> {
  @override
  void initState() {
    super.initState();
    // Cek session login yang tersimpan
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).checkSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'SISEWA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _buildHome(authState),
    );
  }

  Widget _buildHome(AuthState state) {
    return switch (state) {
      AuthInitial() => const _SplashScreen(),
      AuthLoading() => const _SplashScreen(),
      AuthAuthenticated() => const MainShell(),
      AuthUnauthenticated() => const LoginScreen(),
      AuthError() => const LoginScreen(),
    };
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_rounded, size: 64, color: AppColors.primary),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
