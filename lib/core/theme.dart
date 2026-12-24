import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// لوحة ألوان كاملة — كل ثيم بيغيّر الأساسي والثانوي والخلفيات.
class AppPalette {
  const AppPalette({
    required this.id,
    required this.name,
    required this.primary,
    required this.deep,
    required this.accent,
    required this.accentSoft,
    required this.lightBg,
    required this.lightCard,
    required this.darkBg,
    required this.darkCard,
  });

  final String id;
  final String name;
  final Color primary;
  final Color deep;
  final Color accent;
  final Color accentSoft;
  final Color lightBg;
  final Color lightCard;
  final Color darkBg;
  final Color darkCard;
}

class AppPalettes {
  static const emerald = AppPalette(
    id: 'emerald',
    name: 'أخضر زمردي',
    primary: Color(0xFF0F5B45),
    deep: Color(0xFF072A20),
    accent: Color(0xFFC9A44C),
    accentSoft: Color(0xFFE3C77E),
    lightBg: Color(0xFFF5F7F4),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF071912),
    darkCard: Color(0xFF0F2B23),
  );

  static const royalGold = AppPalette(
    id: 'gold',
    name: 'ذهبي فخم',
    primary: Color(0xFF3B2A12),
    deep: Color(0xFF1B1207),
    accent: Color(0xFFD4AF57),
    accentSoft: Color(0xFFF0DCA0),
    lightBg: Color(0xFFFBF6EA),
    lightCard: Color(0xFFFFFDF8),
    darkBg: Color(0xFF140E06),
    darkCard: Color(0xFF241A0D),
  );

  static const midnight = AppPalette(
    id: 'midnight',
    name: 'أزرق ليلي',
    primary: Color(0xFF1B2A4A),
    deep: Color(0xFF0A1120),
    accent: Color(0xFF7FB2F0),
    accentSoft: Color(0xFFBBD6FA),
    lightBg: Color(0xFFF3F6FB),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF080D18),
    darkCard: Color(0xFF141E33),
  );

  static const rose = AppPalette(
    id: 'rose',
    name: 'وردي هادئ',
    primary: Color(0xFF6B2B3E),
    deep: Color(0xFF2A0F18),
    accent: Color(0xFFE0A9B6),
    accentSoft: Color(0xFFF3D3DA),
    lightBg: Color(0xFFFBF4F5),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF170A0F),
    darkCard: Color(0xFF2A1620),
  );

  static const sand = AppPalette(
    id: 'sand',
    name: 'رملي دافئ',
    primary: Color(0xFF4B3B24),
    deep: Color(0xFF241C11),
    accent: Color(0xFFB98A4B),
    accentSoft: Color(0xFFE0C79A),
    lightBg: Color(0xFFFAF5EC),
    lightCard: Color(0xFFFFFDF9),
    darkBg: Color(0xFF16120B),
    darkCard: Color(0xFF261E13),
  );

  static const all = [emerald, royalGold, midnight, rose, sand];

  static AppPalette byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => emerald);
}

/// ألوان مشتقة من الثيم الحالي — الكود الجديد يستخدمها.
extension ThemeColors on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  AppPalette get palette =>
      Theme.of(this).extension<AppPaletteTheme>()?.palette ?? AppPalettes.emerald;
  Color get accent => palette.accent;
  Color get accentSoft => palette.accentSoft;
  Color get deepColor => palette.deep;
  Color get cardColor =>
      isDark ? palette.darkCard : palette.lightCard;
}

class AppPaletteTheme extends ThemeExtension<AppPaletteTheme> {
  const AppPaletteTheme(this.palette);

  final AppPalette palette;

  @override
  ThemeExtension<AppPaletteTheme> copyWith({AppPalette? palette}) =>
      AppPaletteTheme(palette ?? this.palette);

  @override
  ThemeExtension<AppPaletteTheme> lerp(ThemeExtension<AppPaletteTheme>? other, double t) {
    if (other is! AppPaletteTheme) return this;
    return AppPaletteTheme(t < 0.5 ? palette : other.palette);
  }
}

/// ألوان أساسية ثابتة (تُستخدم في الأجزاء القديمة من التطبيق).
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
  static ThemeData light(AppPalette palette) => _build(palette, Brightness.light);

  static ThemeData dark(AppPalette palette) => _build(palette, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? palette.accentSoft : palette.primary,
      secondary: palette.accent,
      surface: isDark ? palette.darkCard : palette.lightCard,
      onSurface: isDark ? const Color(0xFFEDE6D6) : const Color(0xFF1D2A25),
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(
        color: palette.accent.withValues(alpha: isDark ? 0.18 : 0.12),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Cairo',
      scaffoldBackgroundColor: isDark ? palette.darkBg : palette.lightBg,
      extensions: [AppPaletteTheme(palette)],
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? palette.darkBg : palette.lightBg,
        foregroundColor: isDark ? palette.accentSoft : palette.deep,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: isDark ? palette.accentSoft : palette.deep,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? palette.darkCard : palette.lightCard,
        elevation: 0,
        shape: cardShape,
        margin: EdgeInsets.zero,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontFamily: 'Cairo', height: 1.6),
      ),
      dividerTheme: DividerThemeData(color: palette.accent.withValues(alpha: 0.18)),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? palette.darkCard : palette.lightCard,
        indicatorColor: palette.accent.withValues(alpha: 0.22),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? palette.accent : palette.primary,
          foregroundColor: isDark ? palette.deep : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
