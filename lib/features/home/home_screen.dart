import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../adhkar/adhkar_screen.dart';
import '../asma/asma_screen.dart';
import '../prayer/prayer_screen.dart';
import '../quran/favorites_screen.dart';
import '../qibla/qibla_screen.dart';
import '../settings/city_picker.dart';
import '../quran/quran_screen.dart';
import '../wird/wird_screen.dart';
import '../quran/surah_screen.dart';
import '../settings/settings_screen.dart';
import '../tasbih/tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAskCity());
  }

  /// أول تشغيل: نسأل عن المدينة بدل ما نفترض القاهرة.
  Future<void> _maybeAskCity() async {
    final state = AppScope.of(context).state;
    if (state.cityChosen) return;
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CityPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final now = DateTime.now();
    final city = state.city;
    final today = PrayerTimes.compute(date: now, city: city, method: state.method);
    final next = today.nextPrayer(now, city);
    final lastRead = state.lastRead;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 118),
            children: [
              _Header(
                next: next,
                city: city,
                now: now,
                onSettings: () => _push(context, const SettingsScreen()),
                onCity: () => showModalBottomSheet<bool>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Theme.of(context).cardTheme.color,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  builder: (_) => const CityPickerSheet(),
                ),
              ),
              if (lastRead != null) _ContinueReading(surah: lastRead.surah, ayah: lastRead.ayah),
              const SectionHeader('الأقسام'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.18,
                  children: [
                    SectionTile(
                      title: 'المصحف',
                      subtitle: '١١٤ سورة كاملة',
                      icon: Icons.menu_book_rounded,
                      onTap: () => _push(context, const QuranScreen()),
                    ),
                    SectionTile(
                      title: 'الأذكار',
                      subtitle: 'صباح ومساء ونوم',
                      icon: Icons.auto_awesome_rounded,
                      onTap: () => _push(context, const AdhkarScreen()),
                    ),
                    SectionTile(
                      title: 'السبحة',
                      subtitle: 'عدّاد باللمس',
                      icon: Icons.radio_button_checked_rounded,
                      onTap: () => _push(context, const TasbihScreen()),
                      highlight: true,
                    ),
                    SectionTile(
                      title: 'مواقيت الصلاة',
                      subtitle: 'بدون إنترنت',
                      icon: Icons.access_time_rounded,
                      onTap: () => _push(context, const PrayerScreen()),
                    ),
                    SectionTile(
                      title: 'أسماء الله الحسنى',
                      subtitle: '٩٩ اسمًا',
                      icon: Icons.brightness_7_rounded,
                      onTap: () => _push(context, const AsmaScreen()),
                    ),
                    SectionTile(
                      title: 'المفضلة',
                      subtitle: 'آيات محفوظة',
                      icon: Icons.bookmark_rounded,
                      onTap: () => _push(context, const FavoritesScreen()),
                    ),
                    SectionTile(
                      title: 'اتجاه القبلة',
                      subtitle: 'بوصلة الكعبة',
                      icon: Icons.explore_rounded,
                      onTap: () => _push(context, const QiblaScreen()),
                    ),
                    SectionTile(
                      title: 'الورد اليومي',
                      subtitle: 'ورد وختمة',
                      icon: Icons.track_changes_rounded,
                      onTap: () => _push(context, const WirdScreen()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const GoldDivider(),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 14, 24, 0),
                child: Text(
                  'كل شيء داخل التطبيق: المصحف والأذكار والمواقيت تعمل بدون إنترنت ولا تُرسل بياناتك لأي مكان.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.next,
    required this.city,
    required this.now,
    required this.onSettings,
    required this.onCity,
  });

  final ({Prayer prayer, DateTime at}) next;
  final City city;
  final DateTime now;
  final VoidCallback onSettings;
  final VoidCallback onCity;

  @override
  Widget build(BuildContext context) {
    final localNext = PrayerTimes.inCity(next.at, city);
    final greeting = now.hour < 12
        ? 'صباح الخير'
        : now.hour < 18
            ? 'مساء الخير'
            : 'مساء الخير';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.midGreen, AppColors.deepGreen],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepGreen.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.nightlight_round, color: AppColors.softGold, size: 22),
              const SizedBox(width: 8),
              Text(
                'سكينة القرآن',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.softGold,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Text(
                HijriDate.fromGregorian(now).format(),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11.5,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: onSettings,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.settings_rounded,
                      color: AppColors.softGold, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            greeting,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'الصلاة القادمة: ${next.prayer.label}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: AppColors.softGold,
                ),
              ),
              const Spacer(),
              Text(
                PrayerTimes.formatTime(localNext),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              InkWell(
                onTap: onCity,
                child: Row(
                  children: [
                    Text(
                      city.name,
                      style: const TextStyle(fontSize: 11, color: Colors.white54),
                    ),
                    const Icon(Icons.expand_more_rounded,
                        size: 14, color: Colors.white54),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'باقي ${_countdown(next.at, now)}',
                style: const TextStyle(fontSize: 11, color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _countdown(DateTime target, DateTime now) {
  var diff = target.difference(now);
  if (diff.isNegative) diff = Duration.zero;
  final hours = diff.inHours;
  final minutes = diff.inMinutes % 60;
  if (hours > 0) return '${toArabicDigits(hours)} س ${toArabicDigits(minutes)} د';
  return '${toArabicDigits(minutes)} دقيقة';
}

class _ContinueReading extends StatelessWidget {
  const _ContinueReading({required this.surah, required this.ayah});

  final int surah;
  final int ayah;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final surahName = scope.quran.surah(surah).name;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: const Icon(Icons.bookmark_added_rounded, color: AppColors.gold),
          title: Text('متابعة القراءة', style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text('سورة $surahName — الآية ${toArabicDigits(ayah)}'),
          trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SurahScreen(surahNumber: surah, initialAyah: ayah),
            ),
          ),
        ),
      ),
    );
  }
}
