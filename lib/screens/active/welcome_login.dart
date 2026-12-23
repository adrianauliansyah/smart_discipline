part of '../../widgets/main.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void openLogin(BuildContext context, {DisciplineAuthMode mode = DisciplineAuthMode.login}) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(mode: mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DisciplineBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: DisciplineReveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('SMART  /  DISCIPLINE', style: TextStyle(
                          color: AppColors.mint, fontSize: 12, letterSpacing: 2.2,
                          fontWeight: FontWeight.w800,
                        )),
                      ),
                      const SizedBox(height: 36),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: _SmartDisciplineBrandLogo(size: 96),
                      ),
                      const SizedBox(height: 26),
                      const Text('Smart Discipline', style: TextStyle(
                        fontSize: 40, height: 1.08, fontWeight: FontWeight.w900,
                        letterSpacing: -1.5, color: Colors.white,
                      )),
                      const SizedBox(height: 12),
                      const Text('Student Discipline Monitoring System', style: TextStyle(
                        color: AppColors.mint, fontSize: 14, fontWeight: FontWeight.w700,
                      )),
                      const SizedBox(height: 14),
                      const Text('Pantau kedisiplinan siswa dengan mudah, terarah, dan transparan.',
                        style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.65)),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: DisciplineSurfaces.card(radius: 26),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          const Text('Mulai sekarang', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.dark)),
                          const SizedBox(height: 7),
                          const Text('Masuk ke ruang monitoring sekolah.', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                          const SizedBox(height: 22),
                          ElevatedButton.icon(onPressed: () => openLogin(context), icon: const Icon(Icons.arrow_forward_rounded), label: const Text('Log In')),
                          const SizedBox(height: 10),
                          OutlinedButton(onPressed: () => openLogin(context, mode: DisciplineAuthMode.register), child: const Text('Sign Up')),
                          TextButton(onPressed: () => openLogin(context, mode: DisciplineAuthMode.reset), child: const Text('Forgot Password?')),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================
// 4. LOGIN SCREEN
// ======================================================

enum DisciplineAuthMode { login, register, reset }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.mode = DisciplineAuthMode.login});
  final DisciplineAuthMode mode;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  late DisciplineAuthMode mode;
  bool obscurePassword = true;
  bool busy = false;

  bool get registering => mode == DisciplineAuthMode.register;
  bool get resetting => mode == DisciplineAuthMode.reset;

  @override
  void initState() {
    super.initState();
    mode = widget.mode;
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void changeMode(DisciplineAuthMode next) {
    if (busy) return;
    setState(() {
      mode = next;
      passwordController.clear();
    });
  }

  Future<void> submit({bool google = false}) async {
    if (busy) return;
    final email = usernameController.text.trim();
    final password = passwordController.text;
    final name = nameController.text.trim();
    if (!google && (email.isEmpty || (!resetting && password.isEmpty))) {
      notice(resetting ? 'Email wajib diisi.' : 'Email dan password wajib diisi.');
      return;
    }
    if (!google && registering && (name.isEmpty || password.length < 8)) {
      notice('Isi nama lengkap dan password minimal 8 karakter.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    try {
      if (!google && resetting) {
        await DisciplineAuth.resetPassword(email);
        notice('Jika email terdaftar, tautan reset akan dikirim. Periksa inbox atau spam.');
      } else if (!google && registering) {
        await DisciplineAuth.register(name, email, password);
        if (!mounted) return;
        notice('Akun dibuat. Verifikasi email, lalu login sekali untuk mengirim permohonan kepada admin.');
        setState(() {
          mode = DisciplineAuthMode.login;
          passwordController.clear();
        });
      } else {
        final profile = google
            ? await DisciplineAuth.loginGoogle()
            : await DisciplineAuth.loginEmail(email, password);
        if (!mounted) return;
        passwordController.clear();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DisciplineSessionGate(role: profile.role, username: profile.name),
          ),
        );
      }
    } catch (error) {
      notice(DisciplineAuth.message(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DisciplineBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(22),
              child: DisciplineLoginLayout(
                child: DisciplineReveal(
                  child: Container(
                    padding: const EdgeInsets.all(26),
                    decoration: DisciplineSurfaces.card(radius: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SmartDisciplineBrandLogo(size: 58),
                        const SizedBox(height: 20),
                        Text(registering ? 'Buat Akun' : resetting ? 'Lupa Password' : 'Welcome', style: const TextStyle(fontSize: 30, letterSpacing: -1, fontWeight: FontWeight.w900, color: AppColors.dark)),
                        const SizedBox(height: 6),
                        Text(registering ? 'Daftarkan akun Smart Discipline' : resetting ? 'Pulihkan akses akun Anda' : 'Sign in to Smart Discipline', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                        const SizedBox(height: 12),
                        const Row(children: [Icon(Icons.shield_outlined, size: 16, color: AppColors.mintDark), SizedBox(width: 7), Expanded(child: Text('Ruang monitoring sekolah', style: TextStyle(fontSize: 12, color: AppColors.mintDark, fontWeight: FontWeight.w700)))]),
                        const SizedBox(height: 25),
                          if (registering) ...[
                            const _FieldLabel('Nama Lengkap'),
                            const SizedBox(height: 10),
                            TextField(
                              controller: nameController,
                              enabled: !busy,
                              decoration: const InputDecoration(
                                hintText: 'Nama lengkap Anda',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 22),
                          ],
                          const _FieldLabel('Email'),
                          const SizedBox(height: 10),

                          TextField(
                            controller: usernameController,
                            enabled: !busy,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: 'example@email.com',
                              prefixIcon: Icon(
                                Icons.mail_outline_rounded,
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          if (!resetting) ...[
                          const _FieldLabel('Password'),
                          const SizedBox(height: 10),

                          TextField(
                            controller: passwordController,
                            enabled: !busy,
                            obscureText: obscurePassword,
                            decoration: InputDecoration(
                              hintText: 'Masukkan password',
                              prefixIcon: const Icon(
                                Icons.lock_outline_rounded,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obscurePassword =
                                        !obscurePassword;
                                  });
                                },
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          ],
                          if (!resetting) ...[
                            const Row(children: [
                              Icon(Icons.verified_user_outlined, color: AppColors.mintDark),
                              SizedBox(width: 10),
                              Expanded(child: Text(
                                'Hak akses ditentukan oleh admin sekolah.',
                                style: TextStyle(color: AppColors.mintDark, fontSize: 12),
                              )),
                            ]),
                            const SizedBox(height: 22),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: busy ? null : () => submit(),
                              icon: busy
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.login_rounded),
                              label: Text(busy ? 'Memproses...' : registering ? 'Daftar Akun' : resetting ? 'Kirim Tautan Reset' : 'Log In'),
                            ),
                          ),
                          if (!resetting) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: busy ? null : () => submit(google: true),
                                icon: const Icon(Icons.account_circle_outlined),
                                label: const Text('Lanjutkan dengan Google'),
                              ),
                            ),
                          ],
                          Center(child: TextButton(
                            onPressed: busy ? null : () => changeMode(
                              mode == DisciplineAuthMode.login ? DisciplineAuthMode.register : DisciplineAuthMode.login,
                            ),
                            child: Text(mode == DisciplineAuthMode.login ? 'Sign Up' : 'Kembali ke Login'),
                          )),
                          if (mode == DisciplineAuthMode.login)
                            Center(child: TextButton(
                              onPressed: busy ? null : () => changeMode(DisciplineAuthMode.reset),
                              child: const Text('Forgot Password?'),
                            )),
                          const SizedBox(height: 15),
                          Center(child: TextButton(
                            onPressed: busy ? null : () {
                              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SplashScreen()));
                            },
                            child: const Text('Back to Welcome'),
                          )),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.dark,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// The same shield, graduation cap and checkmark as the launcher and web icons.
class _SmartDisciplineBrandLogo extends StatelessWidget {
  const _SmartDisciplineBrandLogo({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo Smart Discipline',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: const _SmartDisciplineBrandPainter(),
      ),
    );
  }
}

class _SmartDisciplineBrandPainter extends CustomPainter {
  const _SmartDisciplineBrandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120, size.height / 120);
    final background = Paint()..color = const Color(0xFF244D4A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 120, 120), const Radius.circular(27)),
      background,
    );
    final shield = Path()
      ..moveTo(60, 17)
      ..lineTo(96, 31)
      ..lineTo(96, 64)
      ..quadraticBezierTo(96, 88, 60, 106)
      ..quadraticBezierTo(24, 88, 24, 64)
      ..lineTo(24, 31)
      ..close();
    canvas.drawPath(shield, Paint()..color = const Color(0xFF39776B));
    canvas.drawPath(shield, Paint()
      ..color = const Color(0xFFD5E9E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round);
    final white = Paint()..color = Colors.white;
    final cap = Path()
      ..moveTo(32, 46)
      ..lineTo(60, 32)
      ..lineTo(88, 46)
      ..lineTo(60, 60)
      ..close()
      ..moveTo(42, 54)
      ..lineTo(42, 65)
      ..quadraticBezierTo(60, 78, 78, 65)
      ..lineTo(78, 54)
      ..lineTo(60, 64)
      ..close();
    canvas.drawPath(cap, white);
    canvas.drawLine(const Offset(87, 46), const Offset(87, 65), Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round);
    final check = Path()
      ..moveTo(49, 83)
      ..lineTo(57, 91)
      ..lineTo(73, 76);
    canvas.drawPath(check, Paint()
      ..color = const Color(0xFFC7F4DA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SmartDisciplineBrandPainter oldDelegate) => false;
}
