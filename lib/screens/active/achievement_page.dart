part of '../../widgets/main.dart';

const _achievementCategories = {
  'akademik': 'Akademik',
  'olahraga': 'Olahraga',
  'seni': 'Seni dan budaya',
  'organisasi': 'Organisasi',
  'lainnya': 'Lainnya',
};

Query<Map<String, dynamic>> _achievementQuery({String? uid}) {
  final records = FirebaseFirestore.instance.collection('achievements');
  return uid == null ? records : records.where('studentUid', isEqualTo: uid);
}

List<_AttendanceDoc> _achievementSorted(List<_AttendanceDoc> docs) => [...docs]..sort((a, b) {
  final order = _recordDay(b.data()).compareTo(_recordDay(a.data()));
  return order == 0 ? (b.data()['createdAt'] as Timestamp).compareTo(a.data()['createdAt'] as Timestamp) : order;
});

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.record, this.studentName});
  final _AttendanceDoc record;
  final String? studentName;
  @override
  Widget build(BuildContext context) {
    final d = record.data();
    return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.emoji_events_outlined, color: AppColors.green),
          const SizedBox(width: 10), Expanded(child: Text('${d['title']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        ]),
        if (studentName != null) Text('Siswa: $studentName'),
        Text('${_achievementCategories[d['category']] ?? 'Lainnya'} · ${_attendanceDate(_recordDay(d))}'),
        const SizedBox(height: 6), const Text('Dilaporkan mandiri · belum diverifikasi sekolah', style: TextStyle(color: AppColors.muted)),
      ],
    )));
  }
}

class _AchievementHistory extends StatelessWidget {
  const _AchievementHistory({required this.uid, this.preview = false});
  final String uid;
  final bool preview;
  @override
  Widget build(BuildContext context) => _AttendanceQuery(query: _achievementQuery(uid: uid), builder: (docs) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16), Text('Prestasi mandiri (${docs.length})', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const Text('Tidak memengaruhi skor kedisiplinan.'),
      if (docs.isEmpty) const _AttendanceNotice('Belum ada prestasi yang dilaporkan.'),
      for (final record in _achievementSorted(docs).take(preview ? 3 : docs.length)) _AchievementCard(record: record),
      if (preview && docs.length > 3) const Text('Buka menu Prestasi untuk melihat seluruh catatan.'),
    ],
  ));
}

class SchoolAchievementPage extends StatefulWidget {
  const SchoolAchievementPage({super.key});
  @override
  State<SchoolAchievementPage> createState() => _SchoolAchievementPageState();
}
class _SchoolAchievementPageState extends State<SchoolAchievementPage> {
  final title = TextEditingController();
  final formKey = GlobalKey<FormState>();
  String category = 'akademik';
  DateTime day = _attendanceToday();
  bool saving = false;
  @override
  void dispose() { title.dispose(); super.dispose(); }

  Future<void> save() async {
    if (saving || !(formKey.currentState?.validate() ?? false)) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final value = title.text.trim();
    final selectedCategory = category;
    final selectedDay = day;
    setState(() => saving = true);
    try {
      await FirebaseFirestore.instance.collection('achievements').add({
        'studentUid': uid, 'title': value, 'category': selectedCategory,
        'day': Timestamp.fromDate(selectedDay), 'source': 'mandiri',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      title.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prestasi mandiri tersimpan di server.')));
    } on FirebaseException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Prestasi gagal disimpan (${error.code}). Periksa koneksi dan hak akses.')));
    } finally { if (mounted) setState(() => saving = false); }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Sesi berakhir. Login kembali.'));
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const AppHeader(title: 'Prestasi', subtitle: 'Catatan mandiri siswa · Firebase'),
      const SizedBox(height: 16),
      DisciplineRoleHero(accent: const Color(0xFF087568), child: const Row(children: [
        Expanded(child: Text('Catat pencapaianmu. Prestasi ini dilaporkan mandiri dan tidak menambah skor kedisiplinan.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, height: 1.4))),
        SizedBox(width: 12), Icon(Icons.emoji_events_rounded, color: Colors.white, size: 42),
      ])),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16), decoration: DisciplineSurfaces.card(radius: 20), child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Tambah prestasi mandiri', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 10),
        TextFormField(controller: title, enabled: !saving, maxLength: 120, decoration: const InputDecoration(labelText: 'Nama prestasi', hintText: 'Contoh: Juara lomba informatika'), validator: (v) => (v ?? '').trim().isEmpty || (v ?? '').trim().length > 120 ? 'Isi nama prestasi (1–120 karakter).' : null),
        DropdownButtonFormField<String>(initialValue: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Kategori'), items: [for (final item in _achievementCategories.entries) DropdownMenuItem(value: item.key, child: Text(item.value))], onChanged: saving ? null : (v) { if (v != null) setState(() => category = v); }),
        const SizedBox(height: 12),
        OutlinedButton.icon(icon: const Icon(Icons.calendar_today), label: Text('Tanggal prestasi: ${_attendanceDate(day)} (WIB)'), onPressed: saving ? null : () async {
          final today = _attendanceToday();
          final picked = await showDatePicker(context: context, initialDate: DateTime(day.year, day.month, day.day), firstDate: DateTime(2000), lastDate: DateTime(today.year, today.month, today.day));
          if (mounted && picked != null) setState(() => day = DateTime.utc(picked.year, picked.month, picked.day));
        }),
        const SizedBox(height: 8), const Text('Periksa kebenaran data sebelum menyimpan. Catatan yang tersimpan tidak dapat diedit atau dihapus melalui aplikasi pada tahap ini.'),
        const SizedBox(height: 12), FilledButton.icon(onPressed: saving ? null : save, icon: const Icon(Icons.add), label: Text(saving ? 'Menunggu konfirmasi server...' : 'Simpan prestasi')),
        if (saving) const LinearProgressIndicator(),
      ]))),
      _AchievementHistory(uid: uid),
    ]));
  }
}

class _AdminSchoolStatistics extends StatelessWidget {
  const _AdminSchoolStatistics();
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Statistik Sekolah · seluruh riwayat', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const Text('Angka dari Firebase; jumlah akun aktif tidak sama dengan jumlah profil sekolah yang sudah lengkap.'),
      const SizedBox(height: 8),
      _AttendanceQuery(query: db.collection('users'), builder: (users) {
        final names = {for (final u in users) u.id: '${u.data()['name'] ?? 'Nama tidak tersedia'}'};
        final active = users.where((u) => u.data()['isActive'] == true).toList();
        int count(String role) => active.where((u) => u.data()['role'] == role).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _AdminActivityPanel(names: names),
          _SchoolMetricCard(title: 'Akun sekolah', icon: Icons.groups_outlined, values: {'Siswa aktif': count('siswa'), 'Guru aktif': count('guru'), 'Orang tua aktif': count('orangtua'), 'Menunggu persetujuan': users.where((u) => u.data()['role'] == 'pending').length}),
          _AttendanceQuery(query: db.collection('classes'), builder: (classes) => _SchoolMetricCard(title: 'Database kelas', icon: Icons.school_outlined, values: {'Jumlah kelas': classes.length})),
          _AttendanceQuery(query: db.collection('attendance'), builder: (docs) => _AttendanceSummary(title: 'Persentase Kehadiran Sekolah · seluruh catatan', counts: _AttendanceCounts(docs))),
          _AttendanceQuery(query: _violationQuery(), builder: (docs) => _SchoolMetricCard(title: 'Laporan pelanggaran sekolah', icon: Icons.report_outlined, values: {
            'Total laporan': docs.length, for (final status in _violationStatuses.entries) status.value: docs.where((d) => d.data()['status'] == status.key).length,
            'Bolos (tidak batal)': docs.where((d) => d.data()['category'] == 'bolos' && d.data()['status'] != 'batal').length,
          })),
          _AttendanceQuery(query: _achievementQuery(), builder: (docs) => _AdminAchievementList(docs: docs, names: names)),
        ]);
      }),
      const SizedBox(height: 20), const Text('Rekap per kelas', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 8),
    ]);
  }
}
class _SchoolMetricCard extends StatelessWidget {
  const _SchoolMetricCard({required this.title, required this.icon, required this.values});
  final String title;
  final IconData icon;
  final Map<String, int> values;
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 12, top: 6), padding: const EdgeInsets.all(16), decoration: DisciplineSurfaces.card(radius: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Icon(icon, color: AppColors.green), const SizedBox(width: 8), Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)))]),
    const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 4, children: [for (final item in values.entries) Chip(label: Text('${item.key}: ${item.value}'))]),
  ]));
}
class _AdminAchievementList extends StatefulWidget {
  const _AdminAchievementList({required this.docs, required this.names});
  final List<_AttendanceDoc> docs;
  final Map<String, String> names;
  @override
  State<_AdminAchievementList> createState() => _AdminAchievementListState();
}
class _AdminAchievementListState extends State<_AdminAchievementList> {
  bool showAll = false;
  String search = '', category = '';
  @override
  Widget build(BuildContext context) {
    String name(_AttendanceDoc d) => widget.names[d.data()['studentUid']] ?? 'Nama tidak tersedia';
    final rows = _achievementSorted(widget.docs).where((d) => (category.isEmpty || d.data()['category'] == category) && '${name(d)} ${d.data()['title']}'.toLowerCase().contains(search)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _SchoolMetricCard(title: 'Prestasi mandiri siswa · belum diverifikasi', icon: Icons.emoji_events_outlined, values: {'Total prestasi': widget.docs.length, 'Siswa pelapor': widget.docs.map((d) => d.data()['studentUid']).toSet().length, for (final item in _achievementCategories.entries) item.value: widget.docs.where((d) => d.data()['category'] == item.key).length}),
      Row(children: [const Expanded(child: Text('Prestasi Terbaru', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18))), TextButton(onPressed: () => setState(() { showAll = !showAll; search = ''; category = ''; }), child: Text(showAll ? 'Ringkas' : 'Lihat Semua'))]),
      if (showAll) ...[
        TextField(onChanged: (v) => setState(() => search = v.trim().toLowerCase()), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari nama siswa atau prestasi')),
        DropdownButtonFormField<String>(initialValue: category, isExpanded: true, decoration: const InputDecoration(labelText: 'Kategori'), items: [for (final item in {'': 'Semua kategori', ..._achievementCategories}.entries) DropdownMenuItem(value: item.key, child: Text(item.value))], onChanged: (v) => setState(() => category = v ?? '')),
      ],
      if (rows.isEmpty) const _AttendanceNotice('Belum ada prestasi yang sesuai.'),
      for (final d in rows.take(showAll ? rows.length : 3)) _AchievementCard(record: d, studentName: name(d)),
    ]);
  }
}
