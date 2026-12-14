// ============================================================================
// HALAMAN KELOLA PENGGUNA (Role Super Admin)
// Query langsung ke tabel `users`, `peminjam`, `user_organisasi`, & `log_aktivitas` di MySQL.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/mysql_database.dart';

class UserModelItem {
  final String id;
  String namaLengkap;
  String username;
  String email;
  String noTelepon;
  String role; // 'penyewa', 'admin_ormawa'
  String npmOrOrganisasi;
  String status; // 'aktif', 'nonaktif'
  DateTime createdAt;

  UserModelItem({
    required this.id,
    required this.namaLengkap,
    required this.username,
    required this.email,
    required this.noTelepon,
    required this.role,
    required this.npmOrOrganisasi,
    required this.status,
    required this.createdAt,
  });
}

class PenggunaScreen extends ConsumerStatefulWidget {
  const PenggunaScreen({super.key});

  @override
  ConsumerState<PenggunaScreen> createState() => _PenggunaScreenState();
}

class _PenggunaScreenState extends ConsumerState<PenggunaScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedFilter = 'Semua';

  List<UserModelItem> _userList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsersFromDb();
  }

  Future<void> _loadUsersFromDb() async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final conn = await Database.getConnection();
      final result = await conn.execute(
        "SELECT u.id_user, u.nama_lengkap, u.username, COALESCE(u.email, '') AS email, "
        "COALESCE(u.no_telepon, '') AS no_telepon, u.role, ms.kode_status AS status, u.created_at, "
        "pm.npm, pm.jurusan, o.nama_organisasi "
        "FROM users u "
        "JOIN master_status ms ON ms.id_status = u.id_status "
        "LEFT JOIN peminjam pm ON pm.id_user = u.id_user "
        "LEFT JOIN user_organisasi uo ON uo.id_user = u.id_user "
        "LEFT JOIN organisasi o ON o.id_organisasi = uo.id_organisasi "
        "ORDER BY u.id_user DESC",
      );

      final loaded = result.rows.map((row) {
        final role = row.colByName('role') ?? 'penyewa';
        final npm = row.colByName('npm') ?? '';
        final jurusan = row.colByName('jurusan') ?? '';
        final namaOrg = row.colByName('nama_organisasi') ?? '';

        String npmOrOrg;
        if (role == 'admin') {
          npmOrOrg = 'Pusat Pengelola SISEWA';
        } else if (role == 'admin_ormawa') {
          npmOrOrg = namaOrg.isNotEmpty ? namaOrg : 'Pengurus Ormawa';
        } else {
          if (npm.isNotEmpty && jurusan.isNotEmpty) {
            npmOrOrg = '$npm • $jurusan';
          } else {
            npmOrOrg = npm.isNotEmpty ? npm : (jurusan.isNotEmpty ? jurusan : 'Civitas Akademika');
          }
        }

        return UserModelItem(
          id: row.colByName('id_user') ?? '0',
          namaLengkap: row.colByName('nama_lengkap') ?? '',
          username: row.colByName('username') ?? '',
          email: row.colByName('email') ?? '',
          noTelepon: row.colByName('no_telepon') ?? '',
          role: role,
          npmOrOrganisasi: npmOrOrg,
          status: row.colByName('status') ?? 'aktif',
          createdAt: DateTime.tryParse(row.colByName('created_at') ?? '') ?? DateTime.now(),
        );
      }).toList();

      if (mounted) {
        setState(() {
          _userList = loaded;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('⚠️ Gagal memuat daftar pengguna dari MySQL: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<UserModelItem> get _filteredUsers {
    final query = _searchCtrl.text.toLowerCase().trim();
    return _userList.where((u) {
      final matchQuery = query.isEmpty ||
          u.namaLengkap.toLowerCase().contains(query) ||
          u.username.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query) ||
          u.npmOrOrganisasi.toLowerCase().contains(query);

      final matchFilter = _selectedFilter == 'Semua' ||
          (_selectedFilter == 'Mahasiswa Penyewa' && u.role == 'penyewa') ||
          (_selectedFilter == 'Admin Ormawa' && u.role == 'admin_ormawa') ||
          (_selectedFilter == 'Super Admin' && u.role == 'admin') ||
          (_selectedFilter == 'Aktif' && u.status == 'aktif') ||
          (_selectedFilter == 'Nonaktif' && u.status == 'nonaktif');

      return matchQuery && matchFilter;
    }).toList();
  }

  void _openCreateUserDialog() {
    final namaCtrl = TextEditingController();
    final usernameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final noTelpCtrl = TextEditingController();
    final identitasCtrl = TextEditingController();
    String role = 'penyewa';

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
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.person_add_alt_1_rounded, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text('Tambah Pengguna Baru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: role,
                        decoration: const InputDecoration(labelText: 'Peran Akun / Role', prefixIcon: Icon(Icons.badge_outlined)),
                        items: const [
                          DropdownMenuItem(value: 'penyewa', child: Text('Mahasiswa Penyewa')),
                          DropdownMenuItem(value: 'admin_ormawa', child: Text('Admin Ormawa')),
                          DropdownMenuItem(value: 'admin', child: Text('Super Admin')),
                        ],
                        onChanged: (v) => setDialogState(() => role = v!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: namaCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline)),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: usernameCtrl,
                              decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.alternate_email_rounded)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: identitasCtrl,
                              decoration: InputDecoration(
                                labelText: role == 'penyewa' ? 'NPM & Prodi' : 'Nama Organisasi',
                                prefixIcon: const Icon(Icons.numbers_outlined),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(labelText: 'Alamat Email', prefixIcon: Icon(Icons.email_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: noTelpCtrl,
                        decoration: const InputDecoration(labelText: 'No. WhatsApp / Telepon', prefixIcon: Icon(Icons.phone_outlined)),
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
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () async {
                    if (namaCtrl.text.trim().isEmpty || usernameCtrl.text.trim().isEmpty) return;

                    final username = usernameCtrl.text.trim().toLowerCase();
                    final nama = namaCtrl.text.trim();
                    final email = emailCtrl.text.trim().isNotEmpty
                        ? emailCtrl.text.trim().toLowerCase()
                        : '$username@student.upnjatim.ac.id';
                    final telp = noTelpCtrl.text.trim().isNotEmpty
                        ? noTelpCtrl.text.trim()
                        : '081234567890';
                    final identitas = identitasCtrl.text.trim();

                    try {
                      final conn = await Database.getConnection();
                      final insertRes = await conn.execute(
                        "INSERT INTO users (username, password_hash, nama_lengkap, email, no_telepon, role, id_status) "
                        "VALUES (:username, SHA2(CONCAT('sisewa_salt_2026:', '123456'), 256), :nama, :email, :telp, :role, "
                        "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
                        {
                          "username": username,
                          "nama": nama,
                          "email": email,
                          "telp": telp,
                          "role": role,
                        },
                      );
                      final newUserId = insertRes.lastInsertID.toInt();

                      if (role == 'penyewa') {
                        final npmOnly = identitas.split('•').first.trim();
                        await conn.execute(
                          "INSERT INTO peminjam (id_user, npm, kontak, email) "
                          "VALUES (:id_user, :npm, :kontak, :email)",
                          {
                            "id_user": newUserId,
                            "npm": npmOnly.isEmpty ? null : npmOnly,
                            "kontak": telp,
                            "email": email,
                          },
                        );
                      } else if (role == 'admin_ormawa' && identitas.isNotEmpty) {
                        final orgRes = await conn.execute(
                          "SELECT id_organisasi FROM organisasi "
                          "WHERE LOWER(nama_organisasi) LIKE LOWER(:q) OR LOWER(singkatan) LIKE LOWER(:q) LIMIT 1",
                          {"q": "%$identitas%"},
                        );
                        if (orgRes.rows.isNotEmpty) {
                          final orgId = int.tryParse(orgRes.rows.first.colByName('id_organisasi') ?? '0') ?? 0;
                          if (orgId > 0) {
                            await conn.execute(
                              "INSERT INTO user_organisasi (id_user, id_organisasi, jabatan, id_status) "
                              "VALUES (:id_user, :id_org, 'Pengurus', "
                              "(SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = 'aktif' LIMIT 1))",
                              {"id_user": newUserId, "id_org": orgId},
                            );
                          }
                        }
                      }

                      await conn.execute(
                        "INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) "
                        "VALUES (:id_user, 'Tambah Pengguna', 'Pengguna', :desc)",
                        {"id_user": newUserId, "desc": 'Menambahkan akun @$username ($role)'},
                      );

                      if (ctx.mounted) Navigator.pop(ctx);
                      await _loadUsersFromDb();
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('Pengguna $nama berhasil ditambahkan (password default: 123456)!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal menambah pengguna: $e'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan Pengguna'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openEditUserDialog(UserModelItem user) {
    final namaCtrl = TextEditingController(text: user.namaLengkap);
    final emailCtrl = TextEditingController(text: user.email);
    final noTelpCtrl = TextEditingController(text: user.noTelepon);
    final identitasCtrl = TextEditingController(text: user.npmOrOrganisasi);
    String status = user.status;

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
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text('Edit Akun: ${user.username}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: namaCtrl,
                        decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: identitasCtrl,
                        decoration: InputDecoration(
                          labelText: user.role == 'penyewa' ? 'NPM & Prodi' : 'Organisasi',
                          prefixIcon: const Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(labelText: 'Alamat Email', prefixIcon: Icon(Icons.email_outlined)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: noTelpCtrl,
                        decoration: const InputDecoration(labelText: 'No. WhatsApp', prefixIcon: Icon(Icons.phone_outlined)),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(labelText: 'Status Akun', prefixIcon: Icon(Icons.toggle_on_outlined)),
                        items: const [
                          DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
                          DropdownMenuItem(value: 'nonaktif', child: Text('Nonaktif (Dibekukan)')),
                        ],
                        onChanged: (v) => setDialogState(() => status = v!),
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
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: () async {
                    final userId = int.tryParse(user.id) ?? 0;
                    try {
                      final conn = await Database.getConnection();
                      await conn.execute(
                        "UPDATE users SET nama_lengkap = :nama, email = :email, no_telepon = :telp, "
                        "id_status = (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = :status LIMIT 1), "
                        "updated_at = NOW() WHERE id_user = :id",
                        {
                          "nama": namaCtrl.text.trim(),
                          "email": emailCtrl.text.trim(),
                          "telp": noTelpCtrl.text.trim(),
                          "status": status,
                          "id": userId,
                        },
                      );
                      await conn.execute(
                        "INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) "
                        "VALUES (:id_user, 'Edit Pengguna', 'Pengguna', :desc)",
                        {"id_user": userId, "desc": 'Memperbarui data akun @${user.username} (status: $status)'},
                      );

                      if (ctx.mounted) Navigator.pop(ctx);
                      await _loadUsersFromDb();
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(content: Text('Data pengguna berhasil diperbarui!'), backgroundColor: AppColors.success),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text('Gagal mengubah data: $e'), backgroundColor: AppColors.error),
                        );
                      }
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

  void _confirmDeleteUser(UserModelItem user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengguna?'),
        content: Text('Yakin ingin menghapus akun ${user.namaLengkap} (@${user.username})? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              final userId = int.tryParse(user.id) ?? 0;
              try {
                final conn = await Database.getConnection();
                await conn.execute("DELETE FROM users WHERE id_user = :id", {"id": userId});
                if (ctx.mounted) Navigator.pop(ctx);
                await _loadUsersFromDb();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pengguna berhasil dihapus dari database'), backgroundColor: AppColors.error),
                  );
                }
              } catch (e) {
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menghapus pengguna: $e'), backgroundColor: AppColors.error),
                  );
                }
              }
            },
            child: const Text('Hapus Akun'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatMini(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1),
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
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  val,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.3),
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

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredUsers;
    final totalPenyewa = _userList.where((u) => u.role == 'penyewa').length;
    final totalOrmawa = _userList.where((u) => u.role == 'admin_ormawa').length;
    final totalAktif = _userList.where((u) => u.status == 'aktif').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER & TAMBAH BUTTON =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Pengguna',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.6),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Kelola data akun mahasiswa penyewa dan admin ormawa dalam sistem SISEWA.',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _openCreateUserDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Pengguna'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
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

          // ===== STATS CARDS =====
          LayoutBuilder(
            builder: (context, constraints) {
              final cross = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 560 ? 2 : 1);
              return GridView.count(
                crossAxisCount: cross,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 95,
                children: [
                  _buildStatMini('Total Pengguna', '${_userList.length} Akun', Icons.people_outline, AppColors.primary),
                  _buildStatMini('Mahasiswa Penyewa', '$totalPenyewa Akun', Icons.school_outlined, AppColors.info),
                  _buildStatMini('Admin Ormawa', '$totalOrmawa Akun', Icons.admin_panel_settings_outlined, AppColors.warning),
                  _buildStatMini('Akun Aktif', '$totalAktif Akun', Icons.verified_user_outlined, AppColors.success),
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
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Cari nama lengkap, username, NPM, atau email...',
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
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Semua'),
                      _buildFilterChip('Mahasiswa Penyewa'),
                      _buildFilterChip('Admin Ormawa'),
                      _buildFilterChip('Super Admin'),
                      _buildFilterChip('Aktif'),
                      _buildFilterChip('Nonaktif'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ===== LIST PENGGUNA =====
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.person_off_outlined, size: 56, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  const Text('Tidak ada pengguna ditemukan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  const Text('Coba ubah kata kunci pencarian atau filter status.', style: TextStyle(fontSize: 13, color: AppColors.textHint)),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final user = filtered[index];
                return _buildUserCard(user);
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
        selectedColor: AppColors.primary,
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

  Widget _buildUserCard(UserModelItem user) {
    final isPenyewa = user.role == 'penyewa';
    final isAdmin = user.role == 'admin';
    final isAktif = user.status == 'aktif';

    final initials = user.namaLengkap.split(' ').take(2).map((w) => w.isNotEmpty ? w[0] : '').join().toUpperCase();

    final cardBgColor = isAdmin
        ? AppColors.superAdminSurface
        : (isPenyewa ? AppColors.primarySurface : const Color(0xFFFEF3C7));
    final cardFgColor = isAdmin
        ? AppColors.superAdminPrimary
        : (isPenyewa ? AppColors.primary : const Color(0xFFB45309));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar Initial
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: cardBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: cardFgColor,
              ),
            ),
          ),
          const SizedBox(width: 16),

          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.namaLengkap,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isAdmin ? 'Super Admin' : (isPenyewa ? 'Penyewa' : 'Admin Ormawa'),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: cardFgColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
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
                  '@${user.username} • ${user.npmOrOrganisasi}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.email_outlined, size: 13, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text(user.email, style: const TextStyle(fontSize: 11.5, color: AppColors.textHint)),
                    const SizedBox(width: 14),
                    const Icon(Icons.phone_outlined, size: 13, color: AppColors.textHint),
                    const SizedBox(width: 4),
                    Text(user.noTelepon, style: const TextStyle(fontSize: 11.5, color: AppColors.textHint)),
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Row(
            children: [
              IconButton(
                tooltip: 'Reset Password User',
                icon: const Icon(Icons.lock_reset_rounded, size: 20, color: AppColors.info),
                onPressed: () async {
                  final userId = int.tryParse(user.id) ?? 0;
                  try {
                    final conn = await Database.getConnection();
                    await conn.execute(
                      "UPDATE users SET password_hash = SHA2(CONCAT('sisewa_salt_2026:', '123456'), 256), "
                      "updated_at = NOW() WHERE id_user = :id",
                      {"id": userId},
                    );
                    await conn.execute(
                      "INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) "
                      "VALUES (:id, 'Reset Password', 'Pengguna', :desc)",
                      {"id": userId, "desc": 'Reset password @${user.username} menjadi default (123456)'},
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Password untuk @${user.username} berhasil di-reset menjadi 123456!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal reset password: $e'), backgroundColor: AppColors.error),
                      );
                    }
                  }
                },
              ),
              IconButton(
                tooltip: 'Edit Akun',
                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                onPressed: () => _openEditUserDialog(user),
              ),
              IconButton(
                tooltip: isAktif ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                icon: Icon(
                  isAktif ? Icons.toggle_on : Icons.toggle_off_outlined,
                  size: 26,
                  color: isAktif ? AppColors.success : AppColors.textHint,
                ),
                onPressed: () async {
                  final nextStatus = isAktif ? 'nonaktif' : 'aktif';
                  final userId = int.tryParse(user.id) ?? 0;
                  try {
                    final conn = await Database.getConnection();
                    await conn.execute(
                      "UPDATE users SET id_status = (SELECT id_status FROM master_status WHERE grup_status = 'umum' AND kode_status = :status LIMIT 1), "
                      "updated_at = NOW() WHERE id_user = :id",
                      {"status": nextStatus, "id": userId},
                    );
                    await conn.execute(
                      "INSERT INTO log_aktivitas (id_user, aktivitas, modul, deskripsi) "
                      "VALUES (:id, 'Edit Pengguna', 'Pengguna', :desc)",
                      {"id": userId, "desc": 'Mengubah status @${user.username} menjadi $nextStatus'},
                    );
                    await _loadUsersFromDb();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Status @${user.username} diubah menjadi $nextStatus'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal mengubah status: $e'), backgroundColor: AppColors.error),
                      );
                    }
                  }
                },
              ),
              IconButton(
                tooltip: 'Hapus Pengguna',
                icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                onPressed: () => _confirmDeleteUser(user),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
