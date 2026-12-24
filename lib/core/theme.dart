import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// لوحة ألوان كاملة · كل ثيم بيغيّر الأساسي والثانوي والخلفيات.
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

  static const oled = AppPalette(
    id: 'oled',
    name: 'أسود عميق (OLED)',
    primary: Color(0xFF12362B),
    deep: Color(0xFF000000),
    accent: Color(0xFFD8B45E),
    accentSoft: Color(0xFFF1DFAC),
    lightBg: Color(0xFF0A0A0A),
    lightCard: Color(0xFF141414),
    darkBg: Color(0xFF000000),
    darkCard: Color(0xFF101010),
  );

  static const royal = AppPalette(
    id: 'royal',
    name: 'ملكي',
    primary: Color(0xFF3A1B54),
    deep: Color(0xFF170A26),
    accent: Color(0xFFD9B76A),
    accentSoft: Color(0xFFF0DFB4),
    lightBg: Color(0xFFF8F4FB),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF120A1C),
    darkCard: Color(0xFF22122F),
  );

  static const turquoise = AppPalette(
    id: 'turquoise',
    name: 'فيروزي',
    primary: Color(0xFF0C4F52),
    deep: Color(0xFF042427),
    accent: Color(0xFFD9A25F),
    accentSoft: Color(0xFFF0D3AE),
    lightBg: Color(0xFFF2F8F8),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF06191B),
    darkCard: Color(0xFF0D2A2D),
  );

  static const ivory = AppPalette(
    id: 'ivory',
    name: 'عاجي فخم',
    primary: Color(0xFF1F4A3A),
    deep: Color(0xFF0B2A20),
    accent: Color(0xFFB08A3E),
    accentSoft: Color(0xFFDCBE80),
    lightBg: Color(0xFFFBF8F0),
    lightCard: Color(0xFFFFFEFB),
    darkBg: Color(0xFF12100B),
    darkCard: Color(0xFF221E16),
  );

  // ---- مجموعة «روح برهانك»: كحلي + ذهبي ----
  static const navyGold = AppPalette(
    id: 'navygold',
    name: 'كحلي ذهبي',
    primary: Color(0xFF16233D),
    deep: Color(0xFF0A1122),
    accent: Color(0xFFC9A227),
    accentSoft: Color(0xFFE7CD7A),
    lightBg: Color(0xFFF4F5F9),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF070C18),
    darkCard: Color(0xFF111A2E),
  );

  static const navyGoldSoft = AppPalette(
    id: 'navygold2',
    name: 'كحلي فاتح ذهبي',
    primary: Color(0xFF24365A),
    deep: Color(0xFF131F38),
    accent: Color(0xFFD9B449),
    accentSoft: Color(0xFFF0DE9E),
    lightBg: Color(0xFFF6F7FB),
    lightCard: Color(0xFFFFFFFF),
    darkBg: Color(0xFF101A30),
    darkCard: Color(0xFF1B2740),
  );

  static const blackGold = AppPalette(
    id: 'blackgold',
    name: 'أسود ذهبي',
    primary: Color(0xFF1A1A1C),
    deep: Color(0xFF000000),
    accent: Color(0xFFD4AF37),
    accentSoft: Color(0xFFF0DC94),
    lightBg: Color(0xFF0C0C0D),
    lightCard: Color(0xFF17171A),
    darkBg: Color(0xFF000000),
    darkCard: Color(0xFF121214),
  );

  static const all = [
    navyGold,
    navyGoldSoft,
    blackGold,
    emerald,
    royalGold,
    oled,
    royal,
    turquoise,
    midnight,
    rose,
    sand,
    ivory,
  ];

  static AppPalette byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => emerald);
}

/// ألوان مشتقة من الثيم الحالي · الكود الجديد يستخدمها.
extension ThemeColors on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  AppPalette get palette =>
      Theme.of(this).extension<AppPaletteTheme>()?.palette ?? AppPalettes.emerald;
  /// لون التمييز للنصوص · بيغمّق شوية في الوضع النهاري عشان يبقى مقروء
  /// (الذهبي الفاتح على خلفية فاتحة تباينه ضعيف).
  Color get accent => isDark
      ? palette.accent
      : Color.lerp(palette.accent, const Color(0xFF1A1206), 0.5)!;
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
