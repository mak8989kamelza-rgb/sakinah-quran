import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';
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
                if (_dayOffset == 0) ...[
                  Text(
                    next.prayer.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.accentSoft,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    PrayerTimes.formatTime(today.local(next.prayer, city)),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'باقي ${_countdown(today.local(next.prayer, city).difference(now))}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ] else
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
                onToggle: prayer == Prayer.sunrise
                    ? null
                    : () => state.togglePrayed(day, prayer.name),
              ),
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
    required this.onToggle,
  });

  final Prayer prayer;
  final String time;
  final bool isNext;
  final bool prayed;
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
          Column(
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
          const Spacer(),
          Text(
            time,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
              color: isNext ? palette.accent : null,
            ),
          ),
          const SizedBox(width: 10),
          if (onToggle == null)
            const SizedBox(width: 30)
          else
            GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 30,
                height: 30,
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
