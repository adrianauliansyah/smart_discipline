part of '../../widgets/main.dart';

// Only the production login route enters this gate. Standalone widget tests
// can still render MainShell without connecting to a Firebase project.
class DisciplineSessionGate extends StatefulWidget {
  const DisciplineSessionGate({super.key, required this.role, required this.username});
  final String role;
  final String username;

  @override
  State<DisciplineSessionGate> createState() => _DisciplineSessionGateState();
}

class _DisciplineSessionGateState extends State<DisciplineSessionGate> {
  late final String? uid;
  late final Stream<User?> authChanges;
  late final Stream<DocumentSnapshot<Map<String, dynamic>>>? profileChanges;
  bool leaving = false;
  static const roles = {'Admin': 'admin', 'Guru': 'guru', 'Siswa': 'siswa', 'Orang Tua': 'orangtua'};

  @override
  void initState() {
    super.initState();
    uid = FirebaseAuth.instance.currentUser?.uid;
    authChanges = FirebaseAuth.instance.idTokenChanges();
    final currentUid = uid;
    profileChanges = currentUid == null ? null : FirebaseFirestore.instance
        .collection('users').doc(currentUid).snapshots(includeMetadataChanges: true);
  }

  Future<void> leave() async {
    if (leaving) return;
    setState(() => leaving = true);
    try {
      await DisciplineAuth.logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DisciplineAuth.message(error))));
    } finally {
      if (mounted) setState(() => leaving = false);
    }
  }

  Widget locked(String message, {bool loading = false}) => Scaffold(
    body: SafeArea(child: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (loading) const CircularProgressIndicator() else const Icon(Icons.lock_outline, size: 42),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: leaving ? null : leave, child: const Text('Kembali ke Login')),
      ]),
    ))),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: authChanges,
    builder: (context, auth) {
      if (auth.hasError) return locked('Sesi tidak dapat diperiksa. Silakan login ulang.');
      if (auth.connectionState == ConnectionState.waiting) return locked('Memeriksa sesi...', loading: true);
      final user = auth.data;
      if (user == null) return locked('Sesi sudah berakhir. Silakan kembali ke halaman login.');
      if (user.uid != uid || !user.emailVerified || profileChanges == null) {
        return locked('Sesi berubah atau email belum terverifikasi. Silakan login ulang.');
      }
      return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: profileChanges,
        builder: (context, profile) {
          if (profile.hasError) return locked('Akses profil tidak tersedia. Silakan login ulang.');
          final doc = profile.data;
          if (doc == null || doc.metadata.isFromCache || doc.metadata.hasPendingWrites) {
            return locked('Memeriksa akses dari server. Pastikan internet aktif.', loading: true);
          }
          final data = doc.data();
          if (data == null || data['isActive'] != true || data['role'] != roles[widget.role]) {
            return locked('Hak akses berubah atau akun dinonaktifkan. Silakan login ulang.');
          }
          return MainShell(role: widget.role, username: widget.username, authenticatedSession: true);
        },
      );
    },
  );
}
