import 'package:flutter/material.dart';
import 'discipline_colors.dart';
import 'discipline_motion.dart';

/// Theme for the active application, independent of the archived blue theme.
class DisciplineTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.mintDark).copyWith(
      primary: AppColors.mintDark,
      onPrimary: Colors.white,
      primaryContainer: AppColors.mintLight,
      onPrimaryContainer: AppColors.dark,
      surface: Colors.white,
      onSurface: AppColors.dark,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.border,
      error: AppColors.red,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Roboto');
    final radius = BorderRadius.circular(16);
    final shape = RoundedRectangleBorder(borderRadius: radius);
    OutlineInputBorder fieldBorder(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: radius, borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      useMaterial3: true, colorScheme: scheme, fontFamily: 'Roboto',
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme.apply(bodyColor: AppColors.dark, displayColor: AppColors.dark),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background, foregroundColor: AppColors.dark,
        surfaceTintColor: Colors.transparent, elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
        prefixIconColor: AppColors.mintDark, suffixIconColor: AppColors.muted,
        border: fieldBorder(AppColors.border),
        enabledBorder: fieldBorder(AppColors.border),
        focusedBorder: fieldBorder(AppColors.mintDark, 1.7),
        errorBorder: fieldBorder(AppColors.red),
        focusedErrorBorder: fieldBorder(AppColors.red, 1.7),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mintDark, foregroundColor: Colors.white,
        minimumSize: const Size(64, 52), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: shape, elevation: 0,
        animationDuration: const Duration(milliseconds: 180),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      )),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48), shape: shape,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48), shape: shape,
        side: const BorderSide(color: AppColors.border),
      )),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        foregroundColor: AppColors.mintDark, shape: shape,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      )),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white, surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.mintLight, elevation: 0, height: 74,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          fontSize: 10, fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? AppColors.mintDark : AppColors.muted,
        )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          size: 23, color: states.contains(WidgetState.selected) ? AppColors.mintDark : AppColors.muted,
        )),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating, backgroundColor: AppColors.heroStart,
        contentTextStyle: const TextStyle(color: Colors.white), shape: shape,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.mintDark),
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        for (final platform in TargetPlatform.values) platform: const DisciplinePageTransitions(),
      }),
    );
  }
}
