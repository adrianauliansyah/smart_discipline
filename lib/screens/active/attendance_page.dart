part of '../../widgets/main.dart';

const _attendanceLabels = {'hadir': 'Hadir', 'sakit': 'Sakit', 'izin': 'Izin', 'alfa': 'Alfa'};

// Calendar dates are WIB, encoded as midnight UTC, not an instant of attendance.
DateTime _attendanceToday() {
  final wib = DateTime.now().toUtc().add(const Duration(hours: 7));
  return DateTime.utc(wib.year, wib.month, wib.day);
}
String _attendanceDayKey(DateTime day) => '${day.year * 10000 + day.month * 100 + day.day}';
String _attendanceDate(DateTime day) => '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year}';
DateTime _recordDay(Map<String, dynamic> data) => (data['day'] as Timestamp).toDate().toUtc();
typedef _AttendanceDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

class _AttendanceCounts extends AttendanceTotals {
  _AttendanceCounts(Iterable<_AttendanceDoc> docs)
      : super(docs.map((doc) => doc.data()['status']));
}

class _AttendanceNotice extends StatelessWidget {
  const _AttendanceNotice(this.message, {this.loading = false});
  final String message;
  final bool loading;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
    child: Row(children: [
      if (loading) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
      else const Icon(Icons.info_outline, color: AppColors.muted),
      const SizedBox(width: 12), Expanded(child: Text(message, style: const TextStyle(color: AppColors.muted))),
    ]),
  );
}

// Stable listeners. Never present cached data or optimistic writes as confirmed.
class _AttendanceQuery extends StatefulWidget {
  const _AttendanceQuery({required this.query, required this.builder});
  final Query<Map<String, dynamic>> query;
  final Widget Function(List<_AttendanceDoc>) builder;
  @override
  State<_AttendanceQuery> createState() => _AttendanceQueryState();
}
class _AttendanceQueryState extends State<_AttendanceQuery> {
  late Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  List<_AttendanceDoc>? confirmed;
  @override
  void initState() { super.initState(); stream = widget.query.snapshots(includeMetadataChanges: true); }
  @override
  void didUpdateWidget(covariant _AttendanceQuery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != oldWidget.query) {
      confirmed = null;
      stream = widget.query.snapshots(includeMetadataChanges: true);
    }
  }
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        confirmed = null;
        return const _AttendanceNotice('Data tidak dapat dibuka. Periksa hak akses dan koneksi, lalu muat ulang.');
      }
      final data = snapshot.data;
      if (snapshot.connectionState == ConnectionState.waiting || data == null || data.metadata.isFromCache) {
        confirmed = null;
        return const _AttendanceNotice('Menunggu data terkonfirmasi dari server...', loading: true);
      }
      if (!data.metadata.hasPendingWrites) confirmed = data.docs;
      final rows = confirmed;
      if (rows == null) return const _AttendanceNotice('Menunggu konfirmasi penyimpanan...', loading: true);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (data.metadata.hasPendingWrites) const _AttendanceNotice('Menyimpan perubahan; menampilkan data terakhir yang dikonfirmasi.', loading: true)
        else const SizedBox.shrink(),
        widget.builder(rows),
      ]);
    },
  );
}
class _AttendanceDocument extends StatefulWidget {
  const _AttendanceDocument({super.key, required this.ref, required this.builder, this.unavailable});
  final DocumentReference<Map<String, dynamic>> ref;
  final Widget Function(Map<String, dynamic>?) builder;
  final Widget? unavailable;
  @override
  State<_AttendanceDocument> createState() => _AttendanceDocumentState();
}
class _AttendanceDocumentState extends State<_AttendanceDocument> {
  late Stream<DocumentSnapshot<Map<String, dynamic>>> stream;
  @override
  void initState() { super.initState(); stream = widget.ref.snapshots(includeMetadataChanges: true); }
  @override
  void didUpdateWidget(covariant _AttendanceDocument oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ref != widget.ref) stream = widget.ref.snapshots(includeMetadataChanges: true);
  }
  @override
  Widget build(BuildContext context) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) return widget.unavailable ?? const _AttendanceNotice('Akses data tidak tersedia.');
      final data = snapshot.data;
      if (snapshot.connectionState == ConnectionState.waiting || data == null || data.metadata.isFromCache || data.metadata.hasPendingWrites) {
        return const _AttendanceNotice('Memeriksa data server...', loading: true);
      }
      return widget.builder(data.data());
    },
  );
}

class SchoolAttendancePage extends StatelessWidget {
  const SchoolAttendancePage({super.key, required this.role, required this.username, this.editor = false});
  final String role;
  final String username;
  final bool editor;
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Center(child: Text('Sesi berakhir. Login kembali.'));
    final db = FirebaseFirestore.instance;
    final teacher = role == 'Guru';
    final admin = role == 'Admin';
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      AppHeader(title: editor ? (teacher ? 'Data Siswa & Absensi' : 'Riwayat Kehadiran') : 'Dashboard $role', subtitle: 'Absensi harian · Firebase'),
      const SizedBox(height: 16),
      DisciplineRoleHero(accent: const Color(0xFF087568), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Selamat datang, $username', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
          const SizedBox(height: 8), Text(teacher ? 'Pantau kelas yang ditugaskan dan catat kehadiran.' : admin ? 'Rekap kehadiran sekolah dari data guru.' : 'Pantau kehadiran yang dicatat oleh guru.', style: const TextStyle(color: Colors.white, height: 1.4)),
        ])), const SizedBox(width: 8), const Icon(Icons.event_available_rounded, size: 42, color: Colors.white),
      ])),
      const SizedBox(height: 18),
      if (admin) const _AdminSchoolStatistics(),
      if (admin && !editor) const _AdminParentWhatsApp(),
      if (admin)
        _AttendanceQuery(query: db.collection('classes'), builder: (classes) => _AttendanceClassPicker(
          ids: classes.map((c) => c.id).toList(), admin: true, editor: false,
        ))
      else if (teacher)
        _AttendanceQuery(query: db.collection('classes').where('homeroomTeacherUid', isEqualTo: uid), builder: (home) =>
          _AttendanceQuery(query: db.collection('class_teacher_links').where('teacherUid', isEqualTo: uid), builder: (links) {
            final ids = <String>{...home.map((c) => c.id), ...links.map((l) => l.data()['classId']).whereType<String>()}.toList()..sort();
            return _AttendanceClassPicker(ids: ids, admin: false, editor: editor);
          }))
      else if (role == 'Siswa')
        _AttendancePerson(key: ValueKey(uid), uid: uid, name: username, own: true)
      else if (role == 'Orang Tua')
        _AttendanceQuery(query: db.collection('student_parent_links').where('parentUid', isEqualTo: uid), builder: (links) {
          final children = links.map((l) => l.data()['studentUid']).whereType<String>().toSet();
          if (children.isEmpty) return const _AttendanceNotice('Belum ada anak terhubung. Hubungi Admin.');
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final child in children) _AttendanceDocument(key: ValueKey(child), ref: db.collection('users').doc(child),
              unavailable: const _AttendanceNotice('Relasi anak tidak aktif atau sudah tidak berlaku.'),
              builder: (data) => data == null ? const _AttendanceNotice('Profil anak tidak tersedia.') :
                _AttendancePerson(key: ValueKey(child), uid: child, name: '${data['name'] ?? 'Siswa'}', own: false)),
          ]);
        }),
      const SizedBox(height: 16),
    ]));
  }
}

class _AttendanceClassPicker extends StatefulWidget {
  const _AttendanceClassPicker({required this.ids, required this.admin, required this.editor});
  final List<String> ids;
  final bool admin;
  final bool editor;
  @override
  State<_AttendanceClassPicker> createState() => _AttendanceClassPickerState();
}
class _AttendanceClassPickerState extends State<_AttendanceClassPicker> {
  String? chosen;
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    final ids = [...widget.ids]..sort();
    if (!widget.admin && ids.isEmpty) return const _AttendanceNotice('Belum ada kelas ditugaskan. Hubungi Admin.');
    final options = [if (widget.admin) '', ...ids];
    final selected = options.contains(chosen) ? chosen! : options.first;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DropdownButtonFormField<String>(
        key: ValueKey('class:$selected:${options.join(',')}'),
        initialValue: selected, isExpanded: true,
        decoration: const InputDecoration(labelText: 'Pilih kelas'),
        items: [for (final id in options) DropdownMenuItem(value: id, child: id.isEmpty ? const Text('Semua kelas') :
          _AttendanceClassName(key: ValueKey(id), id: id))],
        onChanged: (id) => setState(() => chosen = id),
      ),
      const SizedBox(height: 12),
      if (selected.isEmpty)
        _AttendanceClassPanel(key: const ValueKey('all'), classId: '', className: 'Semua kelas', editor: false)
      else
        _AttendanceDocument(key: ValueKey(selected), ref: db.collection('classes').doc(selected), builder: (data) =>
          data == null ? const _AttendanceNotice('Kelas tidak tersedia.') : _AttendanceClassPanel(
            key: ValueKey(selected), classId: selected, className: '${data['name']}', editor: widget.editor && !widget.admin)),
    ]);
  }
}

class _AttendanceClassName extends StatefulWidget {
  const _AttendanceClassName({super.key, required this.id});
  final String id;
  @override
  State<_AttendanceClassName> createState() => _AttendanceClassNameState();
}
class _AttendanceClassNameState extends State<_AttendanceClassName> {
  late final stream = FirebaseFirestore.instance.collection('classes').doc(widget.id).snapshots(includeMetadataChanges: true);
  @override
  Widget build(BuildContext context) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: stream, builder: (context, snapshot) {
    final doc = snapshot.data;
    if (snapshot.hasError) return const Text('Kelas tidak tersedia', overflow: TextOverflow.ellipsis);
    if (doc == null || doc.metadata.isFromCache || doc.metadata.hasPendingWrites) return const Text('Memuat kelas...', overflow: TextOverflow.ellipsis);
    return Text('${doc.data()?['name'] ?? 'Kelas tidak tersedia'}', maxLines: 1, overflow: TextOverflow.ellipsis);
  });
}

class _AttendanceClassPanel extends StatefulWidget {
  const _AttendanceClassPanel({super.key, required this.classId, required this.className, required this.editor});
  final String classId;
  final String className;
  final bool editor;
  @override
  State<_AttendanceClassPanel> createState() => _AttendanceClassPanelState();
}
class _AttendanceClassPanelState extends State<_AttendanceClassPanel> {
  DateTime day = _attendanceToday();
  String search = '';
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    final Query<Map<String, dynamic>> attendance = widget.classId.isEmpty ? db.collection('attendance') : db.collection('attendance').where('classId', isEqualTo: widget.classId);
    final Query<Map<String, dynamic>> roster = widget.classId.isEmpty ? db.collection('students') : db.collection('students').where('classId', isEqualTo: widget.classId);
    return _AttendanceQuery(query: attendance, builder: (records) {
      final daily = records.where((r) => _recordDay(r.data()) == day).toList();
      final grouped = <String, List<_AttendanceDoc>>{};
      for (final record in records) { grouped.putIfAbsent(record.data()['studentUid'] as String, () => []).add(record); }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        OutlinedButton.icon(icon: const Icon(Icons.calendar_today), label: Text('Tanggal: ${_attendanceDate(day)} (WIB)'), onPressed: () async {
          final today = _attendanceToday();
          final picked = await showDatePicker(context: context, initialDate: DateTime(day.year, day.month, day.day), firstDate: DateTime(2000), lastDate: DateTime(today.year, today.month, today.day));
          if (mounted && picked != null) setState(() => day = DateTime.utc(picked.year, picked.month, picked.day));
        }),
        const SizedBox(height: 10),
        _AttendanceSummary(title: 'Ringkasan Monitoring · ${_attendanceDate(day)}', counts: _AttendanceCounts(daily)),
        const SizedBox(height: 12),
        _AttendanceSummary(title: 'Persentase Kehadiran ${widget.className} · seluruh catatan', counts: _AttendanceCounts(records)),
        const SizedBox(height: 16),
        _ViolationRecent(classId: widget.classId),
        const SizedBox(height: 16),
        const Text('Persentase Kehadiran Murid', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 8),
        if (widget.editor) const Text('Pilih status untuk setiap siswa. Koreksi mengganti catatan pada tanggal yang sama.'),
        if (!widget.editor && widget.classId.isNotEmpty) const Text('Untuk mengisi absensi, Guru dapat membuka menu Siswa.'),
        const SizedBox(height: 8),
        TextField(onChanged: (v) => setState(() => search = v.trim().toLowerCase()), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari nama atau NIS')),
        const SizedBox(height: 8),
        _AttendanceQuery(query: roster, builder: (students) {
          if (students.isEmpty) return const _AttendanceNotice('Belum ada profil siswa pada kelas ini. Admin perlu melengkapi data sekolah.');
          return Column(children: [for (final student in students) _AttendanceDocument(
            key: ValueKey(student.id), ref: db.collection('users').doc(student.id), unavailable: const SizedBox.shrink(),
            builder: (account) {
              if (account == null || account['role'] != 'siswa' || account['isActive'] != true) return const SizedBox.shrink();
              final name = '${account['name'] ?? 'Siswa'}';
              final nis = '${student.data()['nis'] ?? ''}';
              if (!name.toLowerCase().contains(search) && !nis.toLowerCase().contains(search)) return const SizedBox.shrink();
              final history = grouped[student.id] ?? <_AttendanceDoc>[];
              _AttendanceDoc? selected;
              for (final record in history) { if (_recordDay(record.data()) == day) { selected = record; break; } }
              return _AttendanceStudentRow(key: ValueKey('${student.id}:${_attendanceDayKey(day)}'), studentUid: student.id, name: name, nis: nis,
                classId: '${student.data()['classId'] ?? ''}', className: widget.classId.isEmpty ? null : widget.className,
                day: day, current: selected == null ? null : selected.data()['status'] as String?, counts: _AttendanceCounts(history), editor: widget.editor);
            },
          )]);
        }),
      ]);
    });
  }
}

class _AttendanceSummary extends StatelessWidget {
  const _AttendanceSummary({required this.title, required this.counts});
  final String title;
  final _AttendanceCounts counts;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16), decoration: DisciplineSurfaces.card(radius: 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 8),
      Text(counts.percent, style: const TextStyle(color: AppColors.green, fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8), if (counts.percentage != null) LinearProgressIndicator(value: counts.percentage, minHeight: 8),
      const SizedBox(height: 8), Text('${counts.total} catatan · hari tanpa absensi tidak dihitung'), const SizedBox(height: 8),
      _AttendanceBreakdown(counts: counts),
    ]),
  );
}
class _AttendanceBreakdown extends StatelessWidget {
  const _AttendanceBreakdown({required this.counts});
  final _AttendanceCounts counts;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 4, children: [
    for (final status in _attendanceLabels.keys) Chip(label: Text('${_attendanceLabels[status]}: ${counts.counts[status]}')),
  ]);
}
class _AttendanceStudentRow extends StatefulWidget {
  const _AttendanceStudentRow({super.key, required this.studentUid, required this.name, required this.nis, required this.classId, required this.className, required this.day, required this.current, required this.counts, required this.editor});
  final String studentUid, name, nis, classId;
  final String? className, current;
  final DateTime day;
  final _AttendanceCounts counts;
  final bool editor;
  @override
  State<_AttendanceStudentRow> createState() => _AttendanceStudentRowState();
}
class _AttendanceStudentRowState extends State<_AttendanceStudentRow> {
  bool saving = false;
  Future<void> save(String status) async {
    if (saving) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || widget.className == null) return;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Simpan absensi?'), content: Text('${widget.name} · ${_attendanceDate(widget.day)} · ${_attendanceLabels[status]}'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan'))],
    ));
    if (!mounted || confirmed != true || saving) return;
    setState(() => saving = true);
    try {
      await FirebaseFirestore.instance.collection('attendance').doc('${widget.studentUid}~${_attendanceDayKey(widget.day)}').set({
        'studentUid': widget.studentUid, 'classId': widget.classId, 'className': widget.className,
        'day': Timestamp.fromDate(widget.day), 'status': status, 'updatedBy': uid, 'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Absensi tersimpan di server.')));
    } on FirebaseException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Absensi gagal (${error.code}). Periksa kelas, hak akses, atau koneksi.')));
    } finally { if (mounted) setState(() => saving = false); }
  }
  @override
  Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: DisciplineSurfaces.card(radius: 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text(widget.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))), Text(widget.counts.percent, style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w800))]),
    Text('NIS: ${widget.nis.isEmpty ? 'Belum diisi' : widget.nis}'),
    _ViolationScoreLine(uid: widget.studentUid),
    if (widget.className != null) Text(widget.className!) else if (widget.classId.isNotEmpty) _AttendanceClassName(key: ValueKey(widget.classId), id: widget.classId),
    const SizedBox(height: 6), _AttendanceBreakdown(counts: widget.counts),
    Text('Status ${_attendanceDate(widget.day)}: ${_attendanceLabels[widget.current] ?? 'Belum dicatat'}'),
    if (widget.editor) ...[const SizedBox(height: 8), Wrap(spacing: 8, runSpacing: 6, children: [
      for (final entry in _attendanceLabels.entries) ChoiceChip(label: Text(entry.value), selected: widget.current == entry.key, onSelected: saving ? null : (_) => save(entry.key)),
    ])],
    if (saving) const LinearProgressIndicator(),
  ]));
}

class _AttendancePerson extends StatelessWidget {
  const _AttendancePerson({super.key, required this.uid, required this.name, required this.own});
  final String uid, name;
  final bool own;
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return _AttendanceDocument(ref: db.collection('students').doc(uid), builder: (profile) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      if (profile == null) const _AttendanceNotice('Profil sekolah belum dilengkapi Admin.') else ...[
        Text('NIS: ${profile['nis'] == '' ? 'Belum diisi' : profile['nis']}'),
        _ViolationPersonReports(uid: uid),
        if (own && profile['classId'] is String && profile['classId'] != '') _AttendanceClassName(key: ValueKey(profile['classId']), id: profile['classId'] as String),
      ],
      _AchievementHistory(uid: uid, preview: own),
      const SizedBox(height: 8),
      _AttendanceQuery(query: db.collection('attendance').where('studentUid', isEqualTo: uid), builder: (records) {
        final history = [...records]..sort((a, b) => _recordDay(b.data()).compareTo(_recordDay(a.data())));
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _AttendanceSummary(title: 'Persentase Kehadiran · seluruh catatan', counts: _AttendanceCounts(history)),
          const SizedBox(height: 12), const Text('Riwayat absensi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          if (history.isEmpty) const _AttendanceNotice('Belum ada absensi yang dicatat guru.'),
          for (final record in history) Card(child: ListTile(leading: const Icon(Icons.event_note), title: Text(_attendanceDate(_recordDay(record.data()))), subtitle: Text('${record.data()['className']}'), trailing: Text(_attendanceLabels[record.data()['status']] ?? 'Tidak diketahui'))),
          const SizedBox(height: 14),
        ]);
      }),
    ]));
  }
}
