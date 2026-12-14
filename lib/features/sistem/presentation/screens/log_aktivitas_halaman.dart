// ============================================================================
// HALAMAN LOG AKTIVITAS SISTEM (Role Super Admin)
// Mengambil audit trail real dari tabel `log_aktivitas LEFT JOIN users` di MySQL.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/mysql_database.dart';

class LogItemModel {
  final String id;
  final String username;
  final String role;
  final String actionType; // 'LOGIN', 'TAMBAH', 'EDIT', 'HAPUS', 'VERIFIKASI'
  final String modul; // 'Pengguna', 'Ormawa', 'Barang', 'Pembayaran', 'Sistem'
  final String deskripsi;
  final String ipAddress;
  final DateTime timestamp;

  const LogItemModel({
    required this.id,
    required this.username,
    required this.role,
    required this.actionType,
    required this.modul,
    required this.deskripsi,
    required this.ipAddress,
    required this.timestamp,
  });
}

class LogAktivitasScreen extends ConsumerStatefulWidget {
  const LogAktivitasScreen({super.key});

  @override
  ConsumerState<LogAktivitasScreen> createState() => _LogAktivitasScreenState();
}

class _LogAktivitasScreenState extends ConsumerState<LogAktivitasScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedFilter = 'Semua';

  List<LogItemModel> _logList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogsFromDb();
  }

  String _mapActionType(String aktivitas) {
    final a = aktivitas.toLowerCase();
    if (a.contains('login')) return 'LOGIN';
    if (a.contains('hapus') || a.contains('nonaktif') || a.contains('tolak')) return 'HAPUS';
    if (a.contains('verifikasi') || a.contains('approve') || a.contains('konfirmasi')) return 'VERIFIKASI';
    if (a.contains('edit') || a.contains('ubah') || a.contains('reset')) return 'EDIT';
    if (a.contains('tambah') || a.contains('buat') || a.contains('inisialisasi')) return 'TAMBAH';
    return 'EDIT';
  }

  Future<void> _loadLogsFromDb() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT l.id_log, l.aktivitas, COALESCE(l.modul, 'Sistem') AS modul, "
        "COALESCE(l.deskripsi, '') AS deskripsi, COALESCE(l.ip_address, '127.0.0.1') AS ip_address, "
        "l.created_at, COALESCE(u.username, 'sistem') AS username, COALESCE(u.role, 'admin') AS role "
        "FROM log_aktivitas l "
        "LEFT JOIN users u ON u.id_user = l.id_user "
        "ORDER BY l.id_log DESC",
      );

      final loaded = result.rows.map((row) {
        final aktivitas = row.colByName('aktivitas') ?? '';
        final deskripsi = row.colByName('deskripsi') ?? '';
        return LogItemModel(
          id: row.colByName('id_log') ?? '0',
          username: row.colByName('username') ?? 'sistem',
          role: row.colByName('role') ?? 'admin',
          actionType: _mapActionType(aktivitas),
          modul: row.colByName('modul') ?? 'Sistem',
          deskripsi: deskripsi.isNotEmpty ? '$aktivitas — $deskripsi' : aktivitas,
          ipAddress: row.colByName('ip_address') ?? '127.0.0.1',
          timestamp: DateTime.tryParse(row.colByName('created_at') ?? '') ?? DateTime.now(),
        );
      }).toList();

      if (mounted) {
        setState(() {
          _logList = loaded;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('⚠️ Gagal memuat log_aktivitas dari MySQL: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<LogItemModel> get _filteredLogs {
    final q = _searchCtrl.text.toLowerCase().trim();
    return _logList.where((l) {
      final matchQ = q.isEmpty ||
          l.username.toLowerCase().contains(q) ||
          l.deskripsi.toLowerCase().contains(q) ||
          l.modul.toLowerCase().contains(q) ||
          l.actionType.toLowerCase().contains(q) ||
          l.ipAddress.contains(q);

      final matchF = _selectedFilter == 'Semua' ||
          l.actionType.toUpperCase() == _selectedFilter.toUpperCase() ||
          l.modul.toLowerCase() == _selectedFilter.toLowerCase();

      return matchQ && matchF;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLogs;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Log Aktivitas Sistem',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.6,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Audit trail keamanan, riwayat operasional, dan mutasi data oleh seluruh pengguna SISEWA.',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await _loadLogsFromDb();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Log audit sistem diperbarui dari database'), duration: Duration(seconds: 1)),
                  );
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Segarkan Log'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.superAdminPrimary,
                  side: const BorderSide(color: AppColors.superAdminBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ===== STATS LOG MINI =====
          LayoutBuilder(
            builder: (context, constraints) {
              final cross = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 540 ? 2 : 1);
              return GridView.count(
                crossAxisCount: cross,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 90,
                children: [
                  _buildStatMini('Total Entri Log', '${_logList.length} Aksi', Icons.history_rounded, AppColors.superAdminPrimary),
                  _buildStatMini('Aktivitas Login', '${_logList.where((l) => l.actionType == 'LOGIN').length} Sesi', Icons.login_rounded, AppColors.info),
                  _buildStatMini('Mutasi Data', '${_logList.where((l) => l.actionType == 'TAMBAH' || l.actionType == 'EDIT').length} Operasi', Icons.edit_note_rounded, AppColors.warning),
                  _buildStatMini('Tindakan Kritis', '${_logList.where((l) => l.actionType == 'HAPUS').length} Hapus', Icons.delete_outline_rounded, AppColors.error),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // ===== SEARCH & FILTER PILLS =====
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari username, aktivitas, modul, atau alamat IP...',
                    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Semua'),
                      _buildFilterChip('LOGIN'),
                      _buildFilterChip('TAMBAH'),
                      _buildFilterChip('EDIT'),
                      _buildFilterChip('VERIFIKASI'),
                      _buildFilterChip('HAPUS'),
                      _buildFilterChip('Ormawa'),
                      _buildFilterChip('Barang'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ===== LIST AUDIT TRAIL =====
          Container(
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
                    const Text(
                      'Riwayat Audit Trail',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${filtered.length} Log Tercatat',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.superAdminPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('Tidak ada log yang sesuai dengan filter', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 20),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _buildLogRow(item);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: AppColors.superAdminPrimary,
        backgroundColor: const Color(0xFFF3F4F6),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textSecondary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
        onSelected: (selected) {
          if (selected) setState(() => _selectedFilter = label);
        },
      ),
    );
  }

  Widget _buildStatMini(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  val,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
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

  Widget _buildLogRow(LogItemModel item) {
    Color badgeBg = const Color(0xFFEFF6FF);
    Color badgeFg = AppColors.info;

    switch (item.actionType) {
      case 'LOGIN':
        badgeBg = const Color(0xFFEFF6FF);
        badgeFg = const Color(0xFF3B82F6);
        break;
      case 'TAMBAH':
        badgeBg = AppColors.successBg;
        badgeFg = AppColors.success;
        break;
      case 'EDIT':
        badgeBg = const Color(0xFFFEF3C7);
        badgeFg = const Color(0xFFB45309);
        break;
      case 'VERIFIKASI':
        badgeBg = AppColors.superAdminSurface;
        badgeFg = AppColors.superAdminPrimary;
        break;
      case 'HAPUS':
        badgeBg = AppColors.errorBg;
        badgeFg = AppColors.error;
        break;
    }

    final timeStr =
        '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')} • ${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Action Badge
        Container(
          width: 82,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            item.actionType,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: badgeFg,
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.deskripsi,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Text(
                    '@${item.username}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.superAdminPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('• Modul ${item.modul}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                  const SizedBox(width: 6),
                  Text('• IP: ${item.ipAddress}', style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Timestamp
        Text(
          timeStr,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textHint,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
