import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../shared/smart_deciplane_shared.dart';
import '../../ui/discipline_surfaces.dart';
import '../../services/discipline_score.dart';

// Admin master-data management. Displayed score is derived from confirmed violation records.
class SchoolDataPage extends StatefulWidget {
  const SchoolDataPage({super.key});
  @override
  State<SchoolDataPage> createState() => _SchoolDataPageState();
}

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;
typedef _Data = Map<String, List<_Doc>>;

class _SchoolDataPageState extends State<SchoolDataPage> {
  static const sections = {
    'students': 'Siswa', 'teachers': 'Guru', 'parents': 'Orang Tua',
    'classes': 'Kelas', 'student_parent_links': 'Relasi keluarga',
    'class_teacher_links': 'Guru pengajar',
  };
  static const roles = {'students': 'siswa', 'teachers': 'guru', 'parents': 'orangtua'};
  late final Map<String, Stream<QuerySnapshot<Map<String, dynamic>>>> streams;
  String section = 'students';
  String search = '';
  bool saving = false;
  FirebaseFirestore get db => FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    streams = {for (final c in ['users', ...sections.keys, 'violations']) c: db.collection(c).snapshots(includeMetadataChanges: true)};
  }

  Map<String, dynamic>? dataOf(_Data all, String c, String id) {
    for (final d in all[c] ?? <_Doc>[]) {
      if (d.id == id) return d.data();
    }
    return null;
  }
  String label(_Data all, String c, String id) {
    if (id.isEmpty) return 'Belum ditentukan';
    return '${dataOf(all, c, id)?['name'] ?? 'Data tidak tersedia'}';
  }
  bool activeRole(_Data all, String id, String role) {
    final u = dataOf(all, 'users', id);
    return u?['role'] == role && u?['isActive'] == true;
  }
  List<_Doc> accounts(_Data all, String role, {bool activeOnly = false}) =>
      all['users']!.where((d) => d.data()['role'] == role && (!activeOnly || d.data()['isActive'] == true)).toList()
        ..sort((a, b) => '${a.data()['name']}'.compareTo('${b.data()['name']}'));
  Map<String, String> options(_Data all, String role) => {
    for (final u in accounts(all, role, activeOnly: true)) u.id: '${u.data()['name']} (${u.data()['email']})',
  };
  Map<String, String> classOptions(_Data all) => {for (final c in all['classes']!) c.id: '${c.data()['name']} · ${c.data()['schoolYear']}'};

  void notice(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
  Future<void> write(Future<void> Function(String uid) action) async {
    if (saving) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) { notice('Sesi berakhir. Login kembali.'); return; }
    setState(() => saving = true);
    try {
      await action(uid);
      notice('Perubahan berhasil disimpan.');
    } on FirebaseException catch (e) {
      notice('Perubahan gagal (${e.code}). Periksa akses, data dan koneksi.');
    } catch (_) {
      notice('Data berubah atau tidak tersedia. Buka kembali formulir.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
  Map<String, dynamic> audit(String uid) => {'updatedBy': uid, 'updatedAt': FieldValue.serverTimestamp()};

  Future<void> editProfile(_Data all, String c, _Doc user) async {
    if (saving) return;
    final old = dataOf(all, c, user.id) ?? <String, dynamic>{};
    final fields = switch (c) {
      'students' => {'nis': 'NIS (maks. 40 karakter)'},
      'teachers' => {'nip': 'NIP (maks. 40 karakter)', 'subject': 'Mata pelajaran'},
      _ => {'phone': 'Nomor WhatsApp (opsional)'},
    };
    final result = await showDialog<Map<String, String>>(context: context, builder: (_) => _SchoolForm(
      title: 'Lengkapi ${sections[c]}', subtitle: '${user.data()['name']} · ${user.data()['email']}',
      fields: fields, initial: {for (final k in fields.keys) k: '${old[k] ?? ''}', 'classId': '${old['classId'] ?? ''}'},
      choices: c == 'students' ? {'classId': ('Kelas', {'': 'Belum ditentukan', ...classOptions(all)})} : const {},
    ));
    if (!mounted || result == null) return;
    await write((uid) => db.runTransaction<void>((tx) async {
      final account = await tx.get(user.reference);
      final ref = db.collection(c).doc(user.id);
      final current = await tx.get(ref);
      if (account.data()?['role'] != roles[c] || current.data()?['updatedAt'] != old['updatedAt']) {
        throw StateError('Data berubah');
      }
      final values = <String, dynamic>{...result, ...audit(uid)};
      if (c == 'students' && !current.exists) values['score'] = 100;
      tx.set(ref, values, SetOptions(merge: true));
    }));
  }

  Future<void> editClass(_Data all, [_Doc? original]) async {
    if (saving) return;
    final old = original?.data() ?? <String, dynamic>{};
    final result = await showDialog<Map<String, String>>(context: context, builder: (_) => _SchoolForm(
      title: original == null ? 'Tambah kelas' : 'Edit kelas',
      fields: const {'name': 'Nama kelas', 'schoolYear': 'Tahun ajaran (contoh 2026/2027)'},
      requiredFields: const {'name', 'schoolYear'},
      initial: {for (final k in ['name', 'schoolYear', 'homeroomTeacherUid']) k: '${old[k] ?? ''}'},
      choices: {'homeroomTeacherUid': ('Wali kelas', {'': 'Belum ditentukan', ...options(all, 'guru')})},
    ));
    if (!mounted || result == null) return;
    await write((uid) => db.runTransaction<void>((tx) async {
      final ref = original?.reference ?? db.collection('classes').doc();
      final current = await tx.get(ref);
      if (current.data()?['updatedAt'] != old['updatedAt'] || (original != null && !current.exists)) throw StateError('Data berubah');
      tx.set(ref, {...result, ...audit(uid)});
    }));
  }

  Future<void> addLink(_Data all, {required bool family}) async {
    if (saving) return;
    final first = family ? options(all, 'siswa') : classOptions(all);
    final second = family ? options(all, 'orangtua') : options(all, 'guru');
    if (first.isEmpty || second.isEmpty) { notice('Lengkapi kelas atau akun aktif yang diperlukan dahulu.'); return; }
    final aKey = family ? 'studentUid' : 'classId';
    final bKey = family ? 'parentUid' : 'teacherUid';
    final result = await showDialog<Map<String, String>>(context: context, builder: (_) => _SchoolForm(
      title: family ? 'Hubungkan siswa dan orang tua' : 'Tugaskan guru pengajar',
      fields: const {}, initial: const {}, requiredFields: {aKey, bKey, if (family) 'relationship'},
      choices: {aKey: (family ? 'Siswa' : 'Kelas', first), bKey: (family ? 'Orang tua' : 'Guru', second),
        if (family) 'relationship': ('Hubungan', {'ayah': 'Ayah', 'ibu': 'Ibu', 'wali': 'Wali'})},
    ));
    if (!mounted || result == null) return;
    final id = '${result[aKey]}~${result[bKey]}';
    await write((uid) async {
      final ref = db.collection(family ? 'student_parent_links' : 'class_teacher_links').doc(id);
      await db.runTransaction<void>((tx) async {
        if ((await tx.get(ref)).exists) throw StateError('Relasi sudah ada');
        tx.set(ref, {...result, ...audit(uid)});
      });
    });
  }

  Future<void> removeLink(_Doc link) async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Putuskan relasi?'), content: const Text('Hanya hubungan ini yang dihapus. Akun tetap tersedia.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Putuskan'))],
    ));
    if (!mounted || confirmed != true) return;
    await write((_) => link.reference.delete());
  }

  Widget panel(Widget child) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
    decoration: DisciplineSurfaces.card(radius: 20), child: child);
  Widget profileCard(_Data all, String c, _Doc u) {
    final p = dataOf(all, c, u.id);
    final name = '${u.data()['name'] ?? '-'}';
    final classId = '${p?['classId'] ?? ''}';
    final relatives = all['student_parent_links']!.where((l) {
      final d = l.data();
      return (c == 'students' ? d['studentUid'] == u.id : d['parentUid'] == u.id) &&
          activeRole(all, '${d['studentUid']}', 'siswa') && activeRole(all, '${d['parentUid']}', 'orangtua');
    });
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [UserAvatar(name: name, size: 44), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), Text('${u.data()['email'] ?? '-'}', style: const TextStyle(color: AppColors.muted)),
        Text(u.data()['isActive'] == true ? 'Akun aktif' : 'Akun nonaktif'),
      ])), if (c == 'students') Text('${DisciplineScore(all['violations']!.where((r) => r.data()['studentUid'] == u.id).map((r) => r.data())).score}/100', style: const TextStyle(color: AppColors.mintDark, fontWeight: FontWeight.w900, fontSize: 20))]),
      const SizedBox(height: 12),
      if (p == null) const Text('Profil sekolah belum disimpan. Lengkapi data untuk akun lama.'),
      if (c == 'students') ...[Text('NIS: ${p?['nis'] == null || p?['nis'] == '' ? 'Belum diisi' : p!['nis']}'), Text('Kelas: ${label(all, 'classes', classId)}')],
      if (c == 'teachers') ...[Text('NIP: ${p?['nip'] ?? '-'}'), Text('Mata pelajaran: ${p?['subject'] ?? '-'}'),
        Text('Wali kelas: ${all['classes']!.where((d) => d.data()['homeroomTeacherUid'] == u.id).map((d) => d.data()['name']).join(', ')}'),
        Text('Kelas diajar: ${all['class_teacher_links']!.where((d) => d.data()['teacherUid'] == u.id).map((d) => label(all, 'classes', '${d.data()['classId']}')).join(', ')}')],
      if (c == 'parents') Text('WhatsApp: ${p?['phone'] ?? '-'}'),
      if (c != 'teachers') ...[const SizedBox(height: 6), Text('${c == 'students' ? 'Orang tua' : 'Anak'}: ${relatives.isEmpty ? 'Belum terhubung' : relatives.map((l) => label(all, 'users', '${l.data()[c == 'students' ? 'parentUid' : 'studentUid']}')).join(', ')}')],
      const SizedBox(height: 10), OutlinedButton.icon(onPressed: saving ? null : () => editProfile(all, c, u), icon: const Icon(Icons.edit_outlined), label: const Text('Lengkapi / edit data')),
    ]));
  }
  Widget classCard(_Data all, _Doc d) {
    final x = d.data();
    final teacher = '${x['homeroomTeacherUid'] ?? ''}';
    final count = accounts(all, 'siswa', activeOnly: true).where((u) => dataOf(all, 'students', u.id)?['classId'] == d.id).length;
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${x['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)), Text('Tahun ajaran: ${x['schoolYear']}'),
      Text('Wali kelas: ${teacher.isEmpty ? 'Belum ditentukan' : '${label(all, 'users', teacher)}${activeRole(all, teacher, 'guru') ? '' : ' (perlu diperiksa)'}'}'), Text('$count siswa aktif'),
      const SizedBox(height: 10), OutlinedButton(onPressed: saving ? null : () => editClass(all, d), child: const Text('Edit kelas')),
    ]));
  }
  Widget linkCard(_Data all, _Doc d, bool family) {
    final x = d.data();
    final a = '${x[family ? 'studentUid' : 'classId']}';
    final b = '${x[family ? 'parentUid' : 'teacherUid']}';
    final valid = (family ? activeRole(all, a, 'siswa') : dataOf(all, 'classes', a) != null) && activeRole(all, b, family ? 'orangtua' : 'guru');
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(label(all, family ? 'users' : 'classes', a), style: const TextStyle(fontWeight: FontWeight.w800)),
      Text('${family ? 'Orang tua' : 'Guru'}: ${label(all, 'users', b)}'), if (family) Text('Hubungan: ${x['relationship']}'),
      Text(valid ? 'Relasi aktif' : 'Relasi tidak berlaku (role/status berubah)', style: TextStyle(color: valid ? AppColors.mintDark : AppColors.red)),
      const SizedBox(height: 10), OutlinedButton.icon(onPressed: saving ? null : () => removeLink(d), icon: const Icon(Icons.link_off), label: const Text('Putuskan relasi')),
    ]));
  }
  bool matches(String text) => text.toLowerCase().contains(search);
  Widget content(_Data all) {
    final family = section == 'student_parent_links';
    final role = roles[section];
    final List<Widget> cards;
    if (role != null) {
      cards = [for (final u in accounts(all, role)) if (matches('${u.data()['name']} ${u.data()['email']} ${dataOf(all, section, u.id)?['nis'] ?? ''}')) profileCard(all, section, u)];
    } else if (section == 'classes') {
      cards = [for (final d in all[section]!) if (matches('${d.data()['name']} ${d.data()['schoolYear']}')) classCard(all, d)];
    } else {
      cards = [for (final d in all[section]!) if (matches('${label(all, family ? 'users' : 'classes', '${d.data()[family ? 'studentUid' : 'classId']}')} ${label(all, 'users', '${d.data()[family ? 'parentUid' : 'teacherUid']}')}')) linkCard(all, d, family)];
    }
    return ListView(padding: const EdgeInsets.all(20), children: [
      const AppHeader(title: 'Data Sekolah', subtitle: 'Profil, kelas dan relasi • Firebase'), const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 4, children: [for (final e in sections.entries) ChoiceChip(label: Text(e.value), selected: section == e.key, onSelected: (_) => setState(() { section = e.key; search = ''; }))]),
      const SizedBox(height: 12), TextField(key: ValueKey(section), onChanged: (v) => setState(() => search = v.trim().toLowerCase()), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari data')),
      const SizedBox(height: 12),
      if (section == 'classes') FilledButton.icon(onPressed: saving ? null : () => editClass(all), icon: const Icon(Icons.add), label: const Text('Tambah kelas')),
      if (role == null && section != 'classes') FilledButton.icon(onPressed: saving ? null : () => addLink(all, family: family), icon: const Icon(Icons.link), label: Text(family ? 'Hubungkan siswa dan orang tua' : 'Tugaskan guru ke kelas')),
      if (role != null) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Akun muncul sesuai role saat ini. Untuk akun lama, lengkapi profil sekolah sekali.')),
      if (saving) const LinearProgressIndicator(), const SizedBox(height: 12),
      if (cards.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('Belum ada data yang sesuai.')),
      ...cards,
    ]);
  }
  Widget load(List<String> keys, int index, _Data all) {
    if (index == keys.length) return content(all);
    final key = keys[index];
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: streams[key], builder: (context, snapshot) {
      if (snapshot.hasError) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Data sekolah tidak dapat dibaca. Periksa koneksi, sesi Admin dan Security Rules terbaru.')));
      final s = snapshot.data;
      if (s == null || s.metadata.isFromCache || s.metadata.hasPendingWrites) return const Center(child: CircularProgressIndicator());
      return load(keys, index + 1, {...all, key: s.docs});
    });
  }
  @override
  Widget build(BuildContext context) => SafeArea(child: load(streams.keys.toList(), 0, {}));
}

// Local form state: controllers are owned and disposed by the dialog.
class _SchoolForm extends StatefulWidget {
  const _SchoolForm({required this.title, this.subtitle, required this.fields, required this.initial, this.choices = const {}, this.requiredFields = const {}});
  final String title;
  final String? subtitle;
  final Map<String, String> fields;
  final Map<String, String> initial;
  final Map<String, (String, Map<String, String>)> choices;
  final Set<String> requiredFields;
  @override
  State<_SchoolForm> createState() => _SchoolFormState();
}
class _SchoolFormState extends State<_SchoolForm> {
  final formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> controllers;
  late final Map<String, String?> chosen;
  @override
  void initState() {
    super.initState();
    controllers = {for (final k in widget.fields.keys) k: TextEditingController(text: widget.initial[k] ?? '')};
    chosen = {for (final e in widget.choices.entries) e.key: e.value.$2.containsKey(widget.initial[e.key]) ? widget.initial[e.key] : null};
  }
  @override
  void dispose() { for (final c in controllers.values) { c.dispose(); } super.dispose(); }
  int maxLen(String key) => switch (key) {'nis' || 'nip' => 40, 'phone' => 30, 'schoolYear' => 9, _ => 120};
  @override
  Widget build(BuildContext context) => AlertDialog(title: Text(widget.title), content: SizedBox(width: 480, child: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    if (widget.subtitle != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(widget.subtitle!)),
    for (final e in widget.fields.entries) Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(controller: controllers[e.key], decoration: InputDecoration(labelText: e.value), maxLength: maxLen(e.key), validator: (v) {
      final value = v?.trim() ?? '';
      if (widget.requiredFields.contains(e.key) && value.isEmpty) return 'Wajib diisi';
      if (e.key == 'schoolYear' && !RegExp(r'^\d{4}/\d{4}$').hasMatch(value)) return 'Format: 2026/2027';
      return null;
    })),
    for (final e in widget.choices.entries) Padding(padding: const EdgeInsets.only(bottom: 12), child: DropdownButtonFormField<String>(initialValue: chosen[e.key], isExpanded: true, decoration: InputDecoration(labelText: e.value.$1), items: [for (final o in e.value.$2.entries) DropdownMenuItem(value: o.key, child: Text(o.value, overflow: TextOverflow.ellipsis))], onChanged: (v) => setState(() => chosen[e.key] = v), validator: (v) => widget.requiredFields.contains(e.key) && (v == null || v.isEmpty) ? 'Wajib dipilih' : null)),
  ])))), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), FilledButton(onPressed: () {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(context, <String, String>{for (final e in controllers.entries) e.key: e.value.text.trim(), for (final e in chosen.entries) e.key: e.value ?? ''});
  }, child: const Text('Simpan'))]);
}
