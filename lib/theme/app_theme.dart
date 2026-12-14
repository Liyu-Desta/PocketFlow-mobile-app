import 'package:flutter/material.dart';

/// Colours from the PocketFlow design (design/pocketflow/DESIGN.md).
class AppColors {
  static const primary = Color(0xFF3525CD);
  static const primaryContainer = Color(0xFF4F46E5);
  static const income = Color(0xFF006C49);
  static const incomeContainer = Color(0xFF6CF8BB);
  static const warning = Color(0xFFA04500);
  static const danger = Color(0xFFBA1A1A);
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primaryContainer, brightness: brightness).copyWith(
    primary: dark ? const Color(0xFFC3C0FF) : AppColors.primary,
    secondary: dark ? const Color(0xFF4EDEA3) : AppColors.income,
    surface: dark ? const Color(0xFF111C2D) : const Color(0xFFF9F9FF),
    onSurface: dark ? const Color(0xFFECF1FF) : const Color(0xFF111C2D),
    surfaceContainerLowest: dark ? const Color(0xFF0B1422) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xFF18243A) : const Color(0xFFF0F3FF),
    surfaceContainer: dark ? const Color(0xFF1E2A40) : const Color(0xFFE7EEFF),
    surfaceContainerHigh: dark ? const Color(0xFF263143) : const Color(0xFFDEE8FF),
    error: dark ? const Color(0xFFFFB4AB) : AppColors.danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: scheme.onSurface),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primary.withValues(alpha: 0.14),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: dark ? scheme.primary : AppColors.primary,
      foregroundColor: dark ? scheme.onPrimary : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

Color incomeColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? const Color(0xFF4EDEA3) : AppColors.income;
