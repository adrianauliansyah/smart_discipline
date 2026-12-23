part of '../../widgets/main.dart';

class _ActivitySource {
  const _ActivitySource(this.collection, this.field, this.category, this.kind);
  final String collection, field, category, kind;
  String get key => '$collection:$field';
}

const _activitySources = [
  _ActivitySource('users', 'createdAt', 'Akun', 'registrasi'),
  _ActivitySource('users', 'updatedAt', 'Akun', 'akun'),
  _ActivitySource('attendance', 'updatedAt', 'Absensi', 'absensi'),
  _ActivitySource('violations', 'updatedAt', 'Pelanggaran', 'pelanggaran'),
  _ActivitySource('achievements', 'createdAt', 'Prestasi', 'prestasi'),
  _ActivitySource('students', 'updatedAt', 'Data sekolah', 'siswa'),
  _ActivitySource('teachers', 'updatedAt', 'Data sekolah', 'guru'),
  _ActivitySource('parents', 'updatedAt', 'Data sekolah', 'orangtua'),
  _ActivitySource('classes', 'updatedAt', 'Data sekolah', 'kelas'),
  _ActivitySource('student_parent_links', 'updatedAt', 'Relasi', 'keluarga'),
  _ActivitySource('class_teacher_links', 'updatedAt', 'Relasi', 'pengajar'),
];

class _AdminActivityPanel extends StatefulWidget {
  const _AdminActivityPanel({required this.names});
  final Map<String, String> names;

  @override
  State<_AdminActivityPanel> createState() => _AdminActivityPanelState();
}

class _AdminActivityPanelState extends State<_AdminActivityPanel> {
  bool open = false;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(14),
    decoration: DisciplineSurfaces.card(radius: 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Icon(Icons.history, color: AppColors.green),
        const SizedBox(width: 8),
        const Expanded(child: Text('Monitoring Aktivitas',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18))),
        TextButton(onPressed: () => setState(() => open = !open),
          child: Text(open ? 'Tutup' : 'Lihat Aktivitas')),
      ]),
      const Text('Perubahan terakhir data sekolah · hanya aktivitas dalam Smart Discipline.'),
      if (open) _AdminActivityFeed(names: widget.names),
    ]),
  );
}

class _AdminActivityFeed extends StatefulWidget {
  const _AdminActivityFeed({required this.names});
  final Map<String, String> names;

  @override
  State<_AdminActivityFeed> createState() => _AdminActivityFeedState();
}

class _AdminActivityFeedState extends State<_AdminActivityFeed> {
  final subscriptions = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  final records = <String, List<_AttendanceDoc>>{};
  final failed = <String>{};
  String category = '', search = '';

  @override
  void initState() {
    super.initState();
    final db = FirebaseFirestore.instance;
    for (final source in _activitySources) {
      subscriptions.add(db.collection(source.collection)
        .orderBy(source.field, descending: true).limit(20)
        .snapshots(includeMetadataChanges: true).listen((snapshot) {
          if (!mounted) return;
          setState(() {
            failed.remove(source.key);
            if (snapshot.metadata.isFromCache || snapshot.metadata.hasPendingWrites) {
              records.remove(source.key);
            } else {
              records[source.key] = snapshot.docs;
            }
          });
        }, onError: (Object error) {
          if (!mounted) return;
          setState(() {
            records.remove(source.key);
            failed.add(source.key);
          });
        }));
    }
  }

  @override
  void dispose() {
    for (final sub in subscriptions) {
      unawaited(sub.cancel());
    }
    super.dispose();
  }

  String name(Object? uid) {
    if (uid is! String || uid.isEmpty) return 'Tidak tercatat';
    return widget.names[uid] ?? 'ID: $uid';
  }

  SchoolActivity? entry(_ActivitySource source, _AttendanceDoc doc) {
    final d = doc.data();
    final stamp = d[source.field];
    if (stamp is! Timestamp) return null;
    var actor = name(d['updatedBy']);
    var target = name(doc.id);
    var detail = '';
    switch (source.kind) {
      case 'registrasi':
        actor = name(doc.id);
        detail = 'Profil akun dibuat';
        break;
      case 'akun':
        final role = const {'admin': 'Admin', 'guru': 'Guru', 'siswa': 'Siswa',
          'orangtua': 'Orang Tua', 'pending': 'Menunggu persetujuan'}[d['role']] ?? '-';
        detail = 'Hak akses: $role · ${d['isActive'] == true ? 'Aktif' : 'Nonaktif'}';
        break;
      case 'absensi':
        target = name(d['studentUid']);
        detail = 'Absensi · ${_attendanceLabels[d['status']] ?? '-'}';
        break;
      case 'pelanggaran':
        target = name(d['studentUid']);
        detail = '${_violationCategories[d['category']] ?? 'Pelanggaran'} · '
            '${_violationStatuses[d['status']] ?? '-'}';
        break;
      case 'prestasi':
        actor = name(d['studentUid']);
        target = actor;
        detail = 'Prestasi mandiri · ${_achievementCategories[d['category']] ?? '-'}';
        break;
      case 'siswa':
        detail = 'Profil sekolah siswa diperbarui';
        break;
      case 'guru':
        detail = 'Profil sekolah guru diperbarui';
        break;
      case 'orangtua':
        detail = 'Profil sekolah orang tua diperbarui';
        break;
      case 'kelas':
        target = '${d['name'] ?? doc.id}';
        detail = 'Data kelas diperbarui';
        break;
      case 'keluarga':
        target = '${name(d['studentUid'])} · ${name(d['parentUid'])}';
        detail = 'Relasi keluarga dibuat';
        break;
      case 'pengajar':
        target = name(d['teacherUid']);
        detail = 'Penugasan guru dibuat';
        break;
    }
    return SchoolActivity(id: '${source.key}/${doc.id}', category: source.category,
      actor: actor, target: target, detail: detail, time: stamp.toDate());
  }

  IconData icon(String value) => switch (value) {
    'Akun' => Icons.manage_accounts_outlined,
    'Absensi' => Icons.event_available_outlined,
    'Pelanggaran' => Icons.warning_amber_outlined,
    'Prestasi' => Icons.emoji_events_outlined,
    'Relasi' => Icons.group_outlined,
    _ => Icons.school_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final activities = <SchoolActivity>[];
    for (final source in _activitySources) {
      for (final doc in records[source.key] ?? const <_AttendanceDoc>[]) {
        final item = entry(source, doc);
        if (item != null) activities.add(item);
      }
    }
    final ready = failed.isEmpty && records.length == _activitySources.length;
    final visible = visibleSchoolActivities(activities, category: category, search: search);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 10),
      const Text('Maksimal 20 catatan per sumber, 50 hasil terbaru. Bukan riwayat audit permanen. '
        'Perubahan lama, penghapusan relasi, login/logout dan pengiriman WhatsApp tidak direkam di sini.'),
      const SizedBox(height: 10),
      TextField(onChanged: (value) => setState(() => search = value),
        decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Cari aktivitas atau nama')),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(initialValue: category, isExpanded: true,
        decoration: const InputDecoration(labelText: 'Jenis aktivitas'),
        items: [for (final value in ['', 'Akun', 'Absensi', 'Pelanggaran', 'Prestasi', 'Data sekolah', 'Relasi'])
          DropdownMenuItem(value: value, child: Text(value.isEmpty ? 'Semua aktivitas' : value))],
        onChanged: (value) => setState(() => category = value ?? '')),
      if (failed.isNotEmpty)
        const _AttendanceNotice('Aktivitas tidak dapat dikonfirmasi. Periksa akses dan koneksi, lalu tutup dan buka kembali panel.')
      else if (!ready)
        const _AttendanceNotice('Menunggu seluruh sumber dari server...', loading: true)
      else ...[
        Padding(padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text('${visible.length} hasil terbaru · waktu WIB')),
        if (visible.isEmpty) const _AttendanceNotice('Belum ada aktivitas yang sesuai.'),
        for (final item in visible)
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon(item.category), color: AppColors.green),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.detail, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text('Data: ${item.target}'),
              Text('Pelaku tercatat: ${item.actor}'),
              Text(schoolActivityTime(item.time), style: const TextStyle(color: AppColors.muted)),
            ])),
          ]))),
      ],
    ]);
  }
}
