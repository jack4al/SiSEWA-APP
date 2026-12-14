// ============================================================================
// DASHBOARD SUPER ADMIN
// Menampilkan statistik makro (Total Transaksi, Kas Platform, Ormawa, Unit Aset) & grafik dari `sisewaSyncProvider`.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/sisewa_data_provider.dart';
import '../../../../core/app_theme.dart';
import '../../../../core/widgets/charts/donut_chart.dart';
import '../../../../core/widgets/charts/vertical_bar_chart.dart';

class SuperAdminDashboardScreen extends ConsumerWidget {
  const SuperAdminDashboardScreen({super.key});

  String _formatCurrency(double amount) {
    final formatted = amount.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(sisewaSyncProvider);

    // 1. Data Transaksi
    final sewaList = syncState.sewaList;
    final totalTransaksi = sewaList.length;

    // 2. Data Kas Masuk
    final bayarList = syncState.bayarList;
    final totalKasMasuk = bayarList
        .where((b) => b.status == 'lunas')
        .fold<double>(0, (sum, b) => sum + b.nominal);

    // 3. Data Barang & Ormawa
    final barangList = syncState.barangList;
    final ormawaSet = barangList.map((b) => b.unitOrmawa).toSet();
    final totalOrmawa = ormawaSet.length;
    final totalAsetUnit = barangList.fold<int>(0, (sum, b) => sum + b.stokTotal);

    // 4. Hitung chart 1: Transaksi per Ormawa
    final ormawaTransaksiMap = <String, double>{};
    for (final sewa in sewaList) {
      final org = sewa.ormawaTujuan.isNotEmpty ? sewa.ormawaTujuan : 'Lainnya';
      ormawaTransaksiMap[org] = (ormawaTransaksiMap[org] ?? 0) + 1;
    }
    // Jika ada ormawa yang belum punya transaksi, tambahkan dengan value 0
    for (final org in ormawaSet) {
      ormawaTransaksiMap.putIfAbsent(org, () => 0);
    }

    final barChartData = ormawaTransaksiMap.entries.map((e) {
      // Shorten label for chart axis
      String shortLabel = e.key;
      final matchOrg = syncState.ormawaList.where((o) => o.namaOrganisasi == e.key || o.singkatan == e.key).firstOrNull;
      if (matchOrg != null && matchOrg.singkatan.isNotEmpty) {
        shortLabel = matchOrg.singkatan;
      } else if (shortLabel.contains('BEM')) {
        shortLabel = 'BEM FASILKOM';
      } else if (shortLabel.contains('Himpunan') || shortLabel.contains('HIMASIFO')) {
        shortLabel = 'HIMASIFO';
      } else if (shortLabel.contains('Basket')) {
        shortLabel = 'BASKET';
      } else if (shortLabel.contains('Mahapala')) {
        shortLabel = 'MAHAPALA';
      } else if (shortLabel.length > 10) {
        shortLabel = '${shortLabel.substring(0, 9)}...';
      }

      return BarDataPoint(
        label: shortLabel,
        value: e.value,
        subtitle: e.key,
        color: AppColors.superAdminPrimary,
      );
    }).toList();

    // 5. Hitung chart 2: Distribusi Status Transaksi
    final countSelesai = sewaList.where((s) => s.status == 'selesai').length.toDouble();
    final countDisetujui = sewaList.where((s) => s.status == 'disetujui').length.toDouble();
    final countMenunggu = sewaList.where((s) => s.status == 'menunggu').length.toDouble();
    final countDitolak = sewaList.where((s) => s.status == 'ditolak').length.toDouble();

    final donutSegments = [
      DonutSegment(label: 'Selesai', value: countSelesai, color: AppColors.success),
      DonutSegment(label: 'Sedang Berjalan', value: countDisetujui, color: AppColors.warning),
      DonutSegment(label: 'Menunggu Review', value: countMenunggu, color: AppColors.info),
      DonutSegment(label: 'Ditolak / Batal', value: countDitolak, color: AppColors.error),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== 1. BANNER STAT STATUS MAKR0 =====
          _buildHeroBanner(totalKasMasuk, totalTransaksi, totalOrmawa, totalAsetUnit),
          const SizedBox(height: 20),

          // ===== 2. 4 STAT MINI CARDS =====
          LayoutBuilder(
            builder: (context, constraints) {
              final cross = constraints.maxWidth > 920 ? 4 : (constraints.maxWidth > 540 ? 2 : 1);
              return GridView.count(
                crossAxisCount: cross,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 105,
                children: [
                  _buildStatCard(
                    title: 'Total Transaksi',
                    val: '$totalTransaksi Sewa',
                    subtitle: 'Semua unit ormawa',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.superAdminPrimary,
                    bgColor: AppColors.superAdminSurface,
                  ),
                  _buildStatCard(
                    title: 'Total Kas Platform',
                    val: _formatCurrency(totalKasMasuk),
                    subtitle: 'Pembayaran valid terverifikasi',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppColors.success,
                    bgColor: AppColors.successBg,
                  ),
                  _buildStatCard(
                    title: 'Unit Ormawa Aktif',
                    val: '$totalOrmawa Ormawa',
                    subtitle: 'Terdaftar dalam sistem',
                    icon: Icons.account_balance_rounded,
                    color: const Color(0xFFF59E0B),
                    bgColor: const Color(0xFFFEF3C7),
                  ),
                  _buildStatCard(
                    title: 'Total Unit Aset',
                    val: '$totalAsetUnit Barang',
                    subtitle: 'Kapasitas inventaris kampus',
                    icon: Icons.inventory_2_rounded,
                    color: const Color(0xFF3B82F6),
                    bgColor: const Color(0xFFEFF6FF),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // ===== 3. DUA CHART UTAMA (BAR CHART & DONUT CHART) =====
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 960;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Chart 1: Transaksi per Ormawa
                    Expanded(
                      flex: 6,
                      child: VerticalBarChartWidget(
                        title: 'Aktivitas Transaksi per Ormawa',
                        subtitle: 'Frekuensi peminjaman aset di masing-masing ormawa',
                        data: barChartData,
                        height: 290,
                        valueSuffix: ' sewa',
                      ),
                    ),
                    const SizedBox(width: 18),
                    // Chart 2: Status Transaksi Donut
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 290,
                        child: DonutChartWidget(
                          title: 'Distribusi Status Transaksi',
                          centerLabel: 'Total Sewa',
                          segments: donutSegments,
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    VerticalBarChartWidget(
                      title: 'Aktivitas Transaksi per Ormawa',
                      subtitle: 'Frekuensi peminjaman aset di masing-masing ormawa',
                      data: barChartData,
                      height: 290,
                      valueSuffix: ' sewa',
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 280,
                      child: DonutChartWidget(
                        title: 'Distribusi Status Transaksi',
                        centerLabel: 'Total Sewa',
                        segments: donutSegments,
                      ),
                    ),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 24),

          // ===== 4. TABEL 5 TRANSAKSI TERBARU LINTAS ORMAWA =====
          _buildRecentTransactionsTable(sewaList),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(
    double totalKas,
    int totalSewa,
    int totalOrmawa,
    int totalAset,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3730A3), // Indigo-800
            Color(0xFF4F46E5), // Indigo-600
            Color(0xFF6366F1), // Indigo-500
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text(
                        'Pusat Kendali Super Administrator',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pemantauan Ekosistem SISEWA Kampus',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mengelola $totalOrmawa unit ormawa, $totalAset total unit inventaris, dan memfasilitasi $totalSewa transaksi sewa mahasiswa secara transparan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.analytics_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String val,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  val,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textHint,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsTable(List<SyncPenyewaan> list) {
    final recent = list.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Transaksi Sewa Terbaru (Lintas Ormawa)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pencatatan real-time pengajuan pinjam & status penyelesaian',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${list.length} Total Transaksi',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  'Belum ada transaksi tercatat di sistem',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recent.length,
              separatorBuilder: (_, __) => const Divider(height: 20),
              itemBuilder: (context, index) {
                final item = recent[index];

                Color statusBg = AppColors.infoBg;
                Color statusFg = AppColors.info;
                String statusLabel = 'Menunggu';

                if (item.status == 'disetujui') {
                  statusBg = AppColors.warningBg;
                  statusFg = AppColors.warning;
                  statusLabel = 'Berjalan';
                } else if (item.status == 'selesai') {
                  statusBg = AppColors.successBg;
                  statusFg = AppColors.success;
                  statusLabel = 'Selesai';
                } else if (item.status == 'ditolak') {
                  statusBg = AppColors.errorBg;
                  statusFg = AppColors.error;
                  statusLabel = 'Ditolak';
                }

                return Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.superAdminSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.assignment_outlined,
                        size: 20,
                        color: AppColors.superAdminPrimary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                item.kodeSewa,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.superAdminPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: statusBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: statusFg,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.ormawaTujuan,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.namaPenyewa} (${item.npm}) • ${item.namaBarang}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatCurrency(item.totalHarga),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${item.tglMulai.day}/${item.tglMulai.month}/${item.tglMulai.year}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
