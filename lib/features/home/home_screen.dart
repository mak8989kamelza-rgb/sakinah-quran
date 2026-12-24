import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/daily_dua.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';
import '../../widgets/wordmark.dart';
import '../adhkar/adhkar_screen.dart';
import '../asma/asma_screen.dart';
import '../prayer/prayer_screen.dart';
import '../more/more_screen.dart';
import '../qibla/qibla_screen.dart';
import '../quran/favorites_screen.dart';
import '../quran/quran_screen.dart';
import '../quran/surah_screen.dart';
import '../shell/app_shell.dart';
import '../tasbih/tasbih_screen.dart';
import '../wird/wird_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final city = state.city;
    final today = PrayerTimes.compute(
        date: _now, city: city, method: state.method, offsets: state.prayerOffsets);
    final next = today.nextPrayer(_now, city);
    final lastRead = state.lastRead;

    final dayOfYear = _now.difference(DateTime(_now.year, 1, 1)).inDays;
    final total = scope.quran.data!.surahs.fold<int>(0, (a, s) => a + s.ayahCount);
    final ayahIndex = (dayOfYear * 137 + 41) % total;
    final pos = scope.quran.positionForIndex(ayahIndex);
    final ayahSurah = scope.quran.surah(pos.surah);
    final ayahText = ayahSurah.ayahs[pos.ayah - 1];

    return ShellBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
          children: [
            _TopBar(now: _now, onSettings: () => _push(const MoreScreen())),
            const SizedBox(height: 12),
            _PrayerHero(
              next: next,
              city: city,
              now: _now,
              today: today,
              imageAsset: state.heroImageAsset,
            ),
            const SizedBox(height: 14),
            if (lastRead != null) ...[
              _ContinueCard(
                surahName: scope.quran.surah(lastRead.surah).name,
                ayah: lastRead.ayah,
                onTap: () => _push(SurahScreen(
                  surahNumber: lastRead.surah,
                  initialAyah: lastRead.ayah,
                )),
              ),
              const SizedBox(height: 14),
            ],
            _AyahOfDay(
              text: ayahText,
              surahName: ayahSurah.name,
              ayah: pos.ayah,
              onTap: () => _push(SurahScreen(surahNumber: pos.surah, initialAyah: pos.ayah)),
            ),
            const SizedBox(height: 12),
            _DailyGoal(state: state, now: _now),
            const SizedBox(height: 12),
            _DailyDuaCard(now: _now),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('الأقسام',
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text('وردك النهاردة · ${toArabicDigits(state.todayWirdAyahs)} آية',
                    style: TextStyle(fontSize: 11, color: context.accent)),
              ],
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.42,
              children: [
                _ActionCard(
                  title: 'المصحف',
                  subtitle: '١١٤ سورة',
                  icon: Icons.menu_book_rounded,
                  onTap: () => _push(const QuranScreen()),
                ),
                _ActionCard(
                  title: 'الأذكار',
                  subtitle: 'صباح ومساء',
                  icon: Icons.auto_awesome_rounded,
                  onTap: () => _push(const AdhkarScreen()),
                ),
                _ActionCard(
                  title: 'السبحة',
                  subtitle: 'عدّاد باللمس',
                  icon: Icons.radio_button_checked_rounded,
                  onTap: () => _push(const TasbihScreen()),
                  filled: true,
                ),
                _ActionCard(
                  title: 'المواقيت',
                  subtitle: 'بدون إنترنت',
                  icon: Icons.access_time_rounded,
                  onTap: () => _push(const PrayerScreen()),
                ),
                _ActionCard(
                  title: 'الورد اليومي',
                  subtitle: 'ختمة وتقدّم',
                  icon: Icons.track_changes_rounded,
                  onTap: () => _push(const WirdScreen()),
                ),
                _ActionCard(
                  title: 'أسماء الله',
                  subtitle: '٩٩ اسمًا',
                  icon: Icons.brightness_7_rounded,
                  onTap: () => _push(const AsmaScreen()),
                ),
                _ActionCard(
                  title: 'المفضلة',
                  subtitle: 'آيات محفوظة',
                  icon: Icons.bookmark_rounded,
                  onTap: () => _push(const FavoritesScreen()),
                ),
                _ActionCard(
                  title: 'القبلة',
                  subtitle: 'اتجاه الكعبة',
                  icon: Icons.explore_rounded,
                  onTap: () => _push(const QiblaScreen()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'كل شيء داخل التطبيق · بدون إنترنت ولا حسابات',
                style: TextStyle(fontSize: 10.5, color: Theme.of(context).hintColor),
              ),
            ),
            const SizedBox(height: 22),
            _Signature(),
          ],
        ),
      ),
    );
  }
}

class _Signature extends StatelessWidget {
  const _Signature();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final gold = context.isDark ? palette.accent : context.accent;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [gold.withValues(alpha: 0), gold.withValues(alpha: 0.7)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Icon(Icons.diamond_rounded, size: 8, color: gold),
            ),
            Container(
              width: 34,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [gold.withValues(alpha: 0.7), gold.withValues(alpha: 0)],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'محمد أحمد كامل',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: gold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          'تطوير',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 9.5,
            letterSpacing: 3,
            color: Theme.of(context).hintColor,
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.now, required this.onSettings});

  final DateTime now;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SakinahWordmark(size: 33),
              const SizedBox(height: 3),
              Text(
                '${arabicWeekday(now)} ${toArabicDigits(now.day)} '
                '${arabicMonth(now.month)} ${toArabicDigits(now.year)}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                HijriDate.fromGregorian(now).format(),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onSettings,
          icon: const Icon(Icons.settings_rounded),
          color: context.accent,
        ),
      ],
    );
  }
}

class _PrayerHero extends StatelessWidget {
  const _PrayerHero({
    required this.next,
    required this.city,
    required this.now,
    required this.today,
    this.imageAsset,
  });

  final String? imageAsset;

  final ({Prayer prayer, DateTime at}) next;
  final City city;
  final DateTime now;
  final PrayerTimes today;

  static const _order = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    var diff = next.at.difference(now);
    if (diff.isNegative) diff = Duration.zero;
    final hh = diff.inHours.toString().padLeft(2, '0');
    final mm = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final ss = (diff.inSeconds % 60).toString().padLeft(2, '0');

    return BrandCard(
      imageAsset: imageAsset,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Pill(
                label: 'الصلاة القادمة: ${next.prayer.label}',
                color: palette.accent.withValues(alpha: 0.18),
                textColor: palette.accentSoft,
              ),
              const Spacer(),
              Text(
                city.name,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$hh:$mm:$ss',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 40,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'باقي',
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final prayer in _order)
                Expanded(
                  child: _PrayerChip(
                    label: prayer.label,
                    time: PrayerTimes.formatTime(today.local(prayer, city)),
                    active: prayer == next.prayer,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerChip extends StatelessWidget {
  const _PrayerChip({required this.label, required this.time, required this.active});

  final String label;
  final String time;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: active
            ? palette.accent.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? palette.accent.withValues(alpha: 0.6) : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: active ? palette.accentSoft : Colors.white70,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10,
              color: active ? Colors.white : Colors.white60,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.surahName,
    required this.ayah,
    required this.onTap,
  });

  final String surahName;
  final int ayah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.accent.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Icon(Icons.play_circle_fill_rounded, color: context.accent, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('متابعة القراءة',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    Text('سورة $surahName · الآية ${toArabicDigits(ayah)}',
                        style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: context.accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyahOfDay extends StatelessWidget {
  const _AyahOfDay({
    required this.text,
    required this.surahName,
    required this.ayah,
    required this.onTap,
  });

  final String text;
  final String surahName;
  final int ayah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [context.palette.primary, context.palette.deep],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: context.palette.accent.withValues(alpha: 0.32),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_stories_rounded,
                      size: 16, color: context.palette.accentSoft),
                  const SizedBox(width: 6),
                  Text('آية اليوم',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.palette.accentSoft,
                      )),
                  const Spacer(),
                  Text('$surahName • ${toArabicDigits(ayah)}',
                      style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.white.withValues(alpha: 0.62))),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ayahForDisplay(text),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                softWrap: true,
                maxLines: 3,
                style: const TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 31,
                  height: 1.7,
                  color: Colors.white,
                ),
                strutStyle: const StrutStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 31,
                  height: 1.7,
                  forceStrutHeight: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: filled
                ? LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [palette.accent, palette.accentSoft],
                  )
                : LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [palette.primary, palette.deep],
                  ),
            boxShadow: [
              BoxShadow(
                color: palette.deep.withValues(alpha: dark ? 0.35 : 0.18),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 24,
                  color: filled ? palette.deep : palette.accentSoft,
                ),
                const Spacer(),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: filled ? palette.deep : Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    color: filled
                        ? palette.deep.withValues(alpha: 0.7)
                        : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// تحضير نص الآية للعرض: الرسم العثماني بيحط مسافة بين التنوين والألف اللي بعده
/// (زي «نَبَاتࣰ ا»)، والمسافة دي بتخلّي النص يتقطع في نص الكلمة على الشاشة.
/// بنشيل المسافة دي بس للعرض، والنص الأصلي في ملف القرآن ما بيتغيّرش.
String ayahForDisplay(String raw) => raw
    .replaceAll('\u08F0 \u0627', '\u08F0\u0627')
    .replaceAll('\u08F1 \u0627', '\u08F1\u0627')
    .replaceAll('\u08F2 \u0627', '\u08F2\u0627');

/// اسم اليوم بالعربي.
String arabicWeekday(DateTime d) => const [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ][(d.weekday - 1).clamp(0, 6)];

/// اسم الشهر الميلادي بالعربي.
String arabicMonth(int m) => const [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ][(m - 1).clamp(0, 11)];


/// هدف اليوم: الصلوات الخمس + ورد القرآن + الأذكار.
class _DailyGoal extends StatelessWidget {
  const _DailyGoal({required this.state, required this.now});

  final AppState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prayed = state.prayedOn(now).length;
    final wirdDone = state.todayWirdAyahs >= state.wirdTarget;
    final adhkarDone = state.adhkarCycleStart != null;
    final done = prayed + (wirdDone ? 1 : 0) + (adhkarDone ? 1 : 0);
    const total = 7;

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    value: done / total,
                    strokeWidth: 5,
                    backgroundColor:
                        palette.accent.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(palette.accent),
                  ),
                ),
                Text(
                  toArabicDigits(done),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هدف اليوم',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _GoalChip(
                      label: 'الصلوات ${toArabicDigits(prayed)}/٥',
                      done: prayed >= 5,
                    ),
                    _GoalChip(
                      label: wirdDone
                          ? 'ورد القرآن ✓'
                          : 'ورد القرآن ${toArabicDigits(state.todayWirdAyahs)}/${toArabicDigits(state.wirdTarget)}',
                      done: wirdDone,
                    ),
                    _GoalChip(label: 'الأذكار', done: adhkarDone),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: done
            ? palette.accent.withValues(alpha: 0.18)
            : Theme.of(context).hintColor.withValues(alpha: 0.08),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: done ? palette.accent : Theme.of(context).hintColor,
        ),
      ),
    );
  }
}

/// دعاء اليوم (مصدره مكتوب).
class _DailyDuaCard extends StatelessWidget {
  const _DailyDuaCard({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dua = DailyDua.forDate(now);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.favorite_rounded, size: 15, color: palette.accent),
              const SizedBox(width: 6),
              Text(
                'دعاء اليوم · ${dua.title}',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dua.text,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 18,
              height: 1.9,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'المصدر: ${dua.source}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 9.5,
              height: 1.6,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }
}
