part of '../../widgets/main.dart';

class ProfileScreen extends StatelessWidget {
  final String role;
  final String username;
  final bool authenticatedSession;

  const ProfileScreen({
    super.key,
    required this.role,
    required this.username,
    this.authenticatedSession = false,
  });

  String get roleDescription {
    switch (role) {
      case 'Guru':
        return 'Pengelola monitoring siswa';
      case 'Orang Tua':
        return 'Pemantau perkembangan anak';
      case 'Siswa':
        return 'Pengguna monitoring pribadi';
      case 'Admin':
        return 'Administrator sistem sekolah';
      default:
        return 'Pengguna Smart Deciplane';
    }
  }

  IconData get roleIcon {
    switch (role) {
      case 'Guru':
        return Icons.co_present_rounded;
      case 'Orang Tua':
        return Icons.family_restroom_rounded;
      case 'Siswa':
        return Icons.school_rounded;
      case 'Admin':
        return Icons.admin_panel_settings_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  // ====================================================
  // LOGOUT
  // ====================================================

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text(
            'Keluar dari Aplikasi?',
            style: TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),

          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun Smart Deciplane?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;
    final navigator = Navigator.of(context);
    if (authenticatedSession) {
      try {
        await DisciplineAuth.logout();
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DisciplineAuth.message(error))),
        );
        return;
      }
    }
    if (!navigator.mounted) return;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Profil Saya',
            subtitle: 'Informasi akun Smart Deciplane',
          ),

          const SizedBox(height: 25),

          // PROFILE HEADER

          Container(
            padding: const EdgeInsets.all(22),
            decoration: DisciplineSurfaces.hero(radius: 23),
            child: Column(
              children: [
                UserAvatar(
                  name: username,
                  size: 85,
                ),

                const SizedBox(height: 15),

                Text(
                  username,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  role,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  roleDescription,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Smart Deciplane Account',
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

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Informasi Akun',
          ),

          const SizedBox(height: 12),

          ProfileMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Nama Pengguna',
            subtitle: username,
          ),

          ProfileMenuItem(
            icon: roleIcon,
            title: 'Hak Akses',
            subtitle: role,
          ),

          ProfileMenuItem(
            icon: Icons.verified_user_outlined,
            title: 'Status Akun',
            subtitle: authenticatedSession ? 'Akun Firebase' : 'Mode demonstrasi',
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Pengaturan',
          ),

          const SizedBox(height: 12),

          ProfileMenuItem(
            icon: Icons.info_outline_rounded,
            title: 'Tentang Aplikasi',
            subtitle: 'Smart Deciplane',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Smart Deciplane',
                applicationVersion: '1.0.0',
                applicationLegalese:
                    'Student Discipline Monitoring System',
                children: const [
                  Text(
                    'Aplikasi monitoring kehadiran, kedisiplinan, dan perkembangan siswa.',
                  ),
                ],
              );
            },
          ),

          ProfileMenuItem(
            icon: Icons.help_outline_rounded,
            title: 'Bantuan',
            subtitle: 'Informasi penggunaan aplikasi',
            onTap: () {
              showDialog(
                context: context,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text('Pusat Bantuan'),
                    content: const Text(
                      'Untuk bantuan penggunaan Smart Deciplane, hubungi administrator sekolah.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        child: const Text('Mengerti'),
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(height: 25),

          // LOGOUT BUTTON

          SizedBox(
            height: 53,
            child: ElevatedButton.icon(
              onPressed: () => logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFEEEE),
                foregroundColor: AppColors.red,
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Logout',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'SMART DECIPLANE © 2026',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.muted,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ======================================================
// 40. WIDGET MENU PROFIL
// ======================================================

class ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: DisciplineSurfaces.card(radius: 17),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: AppColors.mintLight,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: AppColors.mintDark,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.muted,
              ),
          ],
        ),
      ),
    );
  }
}
