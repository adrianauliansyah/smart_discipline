import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_discipline/ui/discipline_theme.dart';
import 'package:smart_discipline/widgets/main.dart' as active;

void main() {
  testWidgets('Welcome and Firebase login validation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const active.SmartDisciplineApp());
    await tester.pumpAndSettle();
    expect(find.text('Smart Discipline'), findsOneWidget);
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Lanjutkan dengan Google'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Email dan password wajib diisi.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Registration and password reset forms are accessible',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const active.SmartDisciplineApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    await tester.ensureVisible(find.text('Kembali ke Login'));
    await tester.tap(find.text('Kembali ke Login'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Lupa Password'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Lanjutkan dengan Google'), findsNothing);
    await tester.ensureVisible(find.text('Kirim Tautan Reset'));
    await tester.tap(find.text('Kirim Tautan Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final role in ['Guru', 'Siswa', 'Orang Tua', 'Admin']) {
    testWidgets('$role: mobile tabs keep rendering', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
        theme: DisciplineTheme.light,
        home: active.MainShell(role: role, username: 'Demo'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard $role'), findsOneWidget);
      final count = role == 'Admin' ? 5 : 4;
      final destinations = find.byType(NavigationDestination);
      expect(destinations, findsNWidgets(count));
      for (var i = 1; i < count; i++) {
        await tester.tap(destinations.at(i));
        await tester.pumpAndSettle();
        expect(
            tester
                .widget<NavigationBar>(find.byType(NavigationBar))
                .selectedIndex,
            i);
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Profil Saya'), findsOneWidget);
    });
  }

  testWidgets('Desktop navigation adapts without replacing MainShell state',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: DisciplineTheme.light,
      home: const active.MainShell(role: 'Admin', username: 'Demo'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.widgetWithText(ListTile, 'Pengguna'));
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpAndSettle();
    expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1);
    expect(tester.takeException(), isNull);
  });
}
