import 'package:flutter/material.dart';

/// لوحة ألوان التطبيق: أخضر داكن + ذهبي.
class AppColors {
  static const darkGreen = Color(0xFF0B3B2E);
  static const deepGreen = Color(0xFF072A20);
  static const midGreen = Color(0xFF12513F);
  static const lightGreen = Color(0xFF1C6B54);
  static const gold = Color(0xFFC9A44C);
  static const softGold = Color(0xFFE3C77E);
  static const cream = Color(0xFFF7F2E4);
  static const creamCard = Color(0xFFFFFDF7);
  static const ink = Color(0xFF1D2A25);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.darkGreen,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.darkGreen,
      secondary: AppColors.gold,
      surface: AppColors.creamCard,
      onSurface: AppColors.ink,
    );
    return _base(scheme).copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: AppColors.softGold,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.creamCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x22000000)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.creamCard,
        indicatorColor: AppColors.gold.withValues(alpha: 0.25),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: 'Cairo', fontSize: 12),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.darkGreen,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.softGold,
      secondary: AppColors.gold,
      surface: const Color(0xFF0F2B24),
      onSurface: const Color(0xFFEDE6D6),
    );
    return _base(scheme).copyWith(
      scaffoldBackgroundColor: AppColors.deepGreen,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.deepGreen,
        foregroundColor: AppColors.softGold,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF0F2B24),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x33C9A44C)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F2B24),
        indicatorColor: AppColors.gold.withValues(alpha: 0.25),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: 'Cairo', fontSize: 12),
        ),
      ),
    );
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Cairo',
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontFamily: 'Cairo', height: 1.6),
      ),
      dividerTheme: const DividerThemeData(color: Color(0x22C9A44C)),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
