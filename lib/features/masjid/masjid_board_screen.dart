import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// لوحة مواقيت على شكل ساعة المسجد الإلكترونية · لوحة واحدة لكل المواقيت.
class MasjidBoardScreen extends StatefulWidget {
  const MasjidBoardScreen({super.key});

  @override
  State<MasjidBoardScreen> createState() => _MasjidBoardScreenState();
}

class _MasjidBoardScreenState extends State<MasjidBoardScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _countdown(Duration d) {
    if (d.isNegative) return '—';
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h > 0) return 'باقي ${toArabicDigits(h)} ساعة و${toArabicDigits(m)} دقيقة';
    return 'باقي ${toArabicDigits(m)} دقيقة';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final city = state.city;
    final today = PrayerTimes.compute(
      date: _now,
      city: city,
      method: state.method,
      offsets: state.prayerOffsets,
    );
    final next = today.nextPrayer(_now, city);
    final hijri = HijriDate.fromGregorian(_now);
    final gold = palette.accentSoft;

    const board = [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];

    return PremiumPage(
      title: 'لوحة المسجد',
      subtitle: 'مواقيت النهاردة كلها في لوحة واحدة',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 26),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.primary, palette.deep],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: gold.withValues(alpha: 0.55), width: 1.6),
              boxShadow: [
                BoxShadow(
                  color: palette.deep.withValues(alpha: 0.35),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // رأس اللوحة: المدينة والتاريخ
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hijri.format(),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: gold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${toArabicDigits(_now.day)}/${toArabicDigits(_now.month)}/${toArabicDigits(_now.year)}',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          city.name,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.mosque_rounded, size: 12, color: gold),
                            const SizedBox(width: 4),
                            Text(
                              'مواقيت الصلاة',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 9.5,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(height: 1, color: gold.withValues(alpha: 0.28)),
                const SizedBox(height: 14),
                // الصلوات الخمس
                Row(
                  children: [
                    for (final p in board) ...[
                      Expanded(
                        child: _BoardCell(
                          label: p.label,
                          time: PrayerTimes.formatTime(today.local(p, city)),
                          isNext: next.prayer == p,
                          gold: gold,
                        ),
                      ),
                      if (p != board.last) const SizedBox(width: 6),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Container(height: 1, color: gold.withValues(alpha: 0.28)),
                const SizedBox(height: 12),
                // العدّاد + الشروق
                Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded, size: 14, color: gold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${next.prayer.label} · ${_countdown(today.local(next.prayer, city).difference(_now))}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      'الشروق ${PrayerTimes.formatTime(today.local(Prayer.sunrise, city))}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 15, color: palette.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'اللوحة بتتحدّث لحظة بلحظة، والصلاة القادمة بتتعلّم لوحدها. المواقيت محسوبة على الجهاز بدون إنترنت.',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      height: 1.7,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardCell extends StatelessWidget {
  const _BoardCell({
    required this.label,
    required this.time,
    required this.isNext,
    required this.gold,
  });

  final String label;
  final String time;
  final bool isNext;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: isNext
            ? gold.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNext ? gold : Colors.white.withValues(alpha: 0.12),
          width: isNext ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
              color: isNext ? gold : Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            time,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isNext ? gold : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
