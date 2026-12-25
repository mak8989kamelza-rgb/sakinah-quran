import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// إحصائيات شهرية لسجل الصلوات: كل صلاة كام يوم، الأيام الكاملة، وخريطة الشهر.
class MonthlyStatsScreen extends StatefulWidget {
  const MonthlyStatsScreen({super.key});

  @override
  State<MonthlyStatsScreen> createState() => _MonthlyStatsScreenState();
}

class _MonthlyStatsScreenState extends State<MonthlyStatsScreen> {
  late DateTime _month;

  static const _prayers = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  static const _months = [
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
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  /// عدد أيام الشهر اللي ممكن تتحسب (لحد النهاردة لو الشهر الحالي).
  int get _countableDays {
    final now = DateTime.now();
    final last = DateTime(_month.year, _month.month + 1, 0).day;
    if (now.year == _month.year && now.month == _month.month) return now.day;
    return last;
  }

  bool get _canGoForward {
    final now = DateTime.now();
    return _month.isBefore(DateTime(now.year, now.month));
  }

  void _shift(int months) {
    setState(() {
      _month = DateTime(_month.year, _month.month + months);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final counts = state.monthCounts(_month);
    final full = state.fullDaysInMonth(_month);
    final logged = state.loggedDaysInMonth(_month);
    final total = _countableDays * 5;
    var done = 0;
    for (final p in _prayers) {
      done += counts[p.name] ?? 0;
    }
    final ratio = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    return PremiumPage(
      title: 'إحصائياتي',
      subtitle: '${_months[_month.month - 1]} ${_month.year}',
      actions: [
        _ArrowButton(
          icon: Icons.chevron_right_rounded,
          onTap: () => _shift(-1),
        ),
        _ArrowButton(
          icon: Icons.chevron_left_rounded,
          onTap: _canGoForward ? () => _shift(1) : null,
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  height: 92,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 92,
                        height: 92,
                        child: CircularProgressIndicator(
                          value: ratio,
                          strokeWidth: 8,
                          backgroundColor:
                              palette.accent.withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation(palette.accent),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${toArabicDigits((ratio * 100).round())}٪',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: palette.accent,
                            ),
                          ),
                          Text(
                            'التزام',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 9.5,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatLine(
                        label: 'صلوات معلّمة',
                        value:
                            '${toArabicDigits(done)} من ${toArabicDigits(total)}',
                      ),
                      _StatLine(
                        label: 'أيام كاملة (٥/٥)',
                        value: toArabicDigits(full),
                      ),
                      _StatLine(
                        label: 'أيام فيها تسجيل',
                        value:
                            '${toArabicDigits(logged)} من ${toArabicDigits(_countableDays)}',
                      ),
                    ],
                  ),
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
                Text(
                  'كل صلاة على حدة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 10),
                for (final prayer in _prayers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PrayerBar(
                      label: prayer.label,
                      count: counts[prayer.name] ?? 0,
                      days: _countableDays,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'خريطة الشهر',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'كل مربع يوم — ما بين فاضي و٥ صلوات.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var day = 1; day <= _countableDays; day++)
                      _DayCell(
                        day: day,
                        count: state.prayedCountOn(
                          DateTime(_month.year, _month.month, day),
                        ),
                      ),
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

class _StatLine extends StatelessWidget {
  const _StatLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerBar extends StatelessWidget {
  const _PrayerBar({
    required this.label,
    required this.count,
    required this.days,
  });

  final String label;
  final int count;
  final int days;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ratio = days == 0 ? 0.0 : (count / days).clamp(0.0, 1.0);

    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text(
            label,
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: palette.accent.withValues(alpha: 0.13),
              valueColor: AlwaysStoppedAnimation(palette.accent),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 46,
          child: Text(
            '${toArabicDigits(count)}/${toArabicDigits(days)}',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: count == 0
                  ? Theme.of(context).hintColor
                  : palette.accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.count});

  final int day;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final alpha = count == 0 ? 0.08 : 0.18 + (count / 5) * 0.62;

    return Container(
      width: 38,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        toArabicDigits(day),
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10.5,
          fontWeight: count >= 5 ? FontWeight.w800 : FontWeight.w600,
          color: count >= 3
              ? palette.deep
              : Theme.of(context).textTheme.bodyMedium?.color,
        ),
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: onTap == null ? 0.05 : 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap == null
              ? Theme.of(context).hintColor.withValues(alpha: 0.4)
              : palette.accent,
        ),
      ),
    );
  }
}
