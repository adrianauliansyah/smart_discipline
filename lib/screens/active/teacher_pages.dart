part of '../../widgets/main.dart';

class TeacherHomeScreen extends StatelessWidget {
  final String username;

  const TeacherHomeScreen({
    super.key,
    required this.username,
  });

  String getGreeting() {
    int hour = DateTime.now().hour;

    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String getDate() {
    final now = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppHeader(
            title: 'Dashboard Guru',
            subtitle: 'Monitoring kedisiplinan siswa',
          ),

          const SizedBox(height: 22),

          // WELCOME CARD

          DisciplineRoleHero(
            accent: const Color(0xFF087568),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SMART DECIPLANE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        '${getGreeting()}, ${username.isEmpty ? "Guru" : username}!',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Mari pantau dan tingkatkan kedisiplinan siswa hari ini.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          getDate(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(
                  Icons.school_rounded,
                  size: 72,
                  color: Colors.white,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const SectionTitle(
            title: 'Ringkasan Monitoring',
          ),

          const SizedBox(height: 12),

          DisciplineStatGrid(
            children: const [
              StatCard(
                title: 'Total Siswa',
                value: '120',
                description: 'Seluruh siswa terdaftar',
                icon: Icons.groups_rounded,
                color: AppColors.blue,
              ),

              StatCard(
                title: 'Hadir',
                value: '112',
                description: 'Siswa hadir hari ini',
                icon: Icons.check_circle_rounded,
                color: AppColors.green,
              ),

              StatCard(
                title: 'Terlambat',
                value: '5',
                description: 'Siswa datang terlambat',
                icon: Icons.access_time_rounded,
                color: AppColors.orange,
              ),

              StatCard(
                title: 'Tidak Hadir',
                value: '3',
                description: 'Belum hadir hari ini',
                icon: Icons.cancel_rounded,
                color: AppColors.red,
              ),
            ],
          ),

          const SizedBox(height: 25),

          // KEHADIRAN

          const SectionTitle(
            title: 'Persentase Kehadiran',
          ),

          const SizedBox(height: 12),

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
                      'Kehadiran siswa',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.dark,
                      ),
                    ),

                    Text(
                      '93,3%',
                      style: TextStyle(
                        fontSize: 21,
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

                const SizedBox(height: 12),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '112 siswa hadir',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),

                    Text(
                      '120 siswa',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // PELANGGARAN TERBARU

          SectionTitle(
            title: 'Pelanggaran Terbaru',
            actionText: 'Lihat semua',
          ),

          const SizedBox(height: 10),

          ...sampleRecords.take(3).map(
            (record) => TeacherViolationItem(
              record: record,
            ),
          ),

          const SizedBox(height: 20),

          // INFORMASI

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informasi Guru',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.dark,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Lakukan pencatatan kedisiplinan secara objektif dan berikan pembinaan kepada siswa.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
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
// 14. KARTU RIWAYAT PELANGGARAN GURU


// ======================================================
// 15. HALAMAN DATA SISWA GURU
// ======================================================

class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key});

  @override
  State<TeacherStudentsScreen> createState() =>
      _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState
    extends State<TeacherStudentsScreen> {

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<StudentInfo> get filteredStudents {
    return sampleStudents.where((student) {
      final query = searchQuery.toLowerCase();

      return student.name.toLowerCase().contains(query) ||
          student.nis.toLowerCase().contains(query) ||
          student.studentClass.toLowerCase().contains(query);
    }).toList();
  }

  void showStudentDetail(StudentInfo student) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Detail Siswa',
            style: TextStyle(
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: UserAvatar(
                  name: student.name,
                  size: 70,
                ),
              ),

              const SizedBox(height: 20),

              _StudentDetailRow(
                label: 'Nama',
                value: student.name,
              ),

              _StudentDetailRow(
                label: 'NIS',
                value: student.nis,
              ),

              _StudentDetailRow(
                label: 'Kelas',
                value: student.studentClass,
              ),

              _StudentDetailRow(
                label: 'Skor',
                value: '${student.score}',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final students = filteredStudents;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Data Siswa',
            subtitle: 'Kelola dan pantau data siswa',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: DisciplineSurfaces.hero(radius: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.groups_rounded,
                  size: 43,
                  color: Colors.white,
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Data Siswa',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),

                      SizedBox(height: 4),

                      Text(
                        '120 Siswa',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Cari nama, NIS, atau kelas...',
              prefixIcon: Icon(
                Icons.search_rounded,
              ),
              suffixIcon: Icon(
                Icons.tune_rounded,
              ),
            ),
          ),

          const SizedBox(height: 22),

          SectionTitle(
            title: 'Daftar Siswa',
            actionText: '${students.length} ditemukan',
          ),

          const SizedBox(height: 10),

          if (students.isEmpty)
            const EmptyState(
              title: 'Siswa tidak ditemukan',
              description: 'Coba gunakan kata kunci pencarian lain.',
              icon: Icons.search_off_rounded,
            ),

          ...students.map(
            (student) => StudentListCard(
              student: student,
              onTap: () => showStudentDetail(student),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

// ======================================================
// 16. KARTU DATA SISWA
// ======================================================

class StudentListCard extends StatelessWidget {
  final StudentInfo student;
  final VoidCallback onTap;

  const StudentListCard({
    super.key,
    required this.student,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: DisciplineSurfaces.card(radius: 19),
        child: Row(
          children: [
            UserAvatar(
              name: student.name,
              size: 48,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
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
                ],
              ),
            ),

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

// ======================================================
// 17. DETAIL DATA SISWA
// ======================================================

class _StudentDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _StudentDetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 65,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
              ),
            ),
          ),

          const Text(': '),

          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.dark,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// 18. HALAMAN MONITORING PELANGGARAN
// ======================================================

class TeacherViolationScreen extends StatefulWidget {
  const TeacherViolationScreen({super.key});

  @override
  State<TeacherViolationScreen> createState() =>
      _TeacherViolationScreenState();
}

class _TeacherViolationScreenState
    extends State<TeacherViolationScreen> {

  late List<ViolationRecord> records;

  String selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    records = List<ViolationRecord>.of(AdminDemoStore.violations.value);
  }

  List<ViolationRecord> get filteredRecords {
    if (selectedFilter == 'Semua') {
      return records;
    }

    return records
        .where((record) => record.level == selectedFilter)
        .toList();
  }

  // ====================================================
  // TAMBAH PELANGGARAN
  // ====================================================

  Future<void> addViolation() async {
    final studentController = TextEditingController();
    final classController = TextEditingController();
    final titleController = TextEditingController();
    final pointsController = TextEditingController();

    try {
      final result = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),

            title: const Text(
              'Tambah Pelanggaran',
              style: TextStyle(
                fontWeight: FontWeight.w900,
              ),
            ),

            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: studentController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Siswa',
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: classController,
                    decoration: const InputDecoration(
                      labelText: 'Kelas',
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Jenis Pelanggaran',
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: pointsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Poin',
                      hintText: 'Contoh: 5',
                    ),
                  ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Batal'),
              ),

              ElevatedButton(
                onPressed: () {
                  if (studentController.text.trim().isEmpty ||
                      classController.text.trim().isEmpty ||
                      titleController.text.trim().isEmpty ||
                      pointsController.text.trim().isEmpty) {
                    return;
                  }

                  final points = int.tryParse(
                    pointsController.text.trim(),
                  );

                  if (points == null || points <= 0) {
                    return;
                  }

                  Navigator.pop(
                    dialogContext,
                    {
                      'student': studentController.text.trim(),
                      'class': classController.text.trim(),
                      'title': titleController.text.trim(),
                      'points': points.toString(),
                    },
                  );
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );

      if (!mounted || result == null) return;

      final points = int.parse(result['points']!);

      final level = points >= 20
          ? 'Berat'
          : points >= 10
              ? 'Sedang'
              : 'Ringan';

      final now = DateTime.now();

      final date =
          '${now.day}/${now.month}/${now.year}';

      final newRecord = ViolationRecord(
        student: result['student']!,
        studentClass: result['class']!,
        category: 'Tata Tertib',
        title: result['title']!,
        level: level,
        points: points,
        date: date,
        note: 'Dicatat oleh guru.',
      );

      setState(() {
        records.insert(0, newRecord);
      });

      AdminDemoStore.violations.value =
          List<ViolationRecord>.of(records);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Data pelanggaran berhasil ditambahkan.',
          ),
        ),
      );
    } finally {
      studentController.dispose();
      classController.dispose();
      titleController.dispose();
      pointsController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredRecords;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppHeader(
            title: 'Pelanggaran',
            subtitle: 'Monitoring kedisiplinan siswa',
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: DisciplineSurfaces.hero(radius: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_late_rounded,
                  size: 45,
                  color: Colors.white,
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Catatan Pelanggaran',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '${records.length} Catatan',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: addViolation,
                  icon: const Icon(
                    Icons.add_circle_rounded,
                    size: 35,
                    color: Colors.white,
                  ),
                  tooltip: 'Tambah pelanggaran',
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const SectionTitle(
            title: 'Filter Pelanggaran',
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
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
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

          const SizedBox(height: 18),

          SectionTitle(
            title: 'Riwayat Pelanggaran',
            actionText: '${filtered.length} data',
          ),

          const SizedBox(height: 10),

          if (filtered.isEmpty)
            const EmptyState(
              title: 'Belum ada pelanggaran',
              description: 'Tidak ditemukan data pada kategori ini.',
              icon: Icons.check_circle_outline,
            ),

          ...filtered.map(
            (record) => TeacherViolationItem(
              record: record,
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: addViolation,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Pelanggaran'),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
