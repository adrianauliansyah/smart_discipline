part of '../../widgets/main.dart';

class ParentHomeScreen extends StatelessWidget {
  final String username;

  const ParentHomeScreen({
    super.key,
    required this.username,
  });

  static const String childName = 'Ahmad Rizky Pratama';
  static const String childClass = 'XII Multimedia 1';

  List<ViolationRecord> get childRecords {
    return sampleRecords
        .where((record) => record.student == childName)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final records = childRecords;
    final totalPoints = records.fold<int>(
      0,
      (total, record) => total + record.points,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Dashboard Orang Tua',
            subtitle: 'Pantau perkembangan putra-putri Anda',
          ),

          const SizedBox(height: 22),

          // WELCOME CARD

          DisciplineRoleHero(
            accent: const Color(0xFF287A63),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.family_restroom_rounded,
                      color: Colors.white,
                      size: 30,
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
                  'Selamat Datang, $username!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Pantau kehadiran, kedisiplinan, dan perkembangan anak Anda secara berkala.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Monitoring Orang Tua',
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
            title: 'Informasi Anak',
          ),

          const SizedBox(height: 12),

          // CHILD PROFILE

          Container(
            padding: const EdgeInsets.all(17),
            decoration: DisciplineSurfaces.card(radius: 22),
            child: Column(
              children: [
                Row(
                  children: [
                    const UserAvatar(
                      name: childName,
                      size: 62,
                    ),

                    const SizedBox(width: 13),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            childName,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              color: AppColors.dark,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            'Siswa aktif',
                            style: TextStyle(
                              color: AppColors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          SizedBox(height: 4),

                          Text(
                            childClass,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.green,
                      size: 23,
                    ),
                  ],
                ),

                const SizedBox(height: 17),

                const Divider(
                  color: AppColors.border,
                ),

                const SizedBox(height: 10),

                const ParentInfoRow(
                  icon: Icons.badge_outlined,
                  label: 'NIS',
                  value: '2024001',
                ),

                const SizedBox(height: 13),

                const ParentInfoRow(
                  icon: Icons.school_outlined,
                  label: 'Kelas',
                  value: childClass,
                ),

                const SizedBox(height: 13),

                const ParentInfoRow(
                  icon: Icons.account_balance_outlined,
                  label: 'Status',
                  value: 'Aktif',
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Ringkasan Perkembangan',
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

              const StatCard(
                title: 'Prestasi',
                value: '8',
                description: 'Catatan prestasi',
                icon: Icons.emoji_events_rounded,
                color: AppColors.orange,
              ),

              const StatCard(
                title: 'Pelanggaran',
                value: '2',
                description: 'Catatan pelanggaran',
                icon: Icons.warning_amber_rounded,
                color: AppColors.red,
              ),

              StatCard(
                title: 'Poin',
                value: '$totalPoints',
                description: 'Akumulasi poin contoh',
                icon: Icons.stars_rounded,
                color: AppColors.blue,
              ),
            ],
          ),

          const SizedBox(height: 25),

          // ATTENDANCE

          const SectionTitle(
            title: 'Monitoring Kehadiran',
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: DisciplineSurfaces.card(radius: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kehadiran Anak',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.dark,
                      ),
                    ),

                    Text(
                      '95%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: const DisciplineProgress(
                    value: 0.95,
                    minHeight: 12,
                    backgroundColor: AppColors.mintLight,
                    color: AppColors.mintDark,
                  ),
                ),

                const SizedBox(height: 15),

                const Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hadir: 95 hari',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    Text(
                      'Tidak hadir: 5 hari',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.red,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Catatan Guru',
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      color: AppColors.mintDark,
                    ),

                    SizedBox(width: 9),

                    Text(
                      'Evaluasi Perkembangan',
                      style: TextStyle(
                        color: AppColors.dark,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                Text(
                  'Ananda menunjukkan perkembangan yang cukup baik. Diharapkan dapat meningkatkan ketepatan waktu hadir dan lebih konsisten dalam menyelesaikan tugas sekolah.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.7,
                    color: AppColors.dark,
                  ),
                ),

                SizedBox(height: 12),

                Text(
                  'Catatan Guru Wali Kelas',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.mintDark,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Riwayat Terbaru',
          ),

          const SizedBox(height: 12),

          if (records.isEmpty)
            const EmptyState(
              title: 'Belum ada catatan',
              description: 'Belum ada riwayat pelanggaran anak.',
            ),

          ...records.take(3).map(
            (record) => ParentViolationCard(
              record: record,
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}

// ======================================================
// 20. WIDGET INFORMASI ANAK
// ======================================================

class ParentInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ParentInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: AppColors.mintDark,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.muted,
            ),
          ),
        ),

        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.dark,
          ),
        ),
      ],
    );
  }
}

// ======================================================
// 21. KARTU RIWAYAT PELANGGARAN ORANG TUA
// ======================================================

class ParentViolationCard extends StatelessWidget {
  final ViolationRecord record;

  const ParentViolationCard({
    super.key,
    required this.record,
  });

  Color get levelColor {
    if (record.level == 'Berat') {
      return AppColors.red;
    }

    if (record.level == 'Sedang') {
      return AppColors.orange;
    }

    return AppColors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: DisciplineSurfaces.card(radius: 19),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: levelColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.assignment_late_outlined,
              color: levelColor,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: const TextStyle(
                    color: AppColors.dark,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  record.note,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  record.date,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 7),

          Column(
            children: [
              Text(
                '${record.points}',
                style: TextStyle(
                  color: levelColor,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const Text(
                'Poin',
                style: TextStyle(
                  fontSize: 9,
                  color: AppColors.muted,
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
// 22. HALAMAN PERKEMBANGAN ANAK
// ======================================================

class ParentProgressScreen extends StatelessWidget {
  const ParentProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Perkembangan Anak',
            subtitle: 'Evaluasi perkembangan dan kedisiplinan',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: DisciplineSurfaces.hero(radius: 22),
            child: const Row(
              children: [
                UserAvatar(
                  name: 'Ahmad Rizky Pratama',
                  size: 58,
                ),

                SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ahmad Rizky Pratama',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'XII Multimedia 1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Laporan perkembangan siswa',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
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
            title: 'Indikator Perkembangan',
          ),

          const SizedBox(height: 13),

          const ParentProgressIndicator(
            title: 'Kehadiran',
            percentage: 0.95,
            valueText: '95%',
            description: 'Konsistensi hadir di sekolah',
            color: AppColors.green,
          ),

          const ParentProgressIndicator(
            title: 'Kedisiplinan',
            percentage: 0.85,
            valueText: '85%',
            description: 'Kepatuhan terhadap tata tertib',
            color: AppColors.blue,
          ),

          const ParentProgressIndicator(
            title: 'Tanggung Jawab',
            percentage: 0.80,
            valueText: '80%',
            description: 'Penyelesaian tugas dan kewajiban',
            color: AppColors.orange,
          ),

          const ParentProgressIndicator(
            title: 'Partisipasi',
            percentage: 0.90,
            valueText: '90%',
            description: 'Keaktifan dalam kegiatan sekolah',
            color: AppColors.mintDark,
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Catatan Evaluasi Guru',
          ),

          const SizedBox(height: 12),

          const ParentEvaluationCard(
            title: 'Kedisiplinan',
            description:
                'Siswa perlu meningkatkan ketepatan waktu saat datang ke sekolah dan mematuhi seluruh aturan yang berlaku.',
            icon: Icons.access_time_rounded,
            color: AppColors.orange,
          ),

          const ParentEvaluationCard(
            title: 'Akademik',
            description:
                'Siswa diharapkan lebih konsisten mengerjakan tugas dan meningkatkan tanggung jawab terhadap pembelajaran.',
            icon: Icons.menu_book_rounded,
            color: AppColors.blue,
          ),

          const ParentEvaluationCard(
            title: 'Sikap dan Perilaku',
            description:
                'Pertahankan sikap baik, sopan santun, serta kerja sama dengan teman dan guru.',
            icon: Icons.volunteer_activism_rounded,
            color: AppColors.green,
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rekomendasi untuk Orang Tua',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: AppColors.dark,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  '• Membiasakan anak mempersiapkan perlengkapan sekolah sejak malam hari.\n\n'
                  '• Mengingatkan anak untuk datang tepat waktu.\n\n'
                  '• Mendampingi anak dalam menyelesaikan tugas sekolah.\n\n'
                  '• Menjalin komunikasi secara berkala dengan guru.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.7,
                    color: AppColors.dark,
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
// 23. INDIKATOR PERKEMBANGAN
// ======================================================

class ParentProgressIndicator extends StatelessWidget {
  final String title;
  final double percentage;
  final String valueText;
  final String description;
  final Color color;

  const ParentProgressIndicator({
    super.key,
    required this.title,
    required this.percentage,
    required this.valueText,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: DisciplineSurfaces.card(radius: 19),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.dark,
                    fontSize: 13,
                  ),
                ),
              ),

              Text(
                valueText,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: color,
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
              backgroundColor: AppColors.mintLight,
              color: color,
            ),
          ),

          const SizedBox(height: 9),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// 24. KARTU EVALUASI GURU
// ======================================================

class ParentEvaluationCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const ParentEvaluationCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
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
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
            ),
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
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    height: 1.6,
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
// 25. HALAMAN RIWAYAT ANAK
// ======================================================

class ParentHistoryScreen extends StatefulWidget {
  const ParentHistoryScreen({super.key});

  @override
  State<ParentHistoryScreen> createState() =>
      _ParentHistoryScreenState();
}

class _ParentHistoryScreenState
    extends State<ParentHistoryScreen> {

  String selectedFilter = 'Semua';

  static const String childName = 'Ahmad Rizky Pratama';

  List<ViolationRecord> get childRecords {
    return sampleRecords
        .where((record) => record.student == childName)
        .toList();
  }

  List<ViolationRecord> get filteredRecords {
    if (selectedFilter == 'Semua') {
      return childRecords;
    }

    return childRecords
        .where((record) => record.level == selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final records = filteredRecords;

    final totalPoints = childRecords.fold<int>(
      0,
      (total, record) => total + record.points,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Riwayat Anak',
            subtitle: 'Riwayat kedisiplinan dan catatan sekolah',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: DisciplineSurfaces.hero(radius: 22),
            child: Row(
              children: [
                const Icon(
                  Icons.history_edu_rounded,
                  color: Colors.white,
                  size: 45,
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Akumulasi Poin Pelanggaran',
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
                          fontWeight: FontWeight.w900,
                          fontSize: 24,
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
            title: 'Riwayat Pelanggaran',
          ),

          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                'Semua',
                'Ringan',
                'Sedang',
                'Berat',
              ].map((filter) {
                final selected = selectedFilter == filter;

                return Padding(
                  padding: const EdgeInsets.only(right: 9),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                    selectedColor: AppColors.mint,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected
                          ? AppColors.dark
                          : AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.mint
                          : AppColors.border,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 17),

          SectionTitle(
            title: 'Catatan Kedisiplinan',
            actionText: '${records.length} data',
          ),

          const SizedBox(height: 10),

          if (records.isEmpty)
            const EmptyState(
              title: 'Tidak ada riwayat',
              description:
                  'Belum ada catatan pada kategori yang dipilih.',
              icon: Icons.check_circle_outline_rounded,
            ),

          ...records.map(
            (record) => ParentViolationCard(
              record: record,
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Informasi Penting',
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.mintDark,
                  size: 25,
                ),

                SizedBox(width: 12),

                Expanded(
                  child: Text(
                    'Orang tua dapat menggunakan riwayat ini sebagai bahan komunikasi dan pembinaan bersama anak serta guru di sekolah.',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.6,
                      color: AppColors.dark,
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
