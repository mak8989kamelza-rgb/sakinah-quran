import 'package:flutter/material.dart';

import '../../services/prayer_notifications.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../adhkar/adhkar_screen.dart';
import '../home/home_screen.dart';
import '../more/more_screen.dart';
import '../qibla/qibla_screen.dart';
import '../quran/quran_screen.dart';

/// الهيكل الرئيسي: شريط تنقّل سفلي بخمسة أقسام.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // تحديث تذكيرات الأذكار كل مرة يفتح التطبيق (تذكير ما بعد الصلاة بيتجدول أسبوع لقدام).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = AppScope.of(context).state;
      if (state.afterPrayerReminder) {
        PrayerNotifications.scheduleAfterPrayerReminders(
          enabled: true,
          city: state.city,
          method: state.method,
          offsets: state.prayerOffsets,
        );
      }
      if (state.sleepReminder) {
        PrayerNotifications.scheduleSleepReminder(
          enabled: true,
          minutes: state.sleepMinutes,
        );
      }
    });
  }

  static const _pages = [
    HomeScreen(),
    QuranScreen(embedded: true),
    AdhkarScreen(embedded: true),
    QiblaScreen(embedded: true),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'المصحف',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'الأذكار',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'القبلة',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}

/// خلفية بتدرّج خفيف حسب الثيم.
class ShellBackground extends StatelessWidget {
  const ShellBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? [palette.darkBg, palette.deep]
              : [palette.lightBg, palette.lightBg.withValues(alpha: 0.92)],
        ),
      ),
      child: child,
    );
  }
}

/// بطاقة بتدرّج الهوية · تُستخدم في الهيدر والأقسام.
class BrandCard extends StatelessWidget {
  const BrandCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.imageAsset,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  /// صورة خلفية اختيارية (بيتعمل فوقها تدرج غامق عشان النص يفضل مقروء).
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasImage = imageAsset != null;

    Widget content = child;
    if (hasImage) {
      content = Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.deep.withValues(alpha: 0.20),
                    palette.deep.withValues(alpha: 0.62),
                    palette.deep.withValues(alpha: 0.93),
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      );
    }

    return Container(
      padding: hasImage ? EdgeInsets.zero : padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: hasImage
            ? null
            : LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [palette.primary, palette.deep],
              ),
        image: hasImage
            ? DecorationImage(
                image: AssetImage(imageAsset!),
                fit: BoxFit.cover,
                alignment: Alignment.center,
                colorFilter: ColorFilter.mode(
                  palette.deep.withValues(alpha: 0.16),
                  BlendMode.darken,
                ),
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: palette.deep.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

/// شارة صغيرة.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.color,
    this.textColor,
    this.icon,
  });

  final String label;
  final Color? color;
  final Color? textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = color ?? palette.accent.withValues(alpha: 0.16);
    final fg = textColor ?? palette.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
