part of '../../widgets/main.dart';

class MainShell extends StatefulWidget {
  final String role;
  final String username;
  final bool authenticatedSession;

  const MainShell({
    super.key,
    required this.role,
    required this.username,
    this.authenticatedSession = false,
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
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username)
          else TeacherHomeScreen(username: widget.username),
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username, editor: true)
          else TeacherStudentsScreen(),
          if (widget.authenticatedSession)
            SchoolViolationPage(role: widget.role, username: widget.username)
          else TeacherViolationScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
            authenticatedSession: widget.authenticatedSession,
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
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username)
          else ParentHomeScreen(username: widget.username),
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username, editor: true)
          else ParentProgressScreen(),
          if (widget.authenticatedSession)
            SchoolViolationPage(role: widget.role, username: widget.username)
          else ParentHistoryScreen(),
          if (widget.authenticatedSession) const SchoolParentNotificationsPage(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
            authenticatedSession: widget.authenticatedSession,
          ),
        ];

        destinations = [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Perkembangan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          if (widget.authenticatedSession) const NavigationDestination(
            icon: Icon(Icons.notifications_none),
            selectedIcon: Icon(Icons.notifications),
            label: 'Notifikasi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ];
        break;

      case 'Siswa':
        pages = [
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username)
          else StudentHomeScreen(username: widget.username),
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username, editor: true)
          else StudentHistoryScreen(),
          if (widget.authenticatedSession)
            const SchoolAchievementPage()
          else StudentAchievementScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
            authenticatedSession: widget.authenticatedSession,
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
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username)
          else
            AdminHomeScreen(username: widget.username),
          UserManagementPage(enabled: widget.authenticatedSession),
          if (widget.authenticatedSession)
            const SchoolDataPage()
          else
            AdminStudentsScreen(),
          if (widget.authenticatedSession)
            SchoolViolationPage(role: widget.role, username: widget.username)
          else AdminReportsScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
            authenticatedSession: widget.authenticatedSession,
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
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username)
          else StudentHomeScreen(username: widget.username),
          if (widget.authenticatedSession)
            SchoolAttendancePage(role: widget.role, username: widget.username, editor: true)
          else StudentHistoryScreen(),
          if (widget.authenticatedSession)
            const SchoolAchievementPage()
          else StudentAchievementScreen(),
          ProfileScreen(
            role: widget.role,
            username: widget.username,
            authenticatedSession: widget.authenticatedSession,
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
