import 'package:flutter/material.dart';
import '../ui/discipline_colors.dart';
import '../ui/discipline_surfaces.dart';
import '../ui/discipline_motion.dart';
export '../ui/discipline_colors.dart';

// File bersama untuk model, data contoh, warna, dan widget yang dipakai
// oleh main.dart serta modul Admin.

class ViolationRecord {
  final String student;
  final String studentClass;
  final String category;
  final String title;
  final String level;
  final int points;
  final String date;
  final String note;

  const ViolationRecord({
    required this.student,
    required this.studentClass,
    required this.category,
    required this.title,
    required this.level,
    required this.points,
    required this.date,
    required this.note,
  });
}

const List<ViolationRecord> sampleRecords = [
  ViolationRecord(
    student: 'Ahmad Rizky Pratama',
    studentClass: 'XII Multimedia 1',
    category: 'Kehadiran',
    title: 'Terlambat Masuk Sekolah',
    level: 'Ringan',
    points: 5,
    date: '12 November 2026',
    note: 'Siswa datang setelah bel masuk berbunyi.',
  ),
  ViolationRecord(
    student: 'Dimas Saputra',
    studentClass: 'XI Multimedia 2',
    category: 'Seragam',
    title: 'Atribut Seragam Tidak Lengkap',
    level: 'Ringan',
    points: 5,
    date: '11 November 2026',
    note: 'Siswa tidak menggunakan atribut sekolah lengkap.',
  ),
  ViolationRecord(
    student: 'Ahmad Rizky Pratama',
    studentClass: 'XII Multimedia 1',
    category: 'Akademik',
    title: 'Tidak Mengerjakan Tugas',
    level: 'Sedang',
    points: 10,
    date: '10 November 2026',
    note: 'Tugas mata pelajaran belum dikumpulkan.',
  ),
  ViolationRecord(
    student: 'Rizky Maulana',
    studentClass: 'X Multimedia 1',
    category: 'Tata Tertib',
    title: 'Meninggalkan Kelas Tanpa Izin',
    level: 'Sedang',
    points: 10,
    date: '9 November 2026',
    note: 'Siswa meninggalkan kelas tanpa izin guru.',
  ),
  ViolationRecord(
    student: 'Andi Pratama',
    studentClass: 'XI Multimedia 1',
    category: 'Kehadiran',
    title: 'Tidak Hadir Tanpa Keterangan',
    level: 'Berat',
    points: 20,
    date: '8 November 2026',
    note: 'Siswa tidak hadir tanpa keterangan.',
  ),
];

class StudentInfo {
  final String name;
  final String nis;
  final String studentClass;
  final int score;

  const StudentInfo({
    required this.name,
    required this.nis,
    required this.studentClass,
    required this.score,
  });
}

class AdminPerson {
  final String name;
  final String id;
  final String role;
  final String detail;

  const AdminPerson({
    required this.name,
    required this.id,
    required this.role,
    required this.detail,
  });
}

const List<StudentInfo> sampleStudents = [
  StudentInfo(
    name: 'Ahmad Rizky Pratama',
    nis: '2024001',
    studentClass: 'XII Multimedia 1',
    score: 85,
  ),
  StudentInfo(
    name: 'Dimas Saputra',
    nis: '2024002',
    studentClass: 'XI Multimedia 2',
    score: 90,
  ),
  StudentInfo(
    name: 'Rizky Maulana',
    nis: '2024003',
    studentClass: 'X Multimedia 1',
    score: 78,
  ),
  StudentInfo(
    name: 'Andi Pratama',
    nis: '2024004',
    studentClass: 'XI Multimedia 1',
    score: 65,
  ),
];

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? username;
  final bool showNotification;
  final VoidCallback? onNotificationTap;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.username,
    this.showNotification = true,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  letterSpacing: -0.7,
                  fontWeight: FontWeight.w900,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),

        if (showNotification)
          InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: onNotificationTap,
            child: Container(
              width: 45,
              height: 45,
              decoration: DisciplineSurfaces.card(radius: 15),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.dark,
              ),
            ),
          ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.dark,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ),

        if (actionText != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionText!,
              style: const TextStyle(
                color: AppColors.mintDark,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String description;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return DisciplineReveal(child: Container(
      constraints: const BoxConstraints(minHeight: 174),
      padding: const EdgeInsets.all(16),
      decoration: DisciplineSurfaces.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 30, height: 1.05, letterSpacing: -1, fontWeight: FontWeight.w900, color: AppColors.dark)),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.dark)),
          const SizedBox(height: 4),
          Text(description, style: const TextStyle(fontSize: 11, height: 1.35, color: AppColors.muted)),
        ],
      ),
    ));
  }
}

class UserAvatar extends StatelessWidget {
  final String name;
  final double size;

  const UserAvatar({
    super.key,
    required this.name,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    String initial = name.trim().isEmpty
        ? '?'
        : name.trim()[0].toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.mintLight,
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w900,
          color: AppColors.mintDark,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const EmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Center(
        child: Column(
          children: [
            Icon(
              icon,
              size: 55,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class TeacherViolationItem extends StatelessWidget {
  final ViolationRecord record;

  const TeacherViolationItem({
    super.key,
    required this.record,
  });

  Color getLevelColor() {
    switch (record.level) {
      case 'Berat':
        return AppColors.red;
      case 'Sedang':
        return AppColors.orange;
      default:
        return AppColors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: DisciplineSurfaces.card(radius: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: getLevelColor().withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: getLevelColor(),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.student,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.dark,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  record.title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  record.date,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: getLevelColor().withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  record.level,
                  style: TextStyle(
                    color: getLevelColor(),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(height: 7),

              Text(
                '${record.points} poin',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
