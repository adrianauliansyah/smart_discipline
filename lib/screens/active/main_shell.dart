part of '../../widgets/main.dart';

class MainShell extends StatefulWidget {
  final String role;
  final String username;

  const MainShell({
    super.key,
    required this.role,
    required this.username,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  late List<Widget> pages;
  late List<NavigationDestination> destinations;

  @override
  void initState() {
    super.initState();
    setupNavigation();
  }

  // ====================================================
  // PENGATURAN NAVIGASI BERDASARKAN ROLE
  // ====================================================

  void setupNavigation() {
    switch (widget.role) {
      case 'Guru':
        pages = [
          TeacherHomeScreen(username: widget.username),
          TeacherStudentsScreen(),
          TeacherViolationScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
          ),
        ];

        destinations = const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Siswa',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning_rounded),
            label: 'Pelanggaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ];
        break;

      case 'Orang Tua':
        pages = [
          ParentHomeScreen(username: widget.username),
          ParentProgressScreen(),
          ParentHistoryScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
          ),
        ];

        destinations = const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Perkembangan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ];
        break;

      case 'Siswa':
        pages = [
          StudentHomeScreen(username: widget.username),
          StudentHistoryScreen(),
          StudentAchievementScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
          ),
        ];

        destinations = const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Prestasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ];
        break;

      case 'Admin':
        pages = [
          AdminHomeScreen(username: widget.username),
          AdminUsersScreen(),
          AdminStudentsScreen(),
          AdminReportsScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
          ),
        ];

        destinations = const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.manage_accounts_outlined),
            selectedIcon: Icon(Icons.manage_accounts),
            label: 'Pengguna',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Siswa',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ];
        break;

      default:
        pages = [
          StudentHomeScreen(username: widget.username),
          StudentHistoryScreen(),
          StudentAchievementScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
          ),
        ];

        destinations = const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Prestasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ];
    }
  }

  // ====================================================
  // MEMBANGUN TAMPILAN UTAMA
  // ====================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, bounds) {
      final desktop = bounds.maxWidth >= 900;
      void select(int index) {
        if (index != selectedIndex) {
          setState(() { selectedIndex = index; });
        }
      }
      return Scaffold(
        body: Row(
          children: [
            if (desktop)
              DisciplineSidebar(
                destinations: destinations, selectedIndex: selectedIndex,
                onSelected: select, role: widget.role, username: widget.username,
              ),
            Expanded(
              key: const ValueKey('active-content'),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: SizedBox.expand(
                    child: IndexedStack(
                      index: selectedIndex,
                      children: [
                        for (var i = 0; i < pages.length; i++)
                          DisciplineReveal(key: ValueKey(i), visible: i == selectedIndex,
                            child: TickerMode(enabled: i == selectedIndex, child: pages[i])),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: desktop ? null : DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
            boxShadow: [BoxShadow(color: Color(0x0D132E30), blurRadius: 18, offset: Offset(0, -4))],
          ),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: select,
            destinations: destinations,
          ),
        ),
      );
    });
  }
}
