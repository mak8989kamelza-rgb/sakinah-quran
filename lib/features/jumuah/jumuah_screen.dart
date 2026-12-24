import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// الجمعة: العدّاد للجمعة الجاية، تذكير قبل الخطبة، وسجل الخطب.
class JumuahScreen extends StatelessWidget {
  const JumuahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final now = DateTime.now();

    // أقرب جمعة جاية (٥ = الجمعة في DateTime).
    var daysAhead = (DateTime.friday - now.weekday) % 7;
    if (daysAhead == 0) daysAhead = 7;
    final nextFriday = DateTime(now.year, now.month, now.day)
        .add(Duration(days: daysAhead));

    final times = PrayerTimes.compute(
      date: nextFriday,
      city: state.city,
      method: state.method,
      offsets: state.prayerOffsets,
    );
    final khutbahTime = times.local(Prayer.dhuhr, state.city);

    // آخر ٨ جمع (اللي فاتوا).
    final past = <DateTime>[
      for (var i = 0; i < 8; i++)
        DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: now.weekday % 7 + 7 * i)),
    ];

    return PremiumPage(
      title: 'الجمعة',
      subtitle: 'الخطبة وسجل الحضور',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              children: [
                Text(
                  'الجمعة الجاية',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${toArabicDigits(daysAhead)} ${daysAhead == 1 ? 'يوم' : 'أيام'}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${HijriDate.fromGregorian(nextFriday).format()} · الخطبة ${PrayerTimes.formatTime(khutbahTime)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final minutes in const [0, 30, 60, 120])
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            await state.setFridayReminder(minutes);
                            await PrayerNotifications.scheduleFridayReminder(
                              khutbahLocal: khutbahTime,
                              minutes: minutes,
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: state.fridayReminderMinutes == minutes
                                  ? palette.accent.withValues(alpha: 0.22)
                                  : Colors.white.withValues(alpha: 0.08),
                              border: Border.all(
                                color: state.fridayReminderMinutes == minutes
                                    ? palette.accent
                                    : Colors.transparent,
                              ),
                            ),
                            child: Text(
                              minutes == 0 ? 'بدون تنبيه' : 'قبلها ${toArabicDigits(minutes)} د',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: state.fridayReminderMinutes == minutes
                                    ? palette.accentSoft
                                    : Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader('سجل الخطب'),
          Card(
            child: Column(
              children: [
                for (final day in past)
                  CheckboxListTile(
                    value: state.attendedKhutbah(day),
                    onChanged: (_) => state.toggleKhutbah(day),
                    activeColor: palette.accent,
                    dense: true,
                    title: Text(
                      HijriDate.fromGregorian(day).format(),
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                    ),
                    subtitle: Text(
                      'الجمعة ${toArabicDigits(day.day)}/${toArabicDigits(day.month)}',
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 10.5),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'حضرت ${toArabicDigits(state.khutbahCount)} خطبة لحد دلوقتي.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              color: palette.accent,
            ),
          ),
        ],
      ),
    );
  }
}
