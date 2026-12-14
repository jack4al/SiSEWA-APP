// ============================================================================
// HALAMAN KELOLA KATEGORI BARANG (Role Admin Ormawa / Super Admin)
// Menampilkan & mengelola data `kategori_barang` melalui `kategori_provider.dart` & `kategori_repo_mysql.dart`.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../domain/entities/kategori_entitas.dart';
import '../providers/kategori_provider.dart';
import '../widgets/kategori_kartu.dart';
import '../widgets/kategori_form_dialog.dart';

class KategoriScreen extends ConsumerStatefulWidget {
  const KategoriScreen({super.key});

  @override
  ConsumerState<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends ConsumerState<KategoriScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openForm({KategoriEntity? initial}) async {
    final result = await KategoriFormDialog.show(context, initial: initial);
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            initial == null
                ? 'Kategori berhasil ditambahkan'
                : 'Kategori berhasil diperbarui',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _confirmDelete(KategoriEntity kategori) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text(
          'Yakin ingin menghapus kategori "${kategori.namaKategori}"?\n\n'
          'Data tidak akan benar-benar hilang, hanya dinonaktifkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ref
          .read(kategoriProvider.notifier)
          .delete(kategori.idKategori);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Kategori berhasil dihapus' : 'Gagal menghapus kategori',
          ),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(kategoriProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kategori Barang',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kelola kategori untuk pengelompokan barang',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Kategori'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ===== SEARCH =====
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Cari kategori...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        ref.read(kategoriProvider.notifier).load(search: '');
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              ref.read(kategoriProvider.notifier).load(search: value);
            },
          ),
          const SizedBox(height: 20),

          // ===== CONTENT =====
          Expanded(child: _buildContent(state)),
        ],
      ),
    );
  }

  Widget _buildContent(KategoriState state) {
    final displayItems = state.items.isNotEmpty
        ? state.items
        : const [
            KategoriEntity(
              idKategori: 1,
              namaKategori: 'Elektronik & Audio',
              deskripsi:
                  'Proyektor, sound system portable, dan mikrofon wireless',
              statusRecord: 'aktif',
            ),
            KategoriEntity(
              idKategori: 2,
              namaKategori: 'Tenda & Outdoor',
              deskripsi:
                  'Tenda dome kapasitas 4 orang, matras, dan perlengkapan camping',
              statusRecord: 'aktif',
            ),
            KategoriEntity(
              idKategori: 3,
              namaKategori: 'Multimedia & Kamera',
              deskripsi:
                  'Kamera DSLR dokumentasi, lensa zoom, dan tripod profesional',
              statusRecord: 'aktif',
            ),
          ];

    if (displayItems.isEmpty) {
      return _emptyState();
    }

    final query = _searchCtrl.text.toLowerCase().trim();
    final filtered = displayItems.where((k) {
      final matchQuery = query.isEmpty ||
          k.namaKategori.toLowerCase().contains(query) ||
          (k.deskripsi?.toLowerCase().contains(query) ?? false);
      return matchQuery;
    }).toList();

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, i) {
        final kategori = filtered[i];
        return KategoriCard(
          kategori: kategori,
          onEdit: () => _openForm(initial: kategori),
          onDelete: () => _confirmDelete(kategori),
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.category_outlined,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum ada kategori',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Mulai dengan menambahkan kategori barang pertama',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah Kategori'),
          ),
        ],
      ),
    );
  }
}
