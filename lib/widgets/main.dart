import 'package:flutter/material.dart';
import 'package:smart_discipline/shared/smart_deciplane_shared.dart';
import 'package:smart_discipline/screens/admin/admin_smart_deciplane.dart';
import 'package:smart_discipline/ui/discipline_theme.dart';
import 'package:smart_discipline/ui/discipline_surfaces.dart';
import 'package:smart_discipline/ui/discipline_motion.dart';
import 'package:smart_discipline/ui/discipline_layout.dart';

part '../screens/active/welcome_login.dart';
part '../screens/active/main_shell.dart';
part '../screens/active/teacher_pages.dart';
part '../screens/active/parent_pages.dart';
part '../screens/active/student_pages.dart';
part '../screens/active/profile_page.dart';


// Entry point UI; fitur lama tetap berada dalam library ini melalui part.

class SmartDisciplineApp extends StatelessWidget {
  const SmartDisciplineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Discipline',
      theme: DisciplineTheme.light,
      home: const SplashScreen(),
    );
  }
}
