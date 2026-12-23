import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../shared/smart_deciplane_shared.dart';
import '../../ui/discipline_surfaces.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key, required this.enabled});
  final bool enabled;

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  static const roles = {'guru': 'Guru', 'siswa': 'Siswa', 'orangtua': 'Orang Tua'};
  late final Stream<QuerySnapshot<Map<String, dynamic>>>? users;
  String filter = 'all';
  String search = '';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    users = widget.enabled ? FirebaseFirestore.instance.collection('users')
        .snapshots(includeMetadataChanges: true) : null;
  }

  String status(Map<String, dynamic> data) => data['role'] == 'pending'
      ? 'pending' : data['isActive'] == true ? 'active' : 'inactive';

  String statusLabel(Map<String, dynamic> data) => switch (status(data)) {
    'pending' => 'Menunggu persetujuan',
    'active' => 'Aktif',
    _ => 'Nonaktif',
  };

  String roleLabel(Object? role) => role == 'admin' ? 'Admin' : role == 'pending'
      ? 'Belum ditentukan' : roles[role] ?? 'Tidak valid';

  void notice(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> edit(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    if (saving) return;
    final original = doc.data();
    if (original['role'] == 'admin') return;
    String? role = roles.containsKey(original['role']) ? original['role'] as String : null;
    bool active = original['role'] == 'pending' || original['isActive'] == true;
    final result = await showDialog<({String role, bool active})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, update) => AlertDialog(
        title: Text(original['role'] == 'pending' ? 'Setujui pengguna' : 'Kelola hak akses'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${original['name'] ?? '-'}'),
            Text('${original['email'] ?? '-'}', style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            const Text('Pastikan identitas dan hubungan pengguna dengan sekolah sudah diperiksa.'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: role,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Pilih role'),
              items: [for (final entry in roles.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value))],
              onChanged: (value) => update(() => role = value),
            ),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Akun aktif'),
              value: active, onChanged: (value) => update(() => active = value)),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(onPressed: role == null ? null : () => Navigator.pop(dialogContext, (role: role!, active: active)),
            child: const Text('Simpan')),
        ],
      )),
    );
    if (!mounted || result == null) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) { notice('Sesi berakhir. Login kembali.'); return; }
    setState(() => saving = true);
    try {
      await FirebaseFirestore.instance.runTransaction<void>((tx) async {
        final current = await tx.get(doc.reference);
        final data = current.data();
        if (data == null || data['role'] == 'admin' || data['role'] != original['role'] ||
            data['isActive'] != original['isActive'] || data['updatedAt'] != original['updatedAt']) {
          throw StateError('Data sudah berubah. Buka kembali pengguna.');
        }
        // Read before writing. Do not reset an existing school profile or score.
        final db = FirebaseFirestore.instance;
        final collection = switch (result.role) {
          'siswa' => 'students',
          'guru' => 'teachers',
          _ => 'parents',
        };
        final schoolRef = db.collection(collection).doc(doc.id);
        final schoolProfile = await tx.get(schoolRef);
        if (!schoolProfile.exists) {
          final defaults = switch (result.role) {
            'siswa' => <String, dynamic>{'nis': '', 'classId': '', 'score': 100},
            'guru' => <String, dynamic>{'nip': '', 'subject': ''},
            _ => <String, dynamic>{'phone': ''},
          };
          tx.set(schoolRef, {
            ...defaults, 'updatedAt': FieldValue.serverTimestamp(), 'updatedBy': uid,
          });
        }
        tx.update(doc.reference, {
          'role': result.role,
          'isActive': result.active,
          'updatedBy': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      notice('Hak akses berhasil disimpan.');
    } on FirebaseException catch (e) {
      notice('Perubahan gagal (${e.code}). Periksa koneksi dan hak akses.');
    } catch (_) {
      notice('Data berubah atau tidak tersedia. Buka kembali pengguna.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget stat(String label, int value) => Expanded(child: Container(
    padding: const EdgeInsets.all(12), decoration: DisciplineSurfaces.card(radius: 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      const SizedBox(height: 5),
      Text('$value', style: const TextStyle(color: AppColors.dark, fontSize: 23, fontWeight: FontWeight.w900)),
    ]),
  ));

  Widget account(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final protected = data['role'] == 'admin';
    final name = '${data['name'] ?? 'Tanpa nama'}';
    final label = statusLabel(data);
    final color = status(data) == 'active' ? AppColors.mintDark : status(data) == 'pending' ? Colors.orange.shade900 : AppColors.red;
    return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
      decoration: DisciplineSurfaces.card(radius: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          UserAvatar(name: name, size: 44), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text('${data['email'] ?? '-'}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          ])),
        ]),
        const SizedBox(height: 12),
        Text('Role: ${roleLabel(data['role'])}'),
        if (protected) const Text('Admin dilindungi. Kelola melalui Firebase Console.', style: TextStyle(color: AppColors.muted, fontSize: 12))
        else ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: saving ? null : () => edit(doc),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: Text(data['role'] == 'pending' ? 'Pilih role dan setujui' : 'Kelola akun')),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(child: !widget.enabled
    ? const Padding(padding: EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppHeader(title: 'Manajemen Pengguna', subtitle: 'Pratinjau UI'),
        SizedBox(height: 12), Text('Login sebagai admin aktif untuk membaca data Firebase.'),
      ]))
    : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: users,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Akses data ditolak atau koneksi bermasalah. Periksa Security Rules dan login admin.')));
        final result = snapshot.data;
        if (result == null || result.metadata.isFromCache || result.metadata.hasPendingWrites) {
          return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(height: 12), Text('Memuat data pengguna dari server...')]));
        }
        final docs = result.docs.toList()..sort((a,b) {
          final pending = (status(a.data()) == 'pending' ? 0 : 1).compareTo(status(b.data()) == 'pending' ? 0 : 1);
          return pending != 0 ? pending : '${a.data()['name']}'.toLowerCase().compareTo('${b.data()['name']}'.toLowerCase());
        });
        final shown = docs.where((doc) {
          final data = doc.data();
          final matches = '${data['name']} ${data['email']}'.toLowerCase().contains(search);
          return matches && (filter == 'all' || status(data) == filter || data['role'] == filter);
        }).toList();
        return ListView(padding: const EdgeInsets.all(20), children: [
          const AppHeader(title: 'Manajemen Pengguna', subtitle: 'Persetujuan akun dan hak akses Firebase'),
          const SizedBox(height: 16),
          Row(children: [stat('Total akun', docs.length), const SizedBox(width: 8),
            stat('Menunggu', docs.where((d) => status(d.data()) == 'pending').length), const SizedBox(width: 8),
            stat('Aktif', docs.where((d) => status(d.data()) == 'active').length)]),
          const SizedBox(height: 16),
          TextField(onChanged: (value) => setState(() => search = value.trim().toLowerCase()),
            decoration: const InputDecoration(hintText: 'Cari nama atau email', prefixIcon: Icon(Icons.search))),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final entry in const {'all': 'Semua', 'pending': 'Menunggu', 'active': 'Aktif', 'inactive': 'Nonaktif', 'guru': 'Guru', 'siswa': 'Siswa', 'orangtua': 'Orang Tua'}.entries)
              ChoiceChip(label: Text(entry.value), selected: filter == entry.key, onSelected: (_) => setState(() => filter = entry.key)),
          ]),
          const SizedBox(height: 16),
          if (saving) const LinearProgressIndicator(),
          if (shown.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Tidak ada pengguna pada kategori ini.')),
          for (final doc in shown) account(doc),
        ]);
      },
    ));
}
