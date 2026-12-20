import 'package:flutter/material.dart';
import 'discipline_colors.dart';

/// Centralized BoxDecoration styles, like reusable CSS classes.
class DisciplineSurfaces {
  static BoxDecoration card({double radius = 20}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0B132E30), blurRadius: 18, offset: Offset(0, 6)),
        ],
      );

  static BoxDecoration hero({double radius = 24}) => BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroStart, AppColors.heroEnd],
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x26103E3D), blurRadius: 24, offset: Offset(0, 10)),
        ],
      );
}

/// Decorative, non-interactive background; no assets or external packages.
class DisciplineBackdrop extends StatelessWidget {
  final Widget child;
  const DisciplineBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.heroStart, Color(0xFF0D5B54), AppColors.heroEnd],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned(
              top: -130,
              right: -110,
              child: IgnorePointer(child: _Orbit(size: 340)),
            ),
            const Positioned(
              bottom: -160,
              left: -120,
              child: IgnorePointer(child: _Orbit(size: 390)),
            ),
            child,
          ],
        ),
      );
}

class _Orbit extends StatelessWidget {
  final double size;
  const _Orbit({required this.size});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x258DE5C5), width: 38),
        ),
        padding: const EdgeInsets.all(30),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x188DE5C5), width: 1),
          ),
        ),
      );
}

/// Role-specific hero with decorative geometry behind the existing content.
class DisciplineRoleHero extends StatelessWidget {
  final Widget child;
  final Color accent;
  const DisciplineRoleHero({super.key, required this.child, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [AppColors.heroStart, accent]),
      boxShadow: [BoxShadow(color: accent.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 10))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(children: [
        const Positioned(top: -65, right: -45, child: IgnorePointer(child: _Orbit(size: 220))),
        const Positioned(bottom: -110, left: -60, child: IgnorePointer(child: _Orbit(size: 200))),
        Padding(padding: const EdgeInsets.all(24), child: child),
      ]),
    ),
  );
}

/// Login layout: one form, with an optional editorial panel on wide screens.
class DisciplineLoginLayout extends StatelessWidget {
  final Widget child;
  const DisciplineLoginLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, bounds) {
    if (bounds.maxWidth < 850) {
      return ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: child);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1000),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const Expanded(child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.school_rounded, size: 86, color: AppColors.mint),
            SizedBox(height: 28),
            Text('SMART DISCIPLINE', style: TextStyle(color: AppColors.mint, letterSpacing: 3, fontWeight: FontWeight.w800)),
            SizedBox(height: 16),
            Text('Sekolah lebih disiplin.\nMasa depan lebih baik.', style: TextStyle(color: Colors.white, fontSize: 42, height: 1.12, fontWeight: FontWeight.w900, letterSpacing: -1.5)),
            SizedBox(height: 20),
            Text('Satu ruang untuk guru, siswa, orang tua, dan administrator.', style: TextStyle(color: Colors.white70, fontSize: 17, height: 1.6)),
            SizedBox(height: 28),
            Wrap(spacing: 12, runSpacing: 12, children: [
              _LoginFeature(Icons.fact_check_rounded, 'Monitoring'),
              _LoginFeature(Icons.insights_rounded, 'Perkembangan'),
              _LoginFeature(Icons.groups_rounded, 'Kolaborasi'),
            ]),
          ]),
        )),
        const SizedBox(width: 24),
        Expanded(child: child),
      ]),
    );
  });
}

class _LoginFeature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _LoginFeature(this.icon, this.label);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(color: const Color(0x20FFFFFF), borderRadius: BorderRadius.circular(14)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 18, color: AppColors.mint), const SizedBox(width: 8),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
    ]),
  );
}
