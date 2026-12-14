// ============================================================================
// HALAMAN PENGATURAN SISTEM & MASTER KATEGORI (Role Super Admin)
// Mengelola parameter aplikasi dan daftar `kategori_barang` real dari `kategoriProvider`.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_constants.dart';
import '../../../../core/app_theme.dart';
import '../../../../core/sisewa_data_provider.dart';
import '../../../autentikasi/presentation/providers/autentikasi_provider.dart';
import '../../../inventaris/presentation/providers/kategori_provider.dart';

class KategoriItem {
  final int id;
  String nama;
  String deskripsi;
  int jumlahBarang;

  KategoriItem({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.jumlahBarang,
  });
}

class PengaturanSistemScreen extends ConsumerStatefulWidget {
  const PengaturanSistemScreen({super.key});

  @override
  ConsumerState<PengaturanSistemScreen> createState() => _PengaturanSistemScreenState();
}

class _PengaturanSistemScreenState extends ConsumerState<PengaturanSistemScreen> {
  final _namaAppCtrl = TextEditingController(text: AppConstants.appName);
  final _namaPanjangCtrl = TextEditingController(text: AppConstants.appFullName);
  final _taglineCtrl = TextEditingController(text: AppConstants.appTagline);
  final _biayaLayananCtrl = TextEditingController(text: '2500');
  final _maxDurasiCtrl = TextEditingController(text: '7');

  @override
  void dispose() {
    _namaAppCtrl.dispose();
    _namaPanjangCtrl.dispose();
    _taglineCtrl.dispose();
    _biayaLayananCtrl.dispose();
    _maxDurasiCtrl.dispose();
    super.dispose();
  }

  void _openAddKategoriDialog() {
    final namaCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tambah Kategori Master', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama Kategori', prefixIcon: Icon(Icons.category_outlined)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: deskripsiCtrl,
              decoration: const InputDecoration(labelText: 'Deskripsi Singkat', prefixIcon: Icon(Icons.description_outlined)),
            ),
          ],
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
              if (namaCtrl.text.trim().isEmpty) return;
              final ok = await ref.read(kategoriProvider.notifier).create(
                    namaKategori: namaCtrl.text.trim(),
                    deskripsi: deskripsiCtrl.text.trim().isEmpty ? null : deskripsiCtrl.text.trim(),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? 'Kategori master berhasil disimpan ke database!'
                        : (ref.read(kategoriProvider).error ?? 'Gagal menyimpan kategori')),
                    backgroundColor: ok ? AppColors.success : AppColors.error,
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState is AuthAuthenticated ? authState.user : null;
    final kategoriState = ref.watch(kategoriProvider);
    final barangList = ref.watch(sisewaSyncProvider).barangList;
    final kategoriItems = kategoriState.items.map((k) {
      final count = barangList
          .where((b) => b.kategori.toLowerCase().trim() == k.namaKategori.toLowerCase().trim())
          .length;
      return KategoriItem(
        id: k.idKategori,
        nama: k.namaKategori,
        deskripsi: k.deskripsi ?? 'Kategori inventaris ormawa',
        jumlahBarang: count,
      );
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Pengaturan Sistem',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Kelola parameter global aplikasi SISEWA, master kategori barang, dan akun pengelola.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ===== BAGIAN 1: PARAMETER GLOBAL PLATFORM =====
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.superAdminSurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.tune_rounded, color: AppColors.superAdminPrimary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Parameter Operasional Platform',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.superAdminPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Konfigurasi platform berhasil disimpan!'), backgroundColor: AppColors.success),
                        );
                      },
                      child: const Text('Simpan Konfigurasi'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _namaAppCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Singkat Aplikasi', prefixIcon: Icon(Icons.apps_rounded)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _namaPanjangCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Resmi Kepanjangan', prefixIcon: Icon(Icons.title_rounded)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _taglineCtrl,
                  decoration: const InputDecoration(labelText: 'Slogan / Tagline Aplikasi', prefixIcon: Icon(Icons.short_text_rounded)),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _biayaLayananCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Biaya Layanan per Transaksi (Rp)',
                          prefixIcon: Icon(Icons.monetization_on_outlined),
                          suffixText: 'IDR',
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextFormField(
                        controller: _maxDurasiCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Batas Maksimal Sewa Reguler',
                          prefixIcon: Icon(Icons.event_repeat_rounded),
                          suffixText: 'Hari',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===== BAGIAN 2: MASTER KATEGORI BARANG =====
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.category_rounded, color: Color(0xFFB45309), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Master Kategori Inventaris Kampus',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: _openAddKategoriDialog,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Tambah Kategori'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.superAdminPrimary,
                        side: const BorderSide(color: AppColors.superAdminBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: kategoriItems.length,
                  separatorBuilder: (_, _) => const Divider(height: 16),
                  itemBuilder: (context, index) {
                    final kat = kategoriItems[index];
                    return Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(kat.nama, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              Text(kat.deskripsi, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.superAdminSurface,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${kat.jumlahBarang} Barang',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.superAdminPrimary),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ===== BAGIAN 3: PROFIL SUPER ADMINISTRATOR =====
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFC7D2FE),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'SA',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF3730A3)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.namaLengkap ?? 'Administrator Utama SISEWA',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${user?.username ?? 'superadmin'} • Hak Akses Root / Super Administrator',
                        style: const TextStyle(fontSize: 12, color: AppColors.superAdminPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? 'sisewa.admin@upnjatim.ac.id',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Fitur ubah sandi Super Admin dapat diakses via menu Ubah Password')),
                    );
                  },
                  icon: const Icon(Icons.lock_reset_rounded, size: 16),
                  label: const Text('Ganti Password'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
