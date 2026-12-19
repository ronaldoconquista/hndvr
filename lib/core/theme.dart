import 'package:flutter/material.dart';

class AppColors {
  static const petrol = Color(0xFF0E7C86);
  static const cyan = Color(0xFF14B8C4);
  static const emerald = Color(0xFF10B981);
  static const mint = Color(0xFF6EE7B7);
  static const ink = Color(0xFF0F1B24);
  static const mist = Color(0xFFF2F7F8);
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.petrol,
    brightness: b,
    primary: dark ? AppColors.cyan : AppColors.petrol,
    secondary: AppColors.emerald,
    surface: dark ? const Color(0xFF111C23) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? AppColors.ink : AppColors.mist,
    cardTheme: CardTheme(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: AppColors.emerald.withOpacity(.18),
    ),
    textTheme: Typography.material2021().black.apply(
        bodyColor: dark ? Colors.white : AppColors.ink,
        displayColor: dark ? Colors.white : AppColors.ink),
  );
}
