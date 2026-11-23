import 'package:flutter/material.dart';

import 'app_constants.dart';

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
