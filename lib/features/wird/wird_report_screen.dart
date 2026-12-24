import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// تقرير الورد: آخر ٣٠ يوم، أحسن يوم، المتوسط، والسلسلة.
class WirdReportScreen extends StatelessWidget {
  const WirdReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final today = DateTime.now();

    final days = <DateTime>[
      for (var i = 29; i >= 0; i--)
        DateTime(today.year, today.month, today.day)
            .subtract(Duration(days: i)),
    ];
    final values = [for (final d in days) state.wirdAyahsOn(d)];
    final maxValue = values.fold<int>(1, (a, b) => b > a ? b : a);
    final total = values.fold<int>(0, (a, b) => a + b);
    final activeDays = values.where((v) => v > 0).length;
    var bestDay = days.first;
    var bestValue = 0;
    for (var i = 0; i < days.length; i++) {
      if (values[i] > bestValue) {
        bestValue = values[i];
        bestDay = days[i];
      }
    }

    return PremiumPage(
      title: 'تقرير الورد',
      subtitle: 'آخر ٣٠ يوم',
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
              children: [
                Text(
                  '${toArabicDigits(total)} آية في ٣٠ يوم',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activeDays == 0
                      ? 'لسه مفيش قراءة مسجّلة — ابدأ النهاردة ولو ٣ آيات'
                      : 'قرأت في ${toArabicDigits(activeDays)} يوم · متوسط ${toArabicDigits(total ~/ (activeDays == 0 ? 1 : activeDays))} آية في اليوم اللي بتقرأ فيه',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    height: 1.7,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionHeader('آخر ٣٠ يوم'),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
            child: SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: values[i] == 0
                                  ? 3
                                  : (values[i] / maxValue) * 108,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: values[i] == 0
                                    ? Theme.of(context)
                                        .hintColor
                                        .withValues(alpha: 0.25)
                                    : (i == values.length - 1
                                        ? palette.accentSoft
                                        : palette.accent.withValues(alpha: 0.75)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('قبل ٣٠ يوم',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 9.5,
                      color: Theme.of(context).hintColor)),
              Text('النهاردة',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 9.5,
                      color: Theme.of(context).hintColor)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'أحسن يوم',
                  value: bestValue == 0
                      ? '—'
                      : '${toArabicDigits(bestValue)} آية',
                  hint: bestValue == 0
                      ? ''
                      : '${toArabicDigits(bestDay.day)}/${toArabicDigits(bestDay.month)}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  label: 'السلسلة',
                  value: '${toArabicDigits(state.wirdStreak)} يوم',
                  hint: 'هدف اليوم ${toArabicDigits(state.wirdTarget)} آية',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.hint = ''});

  final String label;
  final String value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10.5,
              color: Theme.of(context).hintColor,
            ),
          ),
          if (hint.isNotEmpty)
            Text(
              hint,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 9.5,
                color: Theme.of(context).hintColor,
              ),
            ),
        ],
      ),
    );
  }
}
