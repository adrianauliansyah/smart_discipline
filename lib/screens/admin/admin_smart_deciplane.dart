import 'package:flutter/material.dart';
import 'package:smart_discipline/shared/smart_deciplane_shared.dart';
import 'package:smart_discipline/ui/discipline_surfaces.dart';
import 'package:smart_discipline/ui/discipline_layout.dart';
import 'package:smart_discipline/ui/discipline_motion.dart';

// ======================================================
// 26. DATA DEMONSTRASI ADMIN (SHARED)
// ======================================================

class AdminDemoStore {
  static final ValueNotifier<List<AdminPerson>> users =
      ValueNotifier<List<AdminPerson>>([
    const AdminPerson(
      name: 'Budi Santoso',
      id: 'USR001',
      role: 'Guru',
      detail: 'budi@email.com',
    ),
    const AdminPerson(
      name: 'Siti Aminah',
      id: 'USR002',
      role: 'Guru',
      detail: 'siti@email.com',
    ),
    const AdminPerson(
      name: 'Ahmad Rizky Pratama',
      id: 'USR003',
      role: 'Siswa',
      detail: 'ahmad@email.com',
    ),
    const AdminPerson(
      name: 'Dimas Saputra',
      id: 'USR004',
      role: 'Siswa',
      detail: 'dimas@email.com',
    ),
    const AdminPerson(
      name: 'Orang Tua Ahmad',
      id: 'USR005',
      role: 'Orang Tua',
      detail: 'ortu.ahmad@email.com',
    ),
    const AdminPerson(
      name: 'Administrator',
      id: 'USR006',
      role: 'Admin',
      detail: 'admin@email.com',
    ),
  ]);

  static final ValueNotifier<List<StudentInfo>> students =
      ValueNotifier<List<StudentInfo>>(
    List<StudentInfo>.of(sampleStudents),
  );

  static final ValueNotifier<List<ViolationRecord>> violations =
      ValueNotifier<List<ViolationRecord>>(
    List<ViolationRecord>.of(sampleRecords),
  );
}

// ======================================================
// 27. DASHBOARD ADMIN
// ======================================================

class AdminHomeScreen extends StatelessWidget {
  final String username;

  const AdminHomeScreen({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<StudentInfo>>(
      valueListenable: AdminDemoStore.students,
      builder: (context, students, _) {
        return ValueListenableBuilder<List<AdminPerson>>(
          valueListenable: AdminDemoStore.users,
          builder: (context, users, _) {
            return ValueListenableBuilder<List<ViolationRecord>>(
              valueListenable: AdminDemoStore.violations,
              builder: (context, violations, _) {
                final teacherCount =
                    users.where((user) => user.role == 'Guru').length;
                final parentCount =
                    users.where((user) => user.role == 'Orang Tua').length;
                final totalPoints = violations.fold<int>(
                  0,
                  (sum, record) => sum + record.points,
                );

                return SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const AppHeader(
                        title: 'Dashboard Admin',
                        subtitle: 'Pusat pengelolaan Smart Deciplane',
                      ),
                      const SizedBox(height: 22),

                      // KARTU SELAMAT DATANG
                      DisciplineRoleHero(
                        accent: const Color(0xFF355D80),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ADMINISTRATOR',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      letterSpacing: 1.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Selamat Datang, $username!',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Kelola akun, data siswa, dan laporan monitoring sekolah melalui Smart Deciplane.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      height: 1.6,
                                    ),
                                  ),
                                  const SizedBox(height: 13),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.20),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Administrator Sekolah',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 64,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),
                      const SectionTitle(title: 'Statistik Sekolah'),
                      const SizedBox(height: 12),

                      DisciplineStatGrid(
                        children: [
                          StatCard(
                            title: 'Total Siswa',
                            value: '${students.length}',
                            description: 'Data siswa terdaftar',
                            icon: Icons.school_rounded,
                            color: AppColors.blue,
                          ),
                          StatCard(
                            title: 'Total Guru',
                            value: '$teacherCount',
                            description: 'Akun guru',
                            icon: Icons.co_present_rounded,
                            color: AppColors.green,
                          ),
                          StatCard(
                            title: 'Orang Tua',
                            value: '$parentCount',
                            description: 'Akun orang tua',
                            icon: Icons.family_restroom_rounded,
                            color: AppColors.orange,
                          ),
                          StatCard(
                            title: 'Pelanggaran',
                            value: '${violations.length}',
                            description: 'Catatan demonstrasi',
                            icon: Icons.warning_rounded,
                            color: AppColors.red,
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),
                      const SectionTitle(title: 'Ringkasan Kehadiran'),
                      const SizedBox(height: 12),

                      // DATA KEHADIRAN INI MASIH CONTOH
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: DisciplineSurfaces.card(radius: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Kehadiran Hari Ini',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.dark,
                                  ),
                                ),
                                Text(
                                  '93,3%',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: const DisciplineProgress(
                                value: 0.933,
                                minHeight: 11,
                                backgroundColor: AppColors.mintLight,
                                color: AppColors.mintDark,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Wrap(
                              spacing: 14,
                              runSpacing: 8,
                              children: [
                                Text(
                                  '112 Hadir',
                                  style: TextStyle(
                                    color: AppColors.green,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '5 Terlambat',
                                  style: TextStyle(
                                    color: AppColors.orange,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '3 Tidak Hadir',
                                  style: TextStyle(
                                    color: AppColors.red,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Angka kehadiran di atas masih berupa data contoh, belum terhubung ke data absensi.',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 10,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),
                      SectionTitle(
                        title: 'Aktivitas Pelanggaran Terbaru',
                        actionText: '${violations.length} catatan',
                      ),
                      const SizedBox(height: 12),

                      if (violations.isEmpty)
                        const EmptyState(
                          title: 'Belum ada aktivitas',
                          description:
                              'Catatan pelanggaran yang ditambahkan akan tampil di sini.',
                          icon: Icons.history_rounded,
                        )
                      else
                        ...violations.take(3).map(
                          (record) => AdminActivityItem(
                            title: record.title,
                            description:
                                '${record.student} • ${record.level} • ${record.points} poin',
                            time: record.date,
                            icon: Icons.warning_amber_rounded,
                            color: record.level == 'Berat'
                                ? AppColors.red
                                : record.level == 'Sedang'
                                    ? AppColors.orange
                                    : AppColors.blue,
                          ),
                        ),

                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: AppColors.mintLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.security_rounded,
                              color: AppColors.mintDark,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Informasi Administrator',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Periksa data pengguna dan siswa secara berkala. Pastikan setiap perubahan data sudah benar.',
                                    style: TextStyle(
                                      color: AppColors.dark,
                                      fontSize: 11,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      Text(
                        'Total poin pelanggaran tercatat: $totalPoints',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// ======================================================
// 28. WIDGET AKTIVITAS ADMIN
// ======================================================

class AdminActivityItem extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final IconData icon;
  final Color color;

  const AdminActivityItem({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: DisciplineSurfaces.card(radius: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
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

// ======================================================
// 29. MANAJEMEN PENGGUNA ADMIN
// ======================================================

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedRole = 'Semua';

  static const List<String> roles = [
    'Admin',
    'Guru',
    'Siswa',
    'Orang Tua',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<AdminPerson?> _showUserDialog({
    AdminPerson? existing,
  }) async {
    final nameController = TextEditingController(
      text: existing?.name ?? '',
    );
    final emailController = TextEditingController(
      text: existing?.detail ?? '',
    );
    final formKey = GlobalKey<FormState>();
    String selectedUserRole = existing?.role ?? 'Guru';

    try {
      return await showDialog<AdminPerson>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                title: Text(
                  existing == null ? 'Tambah Pengguna' : 'Edit Pengguna',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama wajib diisi.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            final email = (value ?? '').trim();
                            final validEmail = RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(email);
                            if (!validEmail) {
                              return 'Masukkan email yang valid.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 13),
                        DropdownButtonFormField<String>(
                          initialValue: selectedUserRole,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Role Pengguna',
                          ),
                          items: roles.map((role) {
                            return DropdownMenuItem<String>(
                              value: role,
                              child: Text(role),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedUserRole = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      final newUser = AdminPerson(
                        name: nameController.text.trim(),
                        id: existing?.id ??
                            'USR${DateTime.now().microsecondsSinceEpoch}',
                        role: selectedUserRole,
                        detail: emailController.text.trim(),
                      );

                      Navigator.pop(dialogContext, newUser);
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      emailController.dispose();
    }
  }

  Future<void> _addOrEditUser({
    AdminPerson? existing,
  }) async {
    final result = await _showUserDialog(existing: existing);

    if (!mounted || result == null) {
      return;
    }

    final currentUsers = List<AdminPerson>.of(
      AdminDemoStore.users.value,
    );

    final duplicateEmail = currentUsers.any(
      (user) =>
          user.detail.toLowerCase() == result.detail.toLowerCase() &&
          user.id != result.id,
    );

    if (duplicateEmail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email sudah digunakan oleh pengguna lain.'),
        ),
      );
      return;
    }

    if (existing == null) {
      currentUsers.insert(0, result);
    } else {
      final index = currentUsers.indexWhere(
        (user) => user.id == existing.id,
      );

      if (index == -1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data pengguna tidak ditemukan.'),
          ),
        );
        return;
      }

      currentUsers[index] = result;
    }

    AdminDemoStore.users.value = currentUsers;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? 'Pengguna berhasil ditambahkan.'
              : 'Data pengguna berhasil diperbarui.',
        ),
      ),
    );
  }

  Future<void> _deleteUser(AdminPerson user) async {
    final allUsers = AdminDemoStore.users.value;
    final adminCount =
        allUsers.where((item) => item.role == 'Admin').length;

    if (user.role == 'Admin' && adminCount <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal harus ada satu akun Admin.'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Hapus Pengguna?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Text(
            'Akun ${user.name} akan dihapus dari daftar demonstrasi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    AdminDemoStore.users.value = allUsers
        .where((item) => item.id != user.id)
        .toList();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengguna berhasil dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AdminPerson>>(
      valueListenable: AdminDemoStore.users,
      builder: (context, users, _) {
        final query = searchController.text.trim().toLowerCase();

        final filteredUsers = users.where((user) {
          final matchesRole =
              selectedRole == 'Semua' || user.role == selectedRole;
          final matchesQuery = user.name.toLowerCase().contains(query) ||
              user.id.toLowerCase().contains(query) ||
              user.detail.toLowerCase().contains(query);

          return matchesRole && matchesQuery;
        }).toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const AppHeader(
                title: 'Manajemen Pengguna',
                subtitle: 'Kelola akun admin, guru, siswa, dan orang tua',
              ),
              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: DisciplineSurfaces.hero(radius: 20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.manage_accounts_rounded,
                      size: 45,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Pengguna',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${users.length} Akun',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 23,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _addOrEditUser(),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Tambah Pengguna'),
                ),
              ),

              const SizedBox(height: 18),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Cari nama, ID, atau email...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),

              const SizedBox(height: 18),
              const SectionTitle(title: 'Filter Role'),
              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Semua', ...roles].map((role) {
                    final selected = selectedRole == role;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(role),
                        selected: selected,
                        selectedColor: AppColors.mint,
                        backgroundColor: Colors.white,
                        onSelected: (_) {
                          setState(() {
                            selectedRole = role;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 18),
              SectionTitle(
                title: 'Daftar Pengguna',
                actionText: '${filteredUsers.length} akun',
              ),
              const SizedBox(height: 10),

              if (filteredUsers.isEmpty)
                const EmptyState(
                  title: 'Pengguna tidak ditemukan',
                  description: 'Ubah kata kunci atau filter role.',
                )
              else
                ...filteredUsers.map(
                  (user) => AdminUserCard(
                    user: user,
                    onEdit: () => _addOrEditUser(existing: user),
                    onDelete: () => _deleteUser(user),
                  ),
                ),

              const SizedBox(height: 25),
              const Text(
                'Catatan: perubahan pada halaman ini masih tersimpan sementara selama aplikasi berjalan, belum ke Firebase.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================
// 30. KARTU PENGGUNA ADMIN
// ======================================================

class AdminUserCard extends StatelessWidget {
  final AdminPerson user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminUserCard({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onDelete,
  });

  Color get roleColor {
    switch (user.role) {
      case 'Admin':
        return AppColors.blue;
      case 'Guru':
        return AppColors.green;
      case 'Orang Tua':
        return AppColors.orange;
      default:
        return AppColors.mintDark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: DisciplineSurfaces.card(radius: 19),
      child: Row(
        children: [
          UserAvatar(name: user.name, size: 46),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  user.detail,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.role,
                    style: TextStyle(
                      color: roleColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi pengguna',
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              } else if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 9),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: AppColors.red),
                    SizedBox(width: 9),
                    Text('Hapus'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================
// 31. MANAJEMEN DATA SISWA ADMIN
// ======================================================

class AdminStudentsScreen extends StatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  State<AdminStudentsScreen> createState() =>
      _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<StudentInfo?> _showStudentDialog({
    StudentInfo? existing,
  }) async {
    final nameController = TextEditingController(
      text: existing?.name ?? '',
    );
    final nisController = TextEditingController(
      text: existing?.nis ?? '',
    );
    final classController = TextEditingController(
      text: existing?.studentClass ?? '',
    );
    final scoreController = TextEditingController(
      text: existing?.score.toString() ?? '80',
    );
    final formKey = GlobalKey<FormState>();

    try {
      return await showDialog<StudentInfo>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: Text(
              existing == null ? 'Tambah Data Siswa' : 'Edit Data Siswa',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama Siswa',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama siswa wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nisController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'NIS',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'NIS wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: classController,
                      decoration: const InputDecoration(
                        labelText: 'Kelas',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Kelas wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: scoreController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Skor (0-100)',
                        prefixIcon: Icon(Icons.stars_outlined),
                      ),
                      validator: (value) {
                        final score = int.tryParse(
                          (value ?? '').trim(),
                        );
                        if (score == null || score < 0 || score > 100) {
                          return 'Skor harus berupa angka 0 sampai 100.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) {
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    StudentInfo(
                      name: nameController.text.trim(),
                      nis: nisController.text.trim(),
                      studentClass: classController.text.trim(),
                      score: int.parse(scoreController.text.trim()),
                    ),
                  );
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    } finally {
      nameController.dispose();
      nisController.dispose();
      classController.dispose();
      scoreController.dispose();
    }
  }

  Future<void> _addOrEditStudent({
    StudentInfo? existing,
  }) async {
    final result = await _showStudentDialog(existing: existing);

    if (!mounted || result == null) {
      return;
    }

    final currentStudents = List<StudentInfo>.of(
      AdminDemoStore.students.value,
    );

    final duplicateNis = currentStudents.any(
      (student) =>
          student.nis == result.nis &&
          student.nis != existing?.nis,
    );

    if (duplicateNis) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('NIS sudah digunakan oleh siswa lain.'),
        ),
      );
      return;
    }

    if (existing == null) {
      currentStudents.insert(0, result);
    } else {
      final index = currentStudents.indexWhere(
        (student) => student.nis == existing.nis,
      );

      if (index == -1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data siswa tidak ditemukan.'),
          ),
        );
        return;
      }

      currentStudents[index] = result;
    }

    AdminDemoStore.students.value = currentStudents;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? 'Data siswa berhasil ditambahkan.'
              : 'Data siswa berhasil diperbarui.',
        ),
      ),
    );
  }

  Future<void> _deleteStudent(StudentInfo student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Hapus Data Siswa?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: Text(
            'Data ${student.name} akan dihapus dari daftar siswa demonstrasi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    AdminDemoStore.students.value = AdminDemoStore.students.value
        .where((item) => item.nis != student.nis)
        .toList();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data siswa berhasil dihapus.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<StudentInfo>>(
      valueListenable: AdminDemoStore.students,
      builder: (context, students, _) {
        final query = searchController.text.trim().toLowerCase();

        final filteredStudents = students.where((student) {
          return student.name.toLowerCase().contains(query) ||
              student.nis.toLowerCase().contains(query) ||
              student.studentClass.toLowerCase().contains(query);
        }).toList();

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const AppHeader(
                title: 'Data Siswa',
                subtitle: 'Pengelolaan seluruh data siswa',
              ),
              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: DisciplineSurfaces.hero(radius: 20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 45,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Siswa',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${students.length} Siswa',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _addOrEditStudent(),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Tambah Siswa'),
                ),
              ),

              const SizedBox(height: 18),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Cari nama, NIS, atau kelas...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),

              const SizedBox(height: 20),
              SectionTitle(
                title: 'Daftar Siswa',
                actionText: '${filteredStudents.length} data',
              ),
              const SizedBox(height: 12),

              if (filteredStudents.isEmpty)
                const EmptyState(
                  title: 'Data tidak ditemukan',
                  description: 'Coba kata kunci pencarian lainnya.',
                )
              else
                ...filteredStudents.map(
                  (student) => AdminStudentCard(
                    student: student,
                    onEdit: () => _addOrEditStudent(existing: student),
                    onDelete: () => _deleteStudent(student),
                  ),
                ),

              const SizedBox(height: 25),
              const Text(
                'Catatan: data siswa pada versi ini tersimpan sementara di memori aplikasi dan belum disimpan ke database.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ======================================================
// 32. KARTU DATA SISWA ADMIN
// ======================================================

class AdminStudentCard extends StatelessWidget {
  final StudentInfo student;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminStudentCard({
    super.key,
    required this.student,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: DisciplineSurfaces.card(radius: 19),
      child: Row(
        children: [
          UserAvatar(name: student.name, size: 47),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'NIS: ${student.nis}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  student.studentClass,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Skor: ${student.score}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.green,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi siswa',
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              } else if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: AppColors.red),
                    SizedBox(width: 8),
                    Text('Hapus'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ======================================================
// 33. LAPORAN MONITORING ADMIN
// ======================================================

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<StudentInfo>>(
      valueListenable: AdminDemoStore.students,
      builder: (context, students, _) {
        return ValueListenableBuilder<List<ViolationRecord>>(
          valueListenable: AdminDemoStore.violations,
          builder: (context, records, _) {
            final totalPoints = records.fold<int>(
              0,
              (sum, record) => sum + record.points,
            );

            final ringan =
                records.where((record) => record.level == 'Ringan').length;
            final sedang =
                records.where((record) => record.level == 'Sedang').length;
            final berat =
                records.where((record) => record.level == 'Berat').length;

            return SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const AppHeader(
                    title: 'Laporan Monitoring',
                    subtitle: 'Rekap aktivitas dan kedisiplinan siswa',
                  ),
                  const SizedBox(height: 22),

                  Container(
                    padding: const EdgeInsets.all(19),
                    decoration: DisciplineSurfaces.hero(radius: 22),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.assessment_rounded,
                          size: 42,
                          color: Colors.white,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Laporan Smart Deciplane',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Ringkasan data monitoring dan kedisiplinan siswa.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),
                  const SectionTitle(title: 'Ringkasan Laporan'),
                  const SizedBox(height: 12),

                  DisciplineStatGrid(
                        children: [
                      StatCard(
                        title: 'Total Siswa',
                        value: '${students.length}',
                        description: 'Data terdaftar',
                        icon: Icons.groups_rounded,
                        color: AppColors.blue,
                      ),
                      StatCard(
                        title: 'Pelanggaran',
                        value: '${records.length}',
                        description: 'Jumlah catatan',
                        icon: Icons.warning_rounded,
                        color: AppColors.red,
                      ),
                      StatCard(
                        title: 'Total Poin',
                        value: '$totalPoints',
                        description: 'Akumulasi poin',
                        icon: Icons.stars_rounded,
                        color: AppColors.orange,
                      ),
                      const StatCard(
                        title: 'Kehadiran',
                        value: '93,3%',
                        description: 'Angka contoh',
                        icon: Icons.event_available_rounded,
                        color: AppColors.green,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                  const SectionTitle(title: 'Kategori Pelanggaran'),
                  const SizedBox(height: 12),

                  AdminReportBar(
                    title: 'Ringan',
                    count: ringan,
                    total: records.length,
                    color: AppColors.blue,
                  ),
                  AdminReportBar(
                    title: 'Sedang',
                    count: sedang,
                    total: records.length,
                    color: AppColors.orange,
                  ),
                  AdminReportBar(
                    title: 'Berat',
                    count: berat,
                    total: records.length,
                    color: AppColors.red,
                  ),

                  const SizedBox(height: 25),
                  SectionTitle(
                    title: 'Detail Pelanggaran',
                    actionText: '${records.length} catatan',
                  ),
                  const SizedBox(height: 12),

                  if (records.isEmpty)
                    const EmptyState(
                      title: 'Belum ada pelanggaran',
                      description:
                          'Catatan pelanggaran yang tersimpan akan tampil di sini.',
                      icon: Icons.check_circle_outline_rounded,
                    )
                  else
                    ...records.map(
                      (record) => TeacherViolationItem(
                        record: record,
                      ),
                    ),

                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: AppColors.mintLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Catatan Laporan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppColors.dark,
                          ),
                        ),
                        SizedBox(height: 9),
                        Text(
                          'Laporan mengikuti data demonstrasi yang ada di aplikasi. Data kehadiran masih berupa contoh dan belum terhubung dengan pencatatan absensi.',
                          style: TextStyle(
                            color: AppColors.dark,
                            fontSize: 11,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ======================================================
// 34. GRAFIK SEDERHANA LAPORAN ADMIN
// ======================================================

class AdminReportBar extends StatelessWidget {
  final String title;
  final int count;
  final int total;
  final Color color;

  const AdminReportBar({
    super.key,
    required this.title,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double percentage = total <= 0
        ? 0.0
        : (count / total).clamp(0.0, 1.0).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: DisciplineSurfaces.card(radius: 18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pelanggaran $title',
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '$count Data',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: DisciplineProgress(
              value: percentage,
              minHeight: 9,
              color: color,
              backgroundColor: AppColors.mintLight,
            ),
          ),
        ],
      ),
    );
  }
}
