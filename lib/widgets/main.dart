import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:smart_discipline/services/notification_helpers.dart';
import 'package:smart_discipline/services/school_activity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_discipline/screens/admin/user_management_page.dart';
import 'package:smart_discipline/screens/admin/school_data_page.dart';
import 'package:smart_discipline/services/discipline_auth.dart';
import 'package:smart_discipline/services/attendance_math.dart';
import 'package:smart_discipline/services/discipline_score.dart';
import 'package:smart_discipline/shared/smart_deciplane_shared.dart';
import 'package:smart_discipline/screens/admin/admin_smart_deciplane.dart';
import 'package:smart_discipline/ui/discipline_theme.dart';
import 'package:smart_discipline/ui/discipline_surfaces.dart';
import 'package:smart_discipline/ui/discipline_motion.dart';
import 'package:smart_discipline/ui/discipline_layout.dart';

part '../screens/active/welcome_login.dart';
part '../screens/active/main_shell.dart';
part '../screens/active/session_gate.dart';
part '../screens/active/teacher_pages.dart';
part '../screens/active/attendance_page.dart';
part '../screens/active/violation_page.dart';
part '../screens/active/achievement_page.dart';
part '../screens/active/notification_page.dart';
part '../screens/active/activity_page.dart';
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
