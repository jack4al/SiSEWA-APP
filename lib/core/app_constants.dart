import 'package:flutter/material.dart';

// ============================================================
// 1. KONSTANTA GLOBAL APLIKASI (ROLES, STATUS, INFO)
// ============================================================
class AppConstants {
  AppConstants._();

  // ===== APP INFO =====
  static const String appName = 'SISEWA';
  static const String appFullName = 'Sistem Informasi Penyewaan Barang Ormawa';
  static const String appVersion = '1.0.0';
  static const String appTagline =
      'Kelola penyewaan barang ormawa dengan mudah';

  // ===== USER ROLES =====
  static const String roleSuperAdmin = 'admin';
  static const String roleAdminOrmawa = 'admin_ormawa';
  static const String rolePenyewa = 'penyewa';

  // ===== STATUS UMUM =====
  static const String statusAktif = 'aktif';
  static const String statusNonaktif = 'nonaktif';

  // ===== STATUS PENYEWAAN =====
  static const String statusMenunggu = 'menunggu';
  static const String statusDisetujui = 'disetujui';
  static const String statusDitolak = 'ditolak';
  static const String statusDipinjam = 'dipinjam';
  static const String statusDikembalikan = 'dikembalikan';
  static const String statusTerlambat = 'terlambat';
  static const String statusSelesai = 'selesai';
  static const String statusDibatalkan = 'dibatalkan';

  // ===== STATUS PENGEMBALIAN =====
  static const String statusMenungguKembali = 'menunggu_kembali';
  static const String statusDiterima = 'diterima';
  static const String statusPerluGantiRugi = 'perlu_ganti_rugi';

  // ===== STATUS PEMBAYARAN =====
  static const String statusMenungguPembayaran = 'menunggu_pembayaran';
  static const String statusMenungguVerifikasi = 'menunggu_verifikasi';
  static const String statusLunas = 'lunas';
  static const String statusPembayaranDitolak = 'ditolak';
  static const String statusGagal = 'gagal';

  // ===== STATUS BARANG (OPERASIONAL) =====
  static const String statusBarangTersedia = 'tersedia';
  static const String statusBarangDipinjam = 'dipinjam';
  static const String statusBarangPerbaikan = 'perbaikan';
  static const String statusBarangRusak = 'rusak';
  static const String statusBarangHilang = 'hilang';

  // ===== KONDISI BARANG =====
  static const String kondisiSangatBaik = 'sangat_baik';
  static const String kondisiBaik = 'baik';
  static const String kondisiSedikitLecet = 'sedikit_lecet';
  static const String kondisiRusakRingan = 'rusak_ringan';
  static const String kondisiRusakBerat = 'rusak_berat';
  static const String kondisiHilang = 'hilang';
}

// ============================================================
// 2. KONFIGURASI MENU SIDEBAR PER ROLE
// ============================================================
class MenuItem {
  final String label;
  final IconData icon;
  final String route;
  final List<String> allowedRoles;

  const MenuItem({
    required this.label,
    required this.icon,
    required this.route,
    this.allowedRoles = const [],
  });

  bool isVisibleFor(String role) {
    if (allowedRoles.isEmpty) return true;
    return allowedRoles.contains(role);
  }
}

class AppMenus {
  AppMenus._();

  static const List<MenuItem> items = [
    MenuItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      route: '/dashboard',
    ),
    // ===== MENU KHUSUS SUPER ADMIN =====
    MenuItem(
      label: 'Pengguna',
      icon: Icons.manage_accounts_outlined,
      route: '/pengguna',
      allowedRoles: [AppConstants.roleSuperAdmin],
    ),
    MenuItem(
      label: 'Ormawa',
      icon: Icons.groups_2_outlined,
      route: '/ormawa',
      allowedRoles: [AppConstants.roleSuperAdmin],
    ),
    MenuItem(
      label: 'Rekap Transaksi',
      icon: Icons.assessment_outlined,
      route: '/rekap',
      allowedRoles: [AppConstants.roleSuperAdmin],
    ),
    MenuItem(
      label: 'Log Aktivitas',
      icon: Icons.history_edu_outlined,
      route: '/log',
      allowedRoles: [AppConstants.roleSuperAdmin],
    ),
    MenuItem(
      label: 'Pengaturan',
      icon: Icons.tune_outlined,
      route: '/pengaturan',
      allowedRoles: [AppConstants.roleSuperAdmin],
    ),
    // ===== MENU KHUSUS ADMIN ORMAWA =====
    MenuItem(
      label: 'Barang',
      icon: Icons.inventory_2_outlined,
      route: '/barang',
      allowedRoles: [AppConstants.roleAdminOrmawa],
    ),
    MenuItem(
      label: 'Kategori',
      icon: Icons.category_outlined,
      route: '/kategori',
      allowedRoles: [AppConstants.roleAdminOrmawa],
    ),
    MenuItem(
      label: 'Penyewaan',
      icon: Icons.assignment_outlined,
      route: '/penyewaan',
      allowedRoles: [AppConstants.roleAdminOrmawa, AppConstants.rolePenyewa],
    ),
    MenuItem(
      label: 'Pengembalian',
      icon: Icons.assignment_return_outlined,
      route: '/pengembalian',
      allowedRoles: [AppConstants.roleAdminOrmawa],
    ),
    MenuItem(
      label: 'Pembayaran',
      icon: Icons.payments_outlined,
      route: '/pembayaran',
      allowedRoles: [AppConstants.roleAdminOrmawa, AppConstants.rolePenyewa],
    ),
    MenuItem(
      label: 'Laporan',
      icon: Icons.bar_chart_outlined,
      route: '/laporan',
      allowedRoles: [AppConstants.roleAdminOrmawa],
    ),
    // ===== MENU BERSAMA =====
    MenuItem(
      label: 'Pesan',
      icon: Icons.chat_bubble_outline_rounded,
      route: '/chat',
    ),
  ];
}
