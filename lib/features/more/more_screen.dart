import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/tilawa_service.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';
import '../asma/asma_screen.dart';
import '../khatma/khatma_screen.dart';
import '../ramadan/ramadan_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../prayer/prayer_screen.dart';
import '../quran/favorites_screen.dart';
import '../settings/adhan_settings_screen.dart';
import '../settings/reciter_picker_screen.dart';
import '../settings/settings_screen.dart';
import '../shell/app_shell.dart';
import '../tafsir/tafsir_screen.dart';
import '../tasbih/tasbih_screen.dart';
import '../umrah/umrah_screen.dart';
import '../qada/qada_screen.dart';
import '../travel/travel_screen.dart';
import '../jumuah/jumuah_screen.dart';
import '../family/family_tasbih_screen.dart';
import '../mawaqif/mawaqif_screen.dart';
import '../adhkar/hisn_screen.dart';
import '../stats/monthly_stats_screen.dart';
import '../quran/hifz_screen.dart';
import '../quran/mushaf_pages_screen.dart';
import '../kids/kids_screen.dart';
import '../wird/wird_report_screen.dart';
import '../wird/wird_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final items = <({String title, String subtitle, IconData icon, Widget screen})>[
      (
        title: 'الأذان والتنبيهات',
        subtitle: state.adhanEnabled ? 'مفعّل' : 'مقفول',
        icon: Icons.notifications_active_rounded,
        screen: const AdhanSettingsScreen(),
      ),
      (
        title: 'مواقيت الصلاة',
        subtitle: state.city.name,
        icon: Icons.access_time_rounded,
        screen: const PrayerScreen(),
      ),
      (
        title: 'المصحف بالصفحات',
        subtitle: '٦٠٤ صفحة على ترتيب مصحف المدينة',
        icon: Icons.auto_stories_rounded,
        screen: const MushafPagesScreen(),
      ),
      (
        title: 'وضع الحفظ',
        subtitle: 'تكرار الآية + تسميع نفسك',
        icon: Icons.psychology_rounded,
        screen: const HifzScreen(),
      ),
      (
        title: 'إحصائياتي',
        subtitle: 'سجل الشهر — كل صلاة كام يوم',
        icon: Icons.insights_rounded,
        screen: const MonthlyStatsScreen(),
      ),
      (
        title: 'حصن المسلم',
        subtitle: '١٣٤ باب من أذكار الكتاب والسنة',
        icon: Icons.shield_moon_rounded,
        screen: const HisnScreen(),
      ),
      (
        title: 'مصحف الأطفال',
        subtitle: 'قصار السور بخط كبير',
        icon: Icons.child_care_rounded,
        screen: const KidsScreen(),
      ),
      (
        title: 'أذكار المواقف',
        subtitle: 'ذكر كل موقف في وقته · بمصادره',
        icon: Icons.place_rounded,
        screen: const MawaqifScreen(),
      ),
      (
        title: 'سبحة العائلة',
        subtitle: state.familyTotal == 0
            ? 'تسبيح جماعي على جهاز واحد'
            : 'مجموع البيت ${toArabicDigits(state.familyTotal)}',
        icon: Icons.groups_rounded,
        screen: const FamilyTasbihScreen(),
      ),
      (
        title: 'الجمعة',
        subtitle: state.khutbahCount == 0
            ? 'الخطبة وسجل الحضور'
            : 'حضرت ${toArabicDigits(state.khutbahCount)} خطبة',
        icon: Icons.mosque_rounded,
        screen: const JumuahScreen(),
      ),
      (
        title: 'مواقيت الطريق',
        subtitle: 'مواقيت مكانك ومكان سفرك',
        icon: Icons.flight_takeoff_rounded,
        screen: const TravelScreen(),
      ),
      (
        title: 'تقرير الورد',
        subtitle: 'آخر ٣٠ يوم',
        icon: Icons.insights_rounded,
        screen: const WirdReportScreen(),
      ),
      (
        title: 'الفوائت والقضاء',
        subtitle: state.qadaTotal == 0
            ? 'مفيش فوائت مسجّلة'
            : 'فاضل ${toArabicDigits(state.qadaTotal)} صلاة',
        icon: Icons.event_repeat_rounded,
        screen: const QadaScreen(),
      ),
      (
        title: 'الورد اليومي',
        subtitle: '${toArabicDigits(state.todayWirdAyahs)} آية اليوم',
        icon: Icons.track_changes_rounded,
        screen: const WirdScreen(),
      ),
      (
        title: 'التفسير الميسر',
        subtitle: 'تفسير كل آية · أوفلاين',
        icon: Icons.menu_book_rounded,
        screen: const TafsirScreen(),
      ),
      (
        title: 'القرّاء',
        subtitle: '${toArabicDigits(Reciter.all.length)} قارئ · تنزيل لكل سورة',
        icon: Icons.headphones_rounded,
        screen: const ReciterPickerScreen(),
      ),
      (
        title: 'الختمة',
        subtitle: '${toArabicDigits(state.khatmaPagesRead)} من ٦٠٤ صفحة',
        icon: Icons.auto_stories_rounded,
        screen: const KhatmaScreen(),
      ),
      (
        title: 'رمضان',
        subtitle: 'الإمساك والإفطار والعدّاد',
        icon: Icons.nightlight_round,
        screen: const RamadanScreen(),
      ),
      (
        title: 'دليل العمرة',
        subtitle: state.umrahDone.isEmpty
            ? '٧ خطوات بالأدعية'
            : 'خلصت ${toArabicDigits(state.umrahDone.length)} من ٧ خطوات',
        icon: Icons.mosque_rounded,
        screen: const UmrahScreen(),
      ),
      (
        title: 'أسماء الله الحسنى',
        subtitle: '٩٩ اسمًا',
        icon: Icons.brightness_7_rounded,
        screen: const AsmaScreen(),
      ),
      (
        title: 'المفضلة',
        subtitle: '${toArabicDigits(state.favorites.length)} آية',
        icon: Icons.bookmark_rounded,
        screen: const FavoritesScreen(),
      ),
      (
        title: 'السبحة',
        subtitle: '${toArabicDigits(state.tasbihCount)} تسبيحة',
        icon: Icons.radio_button_checked_rounded,
        screen: const TasbihScreen(),
      ),
      (
        title: 'الإعدادات',
        subtitle: 'الثيم والخطوط',
        icon: Icons.settings_rounded,
        screen: const SettingsScreen(),
      ),
    ];

    return ShellBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
          children: [
            Row(
              children: [
                Text('المزيد', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                Pill(label: 'الإصدار ١.٠.٠', icon: Icons.verified_rounded),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.accent.withValues(alpha: 0.16),
                      ),
                      child: Icon(Icons.dark_mode_rounded, color: context.accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ثيم التطبيق',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          Text(
                            '${context.palette.name} • ${state.themeMode == ThemeMode.dark ? 'ليلي' : state.themeMode == ThemeMode.light ? 'نهاري' : 'حسب النظام'}',
                            style: TextStyle(
                                fontSize: 11, color: Theme.of(context).hintColor),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ThemePickerScreen()),
                      ),
                      child: const Text('تغيير'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  for (final item in items)
                    ListTile(
                      leading: Icon(item.icon, color: context.accent, size: 22),
                      title: Text(item.title, style: const TextStyle(fontSize: 13.5)),
                      subtitle: Text(item.subtitle,
                          style: TextStyle(
                              fontSize: 11, color: Theme.of(context).hintColor)),
                      trailing: Icon(Icons.arrow_back_ios_new_rounded,
                          size: 13, color: Theme.of(context).hintColor),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => item.screen),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
              ),
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: const Text('إعادة معالج التهيئة (المدينة والأذان)',
                  style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

/// اختيار الثيم: ٥ لوحات ألوان + نهاري/ليلي/حسب النظام.
class ThemePickerScreen extends StatelessWidget {
  const ThemePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    return PremiumPage(
      title: 'الثيمات',
      subtitle: '${AppPalettes.all.length} لوحة ألوان · اختار اللي يريحك',
      child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Text('الوضع', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('نهاري'), icon: Icon(Icons.light_mode_rounded)),
                ButtonSegment(value: ThemeMode.dark, label: Text('ليلي'), icon: Icon(Icons.dark_mode_rounded)),
                ButtonSegment(value: ThemeMode.system, label: Text('النظام'), icon: Icon(Icons.brightness_auto_rounded)),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (set) => state.setThemeMode(set.first),
            ),
            const SizedBox(height: 20),
            Text('لوحة الألوان', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            for (final palette in AppPalettes.all) ...[
              _PaletteCard(
                palette: palette,
                selected: palette.id == state.paletteId,
                onTap: () => state.setPaletteId(palette.id),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? palette.accent : Theme.of(context).dividerColor,
            width: selected ? 2 : 1,
          ),
          color: Theme.of(context).cardTheme.color,
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [palette.primary, palette.deep],
                ),
              ),
              child: Center(
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                palette.name,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: palette.accent)
            else
              const Icon(Icons.circle_outlined, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
