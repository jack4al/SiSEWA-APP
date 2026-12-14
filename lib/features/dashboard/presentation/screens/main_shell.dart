import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_constants.dart';
import '../../../../core/app_theme.dart';
import '../../../../core/widgets/app_sidebar.dart';
import '../../../../core/widgets/app_topbar.dart';
import '../../../autentikasi/presentation/providers/autentikasi_provider.dart';
import '../../../autentikasi/presentation/providers/profil_provider.dart';
import '../../../autentikasi/presentation/screens/profil_halaman.dart';
import '../../../chat/presentation/screens/chat_halaman.dart';
import '../../../inventaris/presentation/screens/barang_halaman.dart';
import '../../../inventaris/presentation/screens/kategori_halaman.dart';
import '../../../ormawa/presentation/screens/ormawa_halaman.dart';
import '../../../pembayaran/presentation/screens/pembayaran_civitas_halaman.dart';
import '../../../pembayaran/presentation/screens/pembayaran_ormawa_halaman.dart';
import '../../../penyewaan/presentation/screens/sewa_civitas_halaman.dart';
import '../../../penyewaan/presentation/screens/pengembalian_halaman.dart';
import '../../../penyewaan/presentation/screens/penyewaan_ormawa_halaman.dart';
import '../../../laporan/presentation/screens/laporan_ormawa_halaman.dart';
import '../../../laporan/presentation/screens/rekap_transaksi_halaman.dart';
import '../../../sistem/presentation/screens/log_aktivitas_halaman.dart';
import '../../../sistem/presentation/screens/pengaturan_sistem_halaman.dart';
import '../../../pengguna/presentation/screens/pengguna_halaman.dart';
import 'dashboard_civitas_halaman.dart';
import 'dashboard_ormawa_halaman.dart';
import 'dashboard_super_admin_halaman.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  String _activeRoute = '/dashboard';
  bool _sidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;
    final role = user?.role ?? '';
    final isPenyewa = user?.isPenyewa == true;
    final profile = ref.watch(profileProvider).asData?.value;

    // Filter menu berdasarkan role
    final menus = AppMenus.items.where((m) => m.isVisibleFor(role)).toList();

    return Scaffold(
      body: Row(
        children: [
          // ===== SIDEBAR =====
          AppSidebar(
            collapsed: _sidebarCollapsed,
            activeRoute: _activeRoute,
            menus: menus,
            onMenuTap: (route) => setState(() => _activeRoute = route),
            onToggleCollapse: () =>
                setState(() => _sidebarCollapsed = !_sidebarCollapsed),
            onLogout: _handleLogout,
            isPenyewa: isPenyewa,
          ),

          // ===== CONTENT AREA =====
          Expanded(
            child: Column(
              children: [
                // Topbar
                AppTopbar(
                  user: user,
                  namaOrganisasi: profile?.namaOrganisasi,
                  activeRoute: _activeRoute,
                  onToggleSidebar: () =>
                      setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                  onProfileTap: () => setState(() => _activeRoute = '/profil'),
                  onChatTap: () => setState(() => _activeRoute = '/chat'),
                  onLogoutTap: _handleLogout,
                ),

                // Konten halaman
                Expanded(child: _buildContent(isPenyewa, user?.isSuperAdmin == true)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isPenyewa, bool isSuperAdmin) {
    // Mode Khusus Super Administrator: Pemantauan ekosistem, ormawa, pengguna, & rekap
    if (isSuperAdmin) {
      switch (_activeRoute) {
        case '/dashboard':
          return const SuperAdminDashboardScreen();
        case '/pengguna':
          return const PenggunaScreen();
        case '/ormawa':
          return const OrmawaScreen();
        case '/rekap':
          return const RekapTransaksiScreen();
        case '/log':
          return const LogAktivitasScreen();
        case '/pengaturan':
          return const PengaturanSistemScreen();
        case '/chat':
          return const ChatScreen();
        case '/profil':
          return ProfileScreen(
            onBack: () => setState(() => _activeRoute = '/dashboard'),
          );
        default:
          return const SuperAdminDashboardScreen();
      }
    }

    // Mode Khusus Civitas (Penyewa): Fitur terpadu penyewa
    if (isPenyewa) {
      switch (_activeRoute) {
        case '/dashboard':
          return const CivitasDashboardScreen();
        case '/penyewaan':
          return const CivitasSewaScreen();
        case '/pembayaran':
          return const CivitasPembayaranScreen();
        case '/chat':
          return const ChatScreen();
        case '/profil':
          return ProfileScreen(
            onBack: () => setState(() => _activeRoute = '/dashboard'),
          );
        default:
          return const CivitasDashboardScreen();
      }
    }

    // Mode Ormawa (Admin): Fitur inventaris, operasional & keuangan
    switch (_activeRoute) {
      case '/dashboard':
        return const DashboardScreen();
      case '/barang':
        return const BarangScreen();
      case '/kategori':
        return const KategoriScreen();
      case '/penyewaan':
        return const PenyewaanScreen();
      case '/pengembalian':
        return const PengembalianScreen();
      case '/pembayaran':
        return const PembayaranScreen();
      case '/laporan':
        return const LaporanScreen();
      case '/chat':
        return const ChatScreen();
      case '/profil':
        return ProfileScreen(
          onBack: () => setState(() => _activeRoute = '/dashboard'),
        );
      default:
        return const DashboardScreen();
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }
}
