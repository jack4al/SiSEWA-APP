// ============================================================================
// HALAMAN KELOLA UNIT ORMAWA (Role Super Admin)
// Menampilkan daftar organisasi (`ormawaList`) serta form tambah/edit/toggle status ke MySQL.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/sisewa_data_provider.dart';
import '../../../../core/app_theme.dart';
import '../../../../core/widgets/charts/horizontal_bar_chart.dart';

typedef OrmawaModelItem = SyncOrmawa;

class OrmawaScreen extends ConsumerStatefulWidget {
  const OrmawaScreen({super.key});

  @override
  ConsumerState<OrmawaScreen> createState() => _OrmawaScreenState();
}

class _OrmawaScreenState extends ConsumerState<OrmawaScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sisewaSyncProvider.notifier).fetchOrmawaFromDb();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<SyncOrmawa> get _filteredOrmawa {
    final ormawaList = ref.watch(sisewaSyncProvider).ormawaList;
    final q = _searchCtrl.text.toLowerCase().trim();
    return ormawaList.where((o) {
      final matchQ = q.isEmpty ||
          o.namaOrganisasi.toLowerCase().contains(q) ||
          o.singkatan.toLowerCase().contains(q) ||
          o.fakultas.toLowerCase().contains(q) ||
          o.email.toLowerCase().contains(q);

      final matchF = _selectedFilter == 'Semua' ||
          (_selectedFilter == 'Aktif' && o.status == 'aktif') ||
          (_selectedFilter == 'Nonaktif' && o.status == 'nonaktif') ||
          (_selectedFilter == 'Tingkat Fakultas' && o.fakultas.contains('Fakultas')) ||
          (_selectedFilter == 'Tingkat Universitas' && o.fakultas == 'Universitas');

      return matchQ && matchF;
    }).toList();
  }

  void _openAddOrmawaDialog() {
    final namaCtrl = TextEditingController();
    final singkatanCtrl = TextEditingController();
    final fakultasCtrl = TextEditingController(text: 'Fakultas Ilmu Komputer');
    final jurusanCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final telpCtrl = TextEditingController();
    final alamatCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.superAdminSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.groups_2_rounded, color: AppColors.superAdminPrimary, size: 22),
              ),
              const SizedBox(width: 12),
              const Text('Tambah Unit Ormawa Baru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap Organisasi',
                      hintText: 'Misal: Himpunan Mahasiswa Sistem Informasi',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: singkatanCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Singkatan / Kode',
                            hintText: 'HMSI',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: fakultasCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Fakultas / Naungan',
                            hintText: 'Fakultas / Universitas',
                            prefixIcon: Icon(Icons.school_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: jurusanCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Jurusan / Program Studi',
                      hintText: 'Sistem Informasi (opsional jika tingkat Univ)',
                      prefixIcon: Icon(Icons.account_tree_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: emailCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Email Resmi',
                            hintText: 'hmsi@univ.ac.id',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: telpCtrl,
                          decoration: const InputDecoration(
                            labelText: 'No. WhatsApp Kontak',
                            hintText: '08123456789',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alamatCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Sekretariat',
                      hintText: 'Gedung PKM Lt. 2 Ruang 201',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.superAdminPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () async {
                if (namaCtrl.text.trim().isEmpty) return;

                final nama = namaCtrl.text.trim();
                final singkatan = singkatanCtrl.text.trim().isNotEmpty
                    ? singkatanCtrl.text.trim()
                    : (nama.length > 4 ? nama.substring(0, 4).toUpperCase() : nama.toUpperCase());
                final fakultas = fakultasCtrl.text.trim();
                final jurusan = jurusanCtrl.text.trim();
                final email = emailCtrl.text.trim();
                final telp = telpCtrl.text.trim();
                final alamat = alamatCtrl.text.trim();

                final scaffoldMessenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(ctx);

                try {
                  await ref.read(sisewaSyncProvider.notifier).addOrmawaFull(
                        nama: nama,
                        singkatan: singkatan,
                        fakultas: fakultas,
                        jurusan: jurusan,
                        email: email,
                        telp: telp,
                        alamat: alamat,
                      );

                  navigator.pop();
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('Unit "$singkatan" berhasil didaftarkan ke database phpMyAdmin dan aktif di sistem!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } catch (e) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('❌ Gagal mendaftarkan ormawa ke database: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: const Text('Simpan Ormawa'),
            ),
          ],
        );
      },
    );
  }

  void _openEditOrmawaDialog(OrmawaModelItem item) {
    final namaCtrl = TextEditingController(text: item.namaOrganisasi);
    final singkatanCtrl = TextEditingController(text: item.singkatan);
    final emailCtrl = TextEditingController(text: item.email);
    final telpCtrl = TextEditingController(text: item.noTelepon);
    final alamatCtrl = TextEditingController(text: item.alamat);
    String status = item.status;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.superAdminSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_outlined, color: AppColors.superAdminPrimary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text('Edit Ormawa: ${item.singkatan}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: namaCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Lengkap Organisasi', prefixIcon: Icon(Icons.business_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: singkatanCtrl,
                        decoration: const InputDecoration(labelText: 'Singkatan', prefixIcon: Icon(Icons.badge_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: telpCtrl,
                        decoration: const InputDecoration(labelText: 'No. Telepon', prefixIcon: Icon(Icons.phone_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: alamatCtrl,
                        decoration: const InputDecoration(labelText: 'Alamat Sekretariat', prefixIcon: Icon(Icons.location_on_outlined)),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        value: status,
                        decoration: const InputDecoration(labelText: 'Status Kelembagaan', prefixIcon: Icon(Icons.toggle_on_outlined)),
                        items: const [
                          DropdownMenuItem(value: 'aktif', child: Text('Aktif (Bisa Mengelola Barang)')),
                          DropdownMenuItem(value: 'nonaktif', child: Text('Nonaktif (Dibekukan)')),
                        ],
                        onChanged: (v) => setDialogState(() => status = v!),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.superAdminPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () async {
                    final newName = namaCtrl.text.trim();
                    final newSingkatan = singkatanCtrl.text.trim();
                    final newEmail = emailCtrl.text.trim();
                    final newTelp = telpCtrl.text.trim();
                    final newAlamat = alamatCtrl.text.trim();
                    final newStatus = status;

                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(ctx);

                    if (newName.isEmpty) {
                      scaffoldMessenger.showSnackBar(
                        const SnackBar(
                          content: Text('Nama organisasi tidak boleh kosong!'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }

                    try {
                      await ref.read(sisewaSyncProvider.notifier).updateOrmawaFull(
                            id: item.id,
                            namaOrganisasi: newName,
                            singkatan: newSingkatan.isNotEmpty ? newSingkatan : item.singkatan,
                            email: newEmail,
                            noTelepon: newTelp,
                            alamat: newAlamat,
                            status: newStatus,
                          );

                      navigator.pop();
                      scaffoldMessenger.showSnackBar(
                        SnackBar(
                          content: Text('Organisasi "$newSingkatan" berhasil diperbarui di database dan sinkron ke seluruh dashboard!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    } catch (e) {
                      scaffoldMessenger.showSnackBar(
                        SnackBar(
                          content: Text('❌ Gagal memperbarui organisasi di database: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan Perubahan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(sisewaSyncProvider);
    final ormawaList = syncState.ormawaList;
    final barangList = syncState.barangList;
    final filtered = _filteredOrmawa;

    final totalOrmawa = ormawaList.length;
    final totalAktif = ormawaList.where((o) => o.status == 'aktif').length;
    final totalAdmin = ormawaList.fold<int>(0, (sum, o) => sum + o.jumlahAdmin);

    // Siapkan data untuk Chart 4: Horizontal Bar Chart
    final horizontalBarItems = ormawaList.map((o) {
      final itemsForOrg = barangList.where((b) {
        final t = b.unitOrmawa.toLowerCase();
        final s = o.singkatan.toLowerCase();
        final n = o.namaOrganisasi.toLowerCase();
        return t.contains(s) || s.contains(t) || t.contains(n) || n.contains(t);
      }).toList();

      final totalUnit = itemsForOrg.fold<int>(0, (sum, b) => sum + b.stokTotal);

      return HorizontalBarItem(
        title: o.singkatan,
        subtitle: '${itemsForOrg.length} jenis barang terdata',
        value: totalUnit,
      );
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER & BUTTON TAMBAH =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Organisasi Mahasiswa',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.6,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Kelola legalitas unit ormawa, akun pengurus inventaris, dan persebaran aset.',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _openAddOrmawaDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Daftarkan Ormawa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.superAdminPrimary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ===== STATS CARDS MINI =====
          LayoutBuilder(
            builder: (context, constraints) {
              final cross = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 560 ? 2 : 1);
              return GridView.count(
                crossAxisCount: cross,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 95,
                children: [
                  _buildStatMini('Unit Ormawa Terdaftar', '$totalOrmawa Ormawa', Icons.account_balance_outlined, AppColors.superAdminPrimary),
                  _buildStatMini('Status Aktif Operasional', '$totalAktif Lembaga', Icons.verified_outlined, AppColors.success),
                  _buildStatMini('Total Admin Pengurus', '$totalAdmin Akun', Icons.badge_outlined, AppColors.info),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // ===== CHART 4: HORIZONTAL BAR CHART PERSEBARAN ASET =====
          HorizontalBarChartWidget(
            title: 'Distribusi Unit Aset Inventaris per Ormawa',
            subtitle: 'Perbandingan total kapasitas barang yang dikelola masing-masing lembaga',
            items: horizontalBarItems,
          ),
          const SizedBox(height: 24),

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
                    hintText: 'Cari nama ormawa, singkatan, fakultas, atau email...',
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
                      _buildFilterChip('Aktif'),
                      _buildFilterChip('Nonaktif'),
                      _buildFilterChip('Tingkat Fakultas'),
                      _buildFilterChip('Tingkat Universitas'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ===== LIST / CARDS ORMAWA =====
          if (filtered.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 50),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.business_outlined, size: 48, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  const Text('Tidak ada unit ormawa ditemukan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final ormawa = filtered[index];
                return _buildOrmawaCard(ormawa, barangList);
              },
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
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
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  val,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.3),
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

  Widget _buildOrmawaCard(OrmawaModelItem item, List<SyncBarang> barangList) {
    final isAktif = item.status == 'aktif';

    // Hitung barang ormawa ini
    final ormawaBarang = barangList.where((b) {
      final t = b.unitOrmawa.toLowerCase();
      final s = item.singkatan.toLowerCase();
      return t.contains(s) || s.contains(t);
    }).toList();

    final totalUnit = ormawaBarang.fold<int>(0, (sum, b) => sum + b.stokTotal);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo / Initials
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.superAdminSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.superAdminBorder),
            ),
            alignment: Alignment.center,
            child: Text(
              item.singkatan.isNotEmpty ? item.singkatan.substring(0, item.singkatan.length > 3 ? 3 : item.singkatan.length) : 'ORM',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.superAdminPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Detail Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.namaOrganisasi,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isAktif ? AppColors.successBg : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isAktif ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isAktif ? AppColors.success : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.singkatan} • ${item.fakultas} (${item.jurusan})',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.badge_outlined, size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text('${item.jumlahAdmin} Admin', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.superAdminSurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 12, color: AppColors.superAdminPrimary),
                          const SizedBox(width: 4),
                          Text('$totalUnit Unit Aset (${ormawaBarang.length} Jenis)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.superAdminPrimary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.alamat,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textHint),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Row(
            children: [
              IconButton(
                tooltip: 'Edit Data Ormawa',
                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.superAdminPrimary),
                onPressed: () => _openEditOrmawaDialog(item),
              ),
              IconButton(
                tooltip: isAktif ? 'Nonaktifkan Ormawa' : 'Aktifkan Ormawa',
                icon: Icon(
                  isAktif ? Icons.toggle_on : Icons.toggle_off_outlined,
                  size: 26,
                  color: isAktif ? AppColors.success : AppColors.textHint,
                ),
                onPressed: () async {
                  final newStatus = isAktif ? 'nonaktif' : 'aktif';
                  final scaffoldMessenger = ScaffoldMessenger.of(context);

                  try {
                    await ref.read(sisewaSyncProvider.notifier).toggleOrmawaStatusFull(item.id, newStatus);
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text('Status lembaga ${item.singkatan} diubah menjadi $newStatus di database phpMyAdmin'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  } catch (e) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text('❌ Gagal mengubah status di database: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
