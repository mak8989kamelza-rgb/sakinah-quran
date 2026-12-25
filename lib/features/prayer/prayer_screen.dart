import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';
import '../../data/hisn_repository.dart';
import '../adhkar/hisn_screen.dart';
import '../stats/monthly_stats_screen.dart';
import '../../widgets/premium.dart';
import '../../core/app_state.dart';
import '../masjid/masjid_board_screen.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  /// 0 = النهاردة، -1 = إمبارح، +1 = بكرة
  int _dayOffset = 0;

  /// عدّاد حي: الحلقة والوقت المتبقي بيتحركوا كل ثانية.
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _dayOffset == 0) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// «وصّي أهلك»: ينسخ مواقيت اليوم كنص جاهز للواتساب.
  Future<void> _shareToday(
    PrayerTimes today,
    City city,
    AppState state,
  ) async {
    final buffer = StringBuffer()
      ..writeln('مواقيت الصلاة · ${city.name}')
      ..writeln(HijriDate.fromGregorian(DateTime.now()).format())
      ..writeln();
    for (final prayer in const [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ]) {
      final at = today.local(prayer, city);
      final iqama = state.masjidOffset == 0
          ? ''
          : ' (المسجد ${PrayerTimes.formatTime(at.add(Duration(minutes: state.masjidOffset)))})';
      buffer.writeln('${prayer.label}: ${PrayerTimes.formatTime(at)}$iqama');
    }
    buffer
      ..writeln()
      ..write('من تطبيق سكينة');
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 3),
          content: Text('اتنسخت مواقيت اليوم · الصقها في واتساب'),
        ),
      );
  }

  /// «الأذكار بعد السلام من الصلاة» — الباب ٢٧ من حصن المسلم.
  Future<void> _openAfterPrayerAdhkar(BuildContext context) async {
    final book = await HisnRepository.load();
    HisnChapter? chapter;
    for (final c in book.chapters) {
      if (c.id == 27) {
        chapter = c;
        break;
      }
    }
    if (!context.mounted) return;
    final found = chapter;
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مش لاقي باب أذكار بعد الصلاة')),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HisnChapterScreen(chapter: found, source: book.source),
      ),
    );
  }

  /// إعداد مسجدي: اسم المسجد + فارق دقايق الإقامة عن الحساب.
  Future<void> _editMasjid(AppState state) async {
    final controller = TextEditingController(text: state.masjidName);
    var offset = state.masjidOffset;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('مسجدي',
              style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'اسم المسجد (اختياري)',
                  hintText: 'مثال: مسجد الحارة',
                  labelStyle: TextStyle(fontFamily: 'Cairo', fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'الإقامة بتتأخر عن الحساب بـ',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => setDialog(() => offset--),
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text(
                    offset == 0
                        ? 'زي الحساب'
                        : '${toArabicDigits(offset.abs())} دقيقة ${offset > 0 ? 'تأخير' : 'تقديم'}',
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () => setDialog(() => offset++),
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              Text(
                'المساجد بتختلف ٥–١٥ دقيقة عن الحساب الفلكي، وده اللي بيلخبط الناس.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10,
                  height: 1.6,
                  color: Theme.of(ctx).hintColor,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            FilledButton(
              onPressed: () {
                state.setMasjid(name: controller.text, offset: offset);
                Navigator.of(ctx).pop();
              },
              child: const Text('حفظ', style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      ),
    );
  }

  /// يفتح/يقفل أذان صلاة واحدة من صف المواقيت نفسه.
  Future<void> _toggleAdhan(AppState state, Prayer prayer) async {
    final wasOn = state.adhanPrayers.contains(prayer);
    await state.setAdhanPrayer(prayer, !wasOn);
    if (!wasOn && !state.adhanEnabled) {
      // لو الأذان التلقائي كله مقفول، أول صلاة تفتحه بتشغّله.
      await state.setAdhanEnabled(true);
    }
    final count = await PrayerNotifications.rescheduleFor(state);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            !wasOn
                ? (count > 0
                    ? 'أذان ${prayer.label} اتفعّل · مجدول ${toArabicDigits(count)} أذان'
                    : 'أذان ${prayer.label} اتفعّل · فعّل إذن الإشعارات من الإعدادات')
                : 'أذان ${prayer.label} اتقفل',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final city = state.city;
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day)
        .add(Duration(days: _dayOffset));
    final today = PrayerTimes.compute(
      date: day,
      city: city,
      method: state.method,
      offsets: state.prayerOffsets,
    );
    final next = today.nextPrayer(now, city);
    final palette = context.palette;
    const order = [
      Prayer.fajr,
      Prayer.sunrise,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];

    return PremiumPage(
      title: 'مواقيت الصلاة',
      subtitle: city.name,
      actions: [
        GestureDetector(
          onTap: () => _shareToday(today, city, state),
          child: Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.ios_share_rounded, size: 16, color: palette.accent),
          ),
        ),
        GestureDetector(
          onTap: () => _editMasjid(state),
          child: Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.mosque_rounded, size: 15, color: palette.accent),
                const SizedBox(width: 5),
                Text(
                  state.hasMasjid ? 'مسجدي' : 'حدّد مسجدك',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MasjidBoardScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.mosque_rounded, size: 15, color: palette.accent),
                const SizedBox(width: 5),
                Text(
                  'لوحة المسجد',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _DayArrow(
                      icon: Icons.arrow_forward_ios_rounded,
                      onTap: () => setState(() => _dayOffset -= 1),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _dayOffset = 0),
                        child: Column(
                          children: [
                            Text(
                              HijriDate.fromGregorian(day).format(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.95),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _dayOffset == 0
                                  ? 'النهاردة · ${city.name}'
                                  : '${_gregorian(day)} · ${city.name}',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10,
                                color: Colors.white.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _DayArrow(
                      icon: Icons.arrow_back_ios_rounded,
                      onTap: () => setState(() => _dayOffset += 1),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_dayOffset == 0)
                  Center(
                    child: _NextRing(
                      progress: _progressToNext(today, next, now, city, day, state),
                      gold: palette.accentSoft,
                      goldBright: const Color(0xFFF6E3A8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            next.prayer.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: palette.accentSoft,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            PrayerTimes.formatTime(today.local(next.prayer, city)),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'باقي ${_countdown(today.local(next.prayer, city).difference(now))}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Text(
                    'مواقيت ${_dayOffset == 1 ? 'بكرة' : _dayOffset == -1 ? 'إمبارح' : _gregorian(day)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _HeaderStat(
                      label: 'الصلوات المعلّمة',
                      value:
                          '${toArabicDigits(state.prayedOn(day).length)} / ٥',
                    ),
                    const SizedBox(width: 10),
                    _HeaderStat(
                      label: 'التزام متتالي',
                      value: '${toArabicDigits(state.prayerStreak)} يوم',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Label(icon: Icons.location_city_rounded, text: 'المدينة'),
                const SizedBox(height: 4),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: city.id,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    items: [
                      for (final c in Cities.all)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            c.name,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        state.setCity(value);
                        if (state.adhanEnabled) {
                          PrayerNotifications.scheduleAhead(
                            city: state.city,
                            method: state.method,
                            prayers: state.adhanPrayers,
                            muezzinId: state.muezzinId,
                            prayerMuezzins: state.prayerMuezzins,
                            preAdhanMinutes: state.preAdhanMinutes,
                            fajrAlarm: state.fajrAlarm,
                            offsets: state.prayerOffsets,
                          );
                        }
                      }
                    },
                  ),
                ),
                Divider(
                  height: 22,
                  color: palette.accent.withValues(alpha: 0.18),
                ),
                _Label(icon: Icons.calculate_rounded, text: 'طريقة الحساب'),
                const SizedBox(height: 4),
                DropdownButtonHideUnderline(
                  child: DropdownButton<CalcMethod>(
                    value: state.method,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    items: [
                      for (final m in CalcMethod.values)
                        DropdownMenuItem(
                          value: m,
                          child: Text(
                            m.label,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        state.setMethod(value);
                        if (state.adhanEnabled) {
                          PrayerNotifications.scheduleAhead(
                            city: state.city,
                            method: state.method,
                            prayers: state.adhanPrayers,
                            muezzinId: state.muezzinId,
                            prayerMuezzins: state.prayerMuezzins,
                            preAdhanMinutes: state.preAdhanMinutes,
                            fajrAlarm: state.fajrAlarm,
                            offsets: state.prayerOffsets,
                          );
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      state.methodChosen
                          ? Icons.edit_rounded
                          : Icons.autorenew_rounded,
                      size: 13,
                      color: Theme.of(context).hintColor,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        state.methodChosen
                            ? 'اختيار يدوي — تقدر ترجع للتلقائي من الإعدادات'
                            : 'تلقائي حسب المدينة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10.5,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(right: 6, bottom: 8),
            child: Text(
              'مواقيت اليوم',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ),
          for (final prayer in order)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PrayerRow(
                prayer: prayer,
                time: PrayerTimes.formatTime(today.local(prayer, city)),
                isNext: _dayOffset == 0 &&
                    next.prayer == prayer &&
                    today.times[prayer]!.isAfter(now),
                prayed: state.isPrayed(day, prayer.name),
                iqama: state.masjidOffset == 0 || prayer == Prayer.sunrise
                    ? null
                    : PrayerTimes.formatTime(
                        today.local(prayer, city).add(
                          Duration(minutes: state.masjidOffset),
                        ),
                      ),
                adhanOn: prayer != Prayer.sunrise &&
                    state.adhanPrayers.contains(prayer),
                adhanActive: state.adhanEnabled,
                onToggleAdhan: prayer == Prayer.sunrise
                    ? null
                    : () => _toggleAdhan(state, prayer),
                onToggle: prayer == Prayer.sunrise
                    ? null
                    : () => state.togglePrayed(day, prayer.name),
              ),
            ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => _shareToday(today, city, state),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.26),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.ios_share_rounded,
                        size: 17, color: palette.accent),
                    const SizedBox(width: 8),
                    Text(
                      'وصّي أهلك · انسخ مواقيت اليوم',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.menu_book_rounded,
                  label: 'أذكار بعد الصلاة',
                  onTap: () => _openAfterPrayerAdhkar(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAction(
                  icon: Icons.insights_rounded,
                  label: 'إحصائياتي',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MonthlyStatsScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              'لا يُراعى التوقيت الصيفي للمدن خارج مصر.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: Theme.of(context).hintColor,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.icon, required this.text, this.value});

  final IconData icon;
  final String text;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Icon(icon, color: palette.accent, size: 18),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
        const Spacer(),
        if (value != null)
          Text(
            value!,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              color: palette.accent,
            ),
          ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.time,
    required this.isNext,
    required this.prayed,
    required this.iqama,
    required this.adhanOn,
    required this.adhanActive,
    required this.onToggleAdhan,
    required this.onToggle,
  });

  final Prayer prayer;
  final String time;

  /// وقت الإقامة في المسجد (لو المستخدم حدّد فارق دقايق).
  final String? iqama;
  final bool isNext;
  final bool prayed;

  /// أذان الصلاة دي متفعل (إعداد الصلاة نفسها · الافتراضي مفتوح)؟
  final bool adhanOn;

  /// الأذان التلقائي العام شغال؟
  final bool adhanActive;

  /// كتم/تشغيل أذان الصلاة دي (null لصلاة الشمس).
  final VoidCallback? onToggleAdhan;

  final VoidCallback? onToggle;

  IconData get _icon => switch (prayer) {
        Prayer.fajr => Icons.nightlight_round,
        Prayer.sunrise => Icons.wb_twilight_rounded,
        Prayer.dhuhr => Icons.wb_sunny_rounded,
        Prayer.asr => Icons.wb_sunny_outlined,
        Prayer.maghrib => Icons.brightness_4_rounded,
        Prayer.isha => Icons.dark_mode_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hint = Theme.of(context).hintColor;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      color: isNext
          ? palette.accent.withValues(alpha: context.isDark ? 0.22 : 0.14)
          : null,
      onTap: onToggle,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.accent.withValues(alpha: context.isDark ? 0.2 : 0.12),
            ),
            child: Icon(
              _icon,
              size: 17,
              color: isNext ? palette.accent : palette.accent.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.5,
                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                if (isNext)
                  Text(
                    'الصلاة القادمة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 9,
                      color: palette.accent,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                  color: isNext ? palette.accent : null,
                ),
              ),
              if (iqama != null)
                Text(
                  'المسجد $iqama',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: palette.accent.withValues(alpha: 0.9),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          if (onToggleAdhan != null)
            GestureDetector(
              onTap: onToggleAdhan,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: adhanOn
                      ? palette.accent.withValues(alpha: 0.14)
                      : Colors.transparent,
                ),
                child: Icon(
                  adhanOn
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  size: 17,
                  color: !adhanOn
                      ? hint.withValues(alpha: 0.45)
                      : adhanActive
                          ? palette.accent
                          : hint.withValues(alpha: 0.75),
                ),
              ),
            )
          else
            const SizedBox(width: 28),
          const SizedBox(width: 6),
          if (onToggle == null)
            const SizedBox(width: 30)
          else
            GestureDetector(
              onTap: onToggle == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onToggle!();
                    },
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: prayed
                      ? palette.accent
                      : palette.accent.withValues(alpha: 0.08),
                  border: Border.all(
                    color: prayed
                        ? palette.accent
                        : hint.withValues(alpha: 0.45),
                    width: 1.4,
                  ),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 17,
                  color: prayed ? Colors.white : hint.withValues(alpha: 0.55),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayArrow extends StatelessWidget {
  const _DayArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.12),
        ),
        child: Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.9)),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 9,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _countdown(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h > 0) return '${toArabicDigits(h)} س ${toArabicDigits(m)} د';
  return '${toArabicDigits(m)} دقيقة';
}

String _gregorian(DateTime d) =>
    '${toArabicDigits(d.day)}/${toArabicDigits(d.month)}';

/// نسبة الوقت اللي عدّى من الصلاة اللي فاتت للصلاة الجاية (٠ لـ١).
double _progressToNext(
  PrayerTimes times,
  ({Prayer prayer, DateTime at}) next,
  DateTime now,
  City city,
  DateTime day,
  AppState state,
) {
  const ordered = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];
  DateTime? previous;
  for (var i = ordered.length - 1; i >= 0; i--) {
    final at = times.times[ordered[i]]!;
    if (at.isBefore(next.at)) {
      previous = at;
      break;
    }
  }
  previous ??= PrayerTimes.compute(
    date: day.subtract(const Duration(days: 1)),
    city: city,
    method: state.method,
    offsets: state.prayerOffsets,
  ).times[Prayer.isha]!;
  final total = next.at.difference(previous).inSeconds;
  if (total <= 0) return 0;
  return (now.difference(previous).inSeconds / total).clamp(0.0, 1.0);
}

/// حلقة ذهبية حوالين الصلاة القادمة بتلف مع الوقت.
class _NextRing extends StatelessWidget {
  const _NextRing({
    required this.progress,
    required this.gold,
    required this.goldBright,
    required this.child,
  });

  final double progress;
  final Color gold;
  final Color goldBright;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 186,
      height: 186,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _RingPainter(
                progress: progress,
                track: Colors.white.withValues(alpha: 0.14),
                gold: gold,
                goldBright: goldBright,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.track,
    required this.gold,
    required this.goldBright,
  });

  final double progress;
  final Color track;
  final Color gold;
  final Color goldBright;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = track,
    );

    const start = -math.pi / 2;
    final sweep = (2 * math.pi * progress).clamp(0.0, 2 * math.pi);
    if (sweep > 0.02) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: 2 * math.pi,
          colors: [goldBright, gold, goldBright],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect);
      canvas.drawArc(rect, start, sweep, false, arc);

      // نقطة ذهبية على رأس الحلقة.
      final angle = start + sweep;
      final head = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawCircle(head, 4, Paint()..color = goldBright);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.gold != gold || old.track != track;
}

/// زرار صغير تحت المواقيت (أذكار بعد الصلاة / إحصائياتي).
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.accent.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: palette.accent),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
