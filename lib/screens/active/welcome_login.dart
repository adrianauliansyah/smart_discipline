part of '../../widgets/main.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void openLogin(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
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
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 96, height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.mint, borderRadius: BorderRadius.circular(28),
                            boxShadow: const [BoxShadow(color: Color(0x408DE5C5), blurRadius: 30, offset: Offset(0, 8))],
                          ),
                          child: const Icon(Icons.school_rounded, size: 52, color: AppColors.heroStart),
                        ),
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
                          OutlinedButton(onPressed: () => openLogin(context), child: const Text('Sign Up')),
                          TextButton(onPressed: () => openLogin(context), child: const Text('Forgot Password?')),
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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedRole = 'Guru';
  bool obscurePassword = true;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Login pada tahap ini masih berupa mode demo lokal.
  // Integrasi autentikasi dan pemeriksaan role perlu dilakukan melalui backend.
  void login() {
    if (usernameController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username dan password wajib diisi.'),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainShell(
          role: selectedRole,
          username: usernameController.text.trim(),
        ),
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
                        Container(
                          width: 58, height: 58,
                          decoration: DisciplineSurfaces.hero(radius: 18),
                          child: const Icon(Icons.school_rounded, color: Colors.white, size: 30),
                        ),
                        const SizedBox(height: 20),
                        const Text('Welcome', style: TextStyle(fontSize: 30, letterSpacing: -1, fontWeight: FontWeight.w900, color: AppColors.dark)),
                        const SizedBox(height: 6),
                        const Text('Sign in to Smart Discipline', style: TextStyle(fontSize: 14, color: AppColors.muted)),
                        const SizedBox(height: 12),
                        const Row(children: [Icon(Icons.shield_outlined, size: 16, color: AppColors.mintDark), SizedBox(width: 7), Expanded(child: Text('Ruang monitoring sekolah', style: TextStyle(fontSize: 12, color: AppColors.mintDark, fontWeight: FontWeight.w700)))]),
                        const SizedBox(height: 25),
                          const _FieldLabel('Username Or Email'),
                          const SizedBox(height: 10),

                          TextField(
                            controller: usernameController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: 'example@email.com',
                              prefixIcon: Icon(
                                Icons.mail_outline_rounded,
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          const _FieldLabel('Password'),
                          const SizedBox(height: 10),

                          TextField(
                            controller: passwordController,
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

                          const _FieldLabel('Login Sebagai'),
                          const SizedBox(height: 10),

                          DropdownButtonFormField<String>(
                            initialValue: selectedRole,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                              ),
                            ),
                            items: const [
                              'Guru',
                              'Siswa',
                              'Orang Tua',
                              'Admin',
                            ].map((item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(item),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  selectedRole = value;
                                });
                              }
                            },
                          ),

                          const SizedBox(height: 35),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: login,
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Log In'),
                            ),
                          ),

                          Center(
                            child: TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Hubungi administrator sekolah '
                                      'untuk bantuan password.',
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Forgot Password?'),
                            ),
                          ),

                          const SizedBox(height: 15),

                          Center(
                            child: TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SplashScreen(),
                                  ),
                                );
                              },
                              child: const Text('Back to Welcome'),
                            ),
                          ),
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
