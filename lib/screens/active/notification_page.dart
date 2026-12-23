part of '../../widgets/main.dart';

// A feed of authoritative source documents, not client-generated messages.
// One current item per source document; edits become unread again.
class _SchoolNoticeEvent {
  const _SchoolNoticeEvent(this.key, this.title, this.detail, this.changedAt, this.icon);
  final String key, title, detail;
  final Timestamp changedAt;
  final IconData icon;
}
int _compareNoticeTime(Timestamp a, Timestamp b) {
  final seconds = a.seconds.compareTo(b.seconds);
  return seconds != 0 ? seconds : a.nanoseconds.compareTo(b.nanoseconds);
}
List<_SchoolNoticeEvent> _schoolNoticeEvents(List<_AttendanceDoc> attendance,
    List<_AttendanceDoc> violations, List<_AttendanceDoc> achievements) {
  final result = <_SchoolNoticeEvent>[];
  void add(List<_AttendanceDoc> docs, String kind, IconData icon) {
    for (final doc in docs) {
      final d = doc.data();
      final changed = d[kind == 'Prestasi' ? 'createdAt' : 'updatedAt'];
      final day = d['day'];
      if (changed is! Timestamp || day is! Timestamp) continue;
      final detail = switch (kind) {
        'Absensi' => _attendanceLabels[d['status']] ?? 'Status tidak diketahui',
        'Pelanggaran' => '${d['category']} · ${d['status']} · ${d['points']} poin',
        _ => '${d['title']} · dilaporkan mandiri',
      };
      result.add(_SchoolNoticeEvent('$kind:${doc.id}', kind,
        '${_attendanceDate(day.toDate().toUtc())} · $detail', changed, icon));
    }
  }
  add(attendance, 'Absensi', Icons.event_available_outlined);
  add(violations, 'Pelanggaran', Icons.warning_amber_rounded);
  add(achievements, 'Prestasi', Icons.emoji_events_outlined);
  result.sort((a,b) {
    final order = _compareNoticeTime(b.changedAt,a.changedAt);
    return order != 0 ? order : a.key.compareTo(b.key);
  });
  return result;
}

class SchoolParentNotificationsPage extends StatelessWidget {
  const SchoolParentNotificationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final parent = FirebaseAuth.instance.currentUser?.uid;
    if (parent == null) return const Center(child: Text('Sesi berakhir.'));
    final db = FirebaseFirestore.instance;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      AppHeader(title: 'Notifikasi', subtitle: 'Pembaruan anak · real-time dalam aplikasi'),
      const SizedBox(height: 12),
      const _AttendanceNotice('Riwayat pembaruan terakhir setiap catatan. Perubahan status atau koreksi akan muncul kembali sebagai belum dibaca.'),
      _AttendanceQuery(query: db.collection('student_parent_links').where('parentUid', isEqualTo: parent), builder: (links) {
        final children = links.map((doc) => doc.data()['studentUid']).whereType<String>().toSet().toList()..sort();
        if (children.isEmpty) return const _AttendanceNotice('Belum ada anak terhubung. Hubungi Admin.');
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final child in children) _AttendanceDocument(key: ValueKey(child), ref: db.collection('users').doc(child),
            unavailable: const _AttendanceNotice('Relasi anak tidak aktif atau akses telah dicabut.'),
            builder: (profile) => profile == null || profile['role'] != 'siswa' || profile['isActive'] != true
              ? const _AttendanceNotice('Profil anak tidak aktif.')
              : _ChildNoticeFeed(key: ValueKey('$parent:$child'), parent: parent, child: child, name: '${profile['name'] ?? 'Siswa'}')),
        ]);
      }),
    ]));
  }
}

class _ChildNoticeFeed extends StatelessWidget {
  const _ChildNoticeFeed({super.key, required this.parent, required this.child, required this.name});
  final String parent, child, name;
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    Query<Map<String,dynamic>> q(String collection) => db.collection(collection).where('studentUid', isEqualTo: child);
    final marker = db.collection('notification_reads').doc(parent).collection('children').doc(child);
    return _AttendanceQuery(query: q('attendance'), builder: (attendance) =>
      _AttendanceQuery(query: q('violations'), builder: (violations) =>
        _AttendanceQuery(query: q('achievements'), builder: (achievements) =>
          _AttendanceDocument(ref: marker, builder: (read) => _ChildNoticeList(
            key: ValueKey('$parent:$child'), name: name, marker: marker,
            seenThrough: read?['seenThrough'] is Timestamp ? read!['seenThrough'] as Timestamp : null,
            events: _schoolNoticeEvents(attendance, violations, achievements),
          )))));
  }
}

class _ChildNoticeList extends StatefulWidget {
  const _ChildNoticeList({super.key, required this.name, required this.marker, required this.seenThrough, required this.events});
  final String name;
  final DocumentReference<Map<String,dynamic>> marker;
  final Timestamp? seenThrough;
  final List<_SchoolNoticeEvent> events;
  @override
  State<_ChildNoticeList> createState() => _ChildNoticeListState();
}
class _ChildNoticeListState extends State<_ChildNoticeList> {
  bool saving = false;
  bool unreadOnly = false;
  bool unread(_SchoolNoticeEvent event) => widget.seenThrough == null || _compareNoticeTime(event.changedAt, widget.seenThrough!) > 0;
  Future<void> markRead() async {
    if (saving || widget.events.isEmpty || !widget.events.any(unread)) return;
    final through = widget.events.first.changedAt;
    setState(() => saving = true);
    try {
      // Transaction avoids moving the cursor backwards from another device.
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final current = await transaction.get(widget.marker);
        final previous = current.data()?['seenThrough'];
        if (previous is Timestamp && _compareNoticeTime(previous, through) >= 0) return;
        transaction.set(widget.marker, {'seenThrough': through, 'updatedAt': FieldValue.serverTimestamp()});
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status baca tersimpan.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status baca gagal disimpan. Periksa akses dan koneksi.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final count = widget.events.where(unread).length;
    final visible = unreadOnly ? widget.events.where(unread).toList() : widget.events;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.name, style: Theme.of(context).textTheme.titleLarge),
        Text('$count belum dibaca · ${widget.events.length} pembaruan'),
        const SizedBox(height: 8),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Hanya belum dibaca'), value: unreadOnly, onChanged: (v) => setState(() => unreadOnly = v)),
        OutlinedButton.icon(onPressed: count == 0 || saving ? null : markRead, icon: const Icon(Icons.done_all), label: Text(saving ? 'Menyimpan...' : 'Tandai semua dibaca')),
      ]))),
      if (visible.isEmpty) const _AttendanceNotice('Tidak ada pembaruan untuk ditampilkan.'),
      for (final event in visible) Card(key: ValueKey(event.key), child: ListTile(
        leading: Icon(event.icon, color: const Color(0xFF087568)),
        title: Text(event.title), subtitle: Text(event.detail),
        trailing: unread(event) ? const Icon(Icons.circle, color: Color(0xFF087568), size: 12, semanticLabel: 'Belum dibaca') : const Icon(Icons.done, semanticLabel: 'Dibaca'),
      )),
      const SizedBox(height: 18),
    ]);
  }
}

// Contact information stays admin-only; teachers get no new phone access.
class _AdminParentWhatsApp extends StatefulWidget {
  const _AdminParentWhatsApp();
  @override
  State<_AdminParentWhatsApp> createState() => _AdminParentWhatsAppState();
}
class _AdminParentWhatsAppState extends State<_AdminParentWhatsApp> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Card(child: ExpansionTile(
      leading: const Icon(Icons.chat_outlined, color: Color(0xFF087568)),
      title: const Text('WhatsApp Orang Tua'),
      subtitle: const Text('Pesan pengingat manual · Admin'),
      onExpansionChanged: (v) => setState(() => expanded = v),
      children: [if (expanded) Padding(padding: const EdgeInsets.all(12), child:
        _AttendanceQuery(query: db.collection('users'), builder: (users) =>
          _AttendanceQuery(query: db.collection('student_parent_links'), builder: (links) =>
            _AttendanceQuery(query: db.collection('parents'), builder: (parents) {
              final active = {for (final user in users) if (user.data()['isActive'] == true) user.id: user.data()};
              final phones = {for (final parent in parents) parent.id: '${parent.data()['phone'] ?? ''}'};
              final children = <String, Set<String>>{};
              for (final link in links) {
                final parent = link.data()['parentUid'];
                final child = link.data()['studentUid'];
                if (parent is! String || child is! String || active[parent]?['role'] != 'orangtua' || active[child]?['role'] != 'siswa') continue;
                children.putIfAbsent(parent, () => <String>{}).add('${active[child]?['name'] ?? 'Siswa'}');
              }
              final ids = children.keys.toList()..sort((a,b) => '${active[a]?['name']}'.compareTo('${active[b]?['name']}'));
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const _AttendanceNotice('Pastikan nomor benar dan orang tua menyetujui komunikasi sekolah melalui WhatsApp. Pesan tidak berisi nama siswa, pelanggaran, skor atau data pribadi anak.'),
                if (ids.isEmpty) const _AttendanceNotice('Belum ada relasi orang tua aktif.'),
                for (final parent in ids) _ParentWhatsAppContact(key: ValueKey('$parent:${phones[parent]}'),
                  name: '${active[parent]?['name'] ?? 'Wali'}', children: children[parent]!.join(', '), phone: phones[parent] ?? ''),
              ]);
            })))),
      ],
    ));
  }
}
class _ParentWhatsAppContact extends StatefulWidget {
  const _ParentWhatsAppContact({super.key, required this.name, required this.children, required this.phone});
  final String name, children, phone;
  @override
  State<_ParentWhatsAppContact> createState() => _ParentWhatsAppContactState();
}
class _ParentWhatsAppContactState extends State<_ParentWhatsAppContact> {
  bool consent = false;
  bool opening = false;
  Future<void> open(Uri uri) async {
    if (!consent || opening) return;
    setState(() => opening = true);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(opened
        ? 'Lanjutkan di WhatsApp. Pesan belum dikirim.' : 'WhatsApp tidak dapat dibuka.')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')));
    } finally {
      if (mounted) setState(() { opening = false; consent = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    final uri = parentReminderUri(widget.phone);
    return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.name, style: Theme.of(context).textTheme.titleMedium),
      Text('Anak terhubung: ${widget.children}'),
      Text(uri == null ? 'Nomor belum valid. Perbarui profil orang tua di Data Sekolah.' : '+${whatsappNumber(widget.phone)}'),
      if (uri != null) ...[
        const SizedBox(height: 8), const Text(parentReminderMessage),
        CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Nomor benar dan persetujuan komunikasi telah diperoleh'), value: consent, onChanged: opening ? null : (v) => setState(() => consent = v ?? false)),
        FilledButton.icon(onPressed: consent && !opening ? () => open(uri) : null, icon: const Icon(Icons.chat), label: const Text('Buka WhatsApp')),
      ],
    ])));
  }
}
