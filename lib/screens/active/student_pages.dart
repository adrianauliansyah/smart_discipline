part of '../../widgets/main.dart';

class AchievementRecord {
  final String title;
  final String category;
  final String date;
  final String description;
  final IconData icon;

  const AchievementRecord({
    required this.title,
    required this.category,
    required this.date,
    required this.description,
    required this.icon,
  });
}

// DATA PRESTASI CONTOH

const List<AchievementRecord> sampleAchievements = [
  AchievementRecord(
    title: 'Juara 1 Lomba Desain Grafis',
    category: 'Akademik',
    date: '10 November 2026',
    description:
        'Meraih juara pertama dalam kompetisi desain grafis tingkat sekolah.',
    icon: Icons.palette_rounded,
  ),
  AchievementRecord(
    title: 'Siswa Terdisiplin',
    category: 'Kedisiplinan',
    date: '5 November 2026',
    description:
        'Menunjukkan sikap disiplin dan tanggung jawab selama kegiatan pembelajaran.',
    icon: Icons.verified_rounded,
  ),
  AchievementRecord(
    title: 'Aktif dalam Kegiatan Sekolah',
    category: 'Non Akademik',
    date: '1 November 2026',
    description:
        'Berpartisipasi aktif dalam kegiatan dan program sekolah.',
    icon: Icons.groups_rounded,
  ),
];

// ======================================================
// 35. DASHBOARD SISWA
// ======================================================

class StudentHomeScreen extends StatelessWidget {
  final String username;

  const StudentHomeScreen({
    super.key,
    required this.username,
  });

  static const String studentName =
      'Ahmad Rizky Pratama';

  static const String studentClass =
      'XII Multimedia 1';

  String greeting() {
    final hour = DateTime.now().hour;

    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';

    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final studentViolations = sampleRecords
        .where((record) => record.student == studentName)
        .toList();

    final totalPoints = studentViolations.fold<int>(
      0,
      (total, record) => total + record.points,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Dashboard Siswa',
            subtitle: 'Monitoring perkembangan dan kedisiplinan',
          ),

          const SizedBox(height: 22),

          // WELCOME CARD

          DisciplineRoleHero(
            accent: const Color(0xFF286B83),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 29,
                    ),

                    SizedBox(width: 10),

                    Text(
                      'SMART DECIPLANE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Text(
                  '${greeting()}, $username!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Terus tingkatkan kedisiplinan, tanggung jawab, dan prestasimu setiap hari.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 17),

                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const UserAvatar(
                        name: studentName,
                        size: 43,
                      ),

                      const SizedBox(width: 12),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              studentName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              studentClass,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Ringkasan Kedisiplinan',
          ),

          const SizedBox(height: 12),

          DisciplineStatGrid(
            children: [
              const StatCard(
                title: 'Kehadiran',
                value: '95%',
                description: 'Persentase kehadiran',
                icon: Icons.event_available_rounded,
                color: AppColors.green,
              ),

              StatCard(
                title: 'Pelanggaran',
                value: '${studentViolations.length}',
                description: 'Catatan pelanggaran',
                icon: Icons.warning_amber_rounded,
                color: AppColors.red,
              ),

              const StatCard(
                title: 'Prestasi',
                value: '3',
                description: 'Prestasi tercatat',
                icon: Icons.emoji_events_rounded,
                color: AppColors.orange,
              ),

              StatCard(
                title: 'Total Poin',
                value: '$totalPoints',
                description: 'Akumulasi poin contoh',
                icon: Icons.stars_rounded,
                color: AppColors.blue,
              ),
            ],
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Kehadiran Saya',
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: DisciplineSurfaces.card(radius: 20),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Persentase Kehadiran',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        color: AppColors.dark,
                      ),
                    ),

                    Text(
                      '95%',
                      style: TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.w900,
                        fontSize: 21,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: const DisciplineProgress(
                    value: 0.95,
                    minHeight: 10,
                    backgroundColor: AppColors.mintLight,
                    color: AppColors.mintDark,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Tetap pertahankan kehadiran dan datang tepat waktu ke sekolah.',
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

          const SectionTitle(
            title: 'Pelanggaran Terbaru',
          ),

          const SizedBox(height: 12),

          if (studentViolations.isEmpty)
            const EmptyState(
              title: 'Tidak ada pelanggaran',
              description:
                  'Terus pertahankan kedisiplinanmu.',
              icon: Icons.verified_rounded,
            ),

          ...studentViolations.take(2).map(
            (record) => ParentViolationCard(
              record: record,
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Prestasi Terbaru',
          ),

          const SizedBox(height: 12),

          ...sampleAchievements.take(2).map(
            (achievement) => AchievementCard(
              achievement: achievement,
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.mintDark,
                  size: 30,
                ),

                SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesan untuk Siswa',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: AppColors.dark,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Kedisiplinan bukan hanya tentang menaati aturan, tetapi juga membangun tanggung jawab dan kebiasaan baik.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.6,
                          color: AppColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}

// ======================================================
// 36. HALAMAN RIWAYAT SISWA
// ======================================================

class StudentHistoryScreen extends StatefulWidget {
  const StudentHistoryScreen({super.key});

  @override
  State<StudentHistoryScreen> createState() =>
      _StudentHistoryScreenState();
}

class _StudentHistoryScreenState
    extends State<StudentHistoryScreen> {

  String selectedFilter = 'Semua';

  List<ViolationRecord> get studentRecords {
    return sampleRecords
        .where(
          (record) =>
              record.student ==
              StudentHomeScreen.studentName,
        )
        .toList();
  }

  List<ViolationRecord> get filteredRecords {
    if (selectedFilter == 'Semua') {
      return studentRecords;
    }

    return studentRecords
        .where(
          (record) => record.level == selectedFilter,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final records = filteredRecords;

    final totalPoints = studentRecords.fold<int>(
      0,
      (total, record) => total + record.points,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Riwayat Saya',
            subtitle: 'Catatan kedisiplinan pribadi',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: DisciplineSurfaces.hero(radius: 21),
            child: Row(
              children: [
                const Icon(
                  Icons.history_edu_rounded,
                  size: 44,
                  color: Colors.white,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Akumulasi Poin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '$totalPoints Poin',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const SectionTitle(
            title: 'Filter Riwayat',
          ),

          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                'Semua',
                'Ringan',
                'Sedang',
                'Berat',
              ].map((filter) {
                final selected =
                    selectedFilter == filter;

                return Padding(
                  padding: const EdgeInsets.only(right: 9),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: AppColors.mint,
                    backgroundColor: Colors.white,
                    onSelected: (_) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? AppColors.dark
                          : AppColors.muted,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          SectionTitle(
            title: 'Riwayat Pelanggaran',
            actionText: '${records.length} data',
          ),

          const SizedBox(height: 12),

          if (records.isEmpty)
            const EmptyState(
              title: 'Tidak ada catatan',
              description:
                  'Tidak ditemukan pelanggaran pada kategori ini.',
              icon: Icons.check_circle_outline_rounded,
            ),

          ...records.map(
            (record) => ParentViolationCard(
              record: record,
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Evaluasi Diri',
                  style: TextStyle(
                    color: AppColors.dark,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),

                SizedBox(height: 9),

                Text(
                  'Gunakan riwayat ini untuk mengevaluasi perilaku dan meningkatkan kedisiplinan. Jika terdapat catatan yang belum sesuai, silakan komunikasikan dengan guru.',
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
  }
}

// ======================================================
// 37. HALAMAN PRESTASI SISWA
// ======================================================

class StudentAchievementScreen extends StatelessWidget {
  const StudentAchievementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Prestasi Saya',
            subtitle: 'Catatan pencapaian dan penghargaan',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF85470F),
                  Color(0xFFAB641A),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 58,
                ),

                SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Terus Berprestasi!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      SizedBox(height: 6),

                      Text(
                        'Setiap usaha dan pencapaian merupakan langkah menuju masa depan yang lebih baik.',
                        style: TextStyle(
                          color: Colors.white,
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

          const SectionTitle(
            title: 'Ringkasan Prestasi',
          ),

          const SizedBox(height: 12),

          DisciplineStatGrid(
            children: [
              StatCard(
                title: 'Total Prestasi',
                value: '${sampleAchievements.length}',
                description: 'Pencapaian tercatat',
                icon: Icons.emoji_events_rounded,
                color: AppColors.orange,
              ),

              const StatCard(
                title: 'Status',
                value: 'Aktif',
                description: 'Siswa terdaftar',
                icon: Icons.verified_rounded,
                color: AppColors.green,
              ),
            ],
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Daftar Prestasi',
          ),

          const SizedBox(height: 12),

          ...sampleAchievements.map(
            (achievement) => AchievementCard(
              achievement: achievement,
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.stars_rounded,
                  color: AppColors.mintDark,
                  size: 28,
                ),

                SizedBox(width: 12),

                Expanded(
                  child: Text(
                    'Prestasi bukan hanya tentang memenangkan perlombaan, tetapi juga tentang usaha, tanggung jawab, kedisiplinan, dan perkembangan diri.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.dark,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}

// ======================================================
// 38. KARTU PRESTASI
// ======================================================

class AchievementCard extends StatelessWidget {
  final AchievementRecord achievement;

  const AchievementCard({
    super.key,
    required this.achievement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: DisciplineSurfaces.card(radius: 19),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              achievement.icon,
              color: AppColors.orange,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  achievement.category,
                  style: const TextStyle(
                    color: AppColors.mintDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  achievement.description,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  achievement.date,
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
