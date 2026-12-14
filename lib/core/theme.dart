import 'package:flutter/material.dart';

class AppColors {
  static const bgTop = Color(0xFF1F4D3A);
  static const bgBottom = Color(0xFF07140F);
  static const glass = Color(0x3320382C);
  static const glassBorder = Color(0x55FFFFFF);
  static const lime = Color(0xFFD6F06A);
  static const blue = Color(0xFF4DB7FF);
  static const text = Colors.white;
  static const muted = Color(0xFFB7C7BE);
  static const nav = Color(0xFFC6A75E); // soft gold footer
  static const navText = Color(0xFF1A1408);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    colorScheme: const ColorScheme.dark(
      primary: AppColors.lime,
      secondary: AppColors.blue,
      surface: AppColors.bgBottom,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bgBottom,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.lime),
      ),
      labelStyle: const TextStyle(color: AppColors.muted),
    ),
  );
}

BoxDecoration gradientBackground() {
  return const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.bgTop, AppColors.bgBottom],
    ),
  );
}
