import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/hijri.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// الإمساك والإفطار وعدّاد الصيام.
class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key});

  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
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

  String _clock(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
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

    final fajr = today.local(Prayer.fajr, city);
    final maghrib = today.local(Prayer.maghrib, city);
    final imsak = fajr.subtract(Duration(minutes: state.imsakOffset));

    final beforeImsak = _now.isBefore(imsak);
    final beforeIftar = _now.isBefore(maghrib);
    final tomorrow = PrayerTimes.compute(
      date: _now.add(const Duration(days: 1)),
      city: city,
      method: state.method,
      offsets: state.prayerOffsets,
    );
    final tomorrowImsak = tomorrow
        .local(Prayer.fajr, city)
        .subtract(Duration(minutes: state.imsakOffset));

    final DateTime target;
    final String label;
    if (beforeImsak) {
      target = imsak;
      label = 'باقي على الإمساك';
    } else if (beforeIftar) {
      target = maghrib;
      label = 'باقي على الإفطار';
    } else {
      target = tomorrowImsak;
      label = 'باقي على إمساك بكرة';
    }
    final diff = target.difference(_now);

    final hijri = HijriDate.fromGregorian(_now);

    return PremiumPage(
      title: 'رمضان',
      subtitle: '${hijri.format()} · ${city.name}',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  diff.isNegative ? '00:00:00' : _clock(diff),
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.1,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _TimeBox(label: 'الإمساك', time: PrayerTimes.formatTime(imsak), accent: true),
                    const SizedBox(width: 10),
                    _TimeBox(label: 'الإفطار', time: PrayerTimes.formatTime(maghrib), accent: true),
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
                Row(
                  children: [
                    Icon(Icons.nightlight_round, size: 18, color: palette.accent),
                    const SizedBox(width: 8),
                    const Text(
                      'وقت الإمساك قبل الفجر',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(
                      '${toArabicDigits(state.imsakOffset)} دقيقة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: state.imsakOffset.toDouble(),
                  min: 0,
                  max: 30,
                  divisions: 6,
                  activeColor: palette.accent,
                  label: '${state.imsakOffset}',
                  onChanged: (v) => state.setImsakOffset(v.round()),
                ),
                Text(
                  'أغلب المساجد بتأخذ ١٠ دقايق احتياط قبل الفجر.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 18, color: palette.accent),
                    const SizedBox(width: 8),
                    Text(
                      'مواقيت الصيام النهاردة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Row(label: 'السحور لحد', value: PrayerTimes.formatTime(imsak)),
                _Row(label: 'الفجر', value: PrayerTimes.formatTime(fajr)),
                _Row(label: 'المغرب (الإفطار)', value: PrayerTimes.formatTime(maghrib)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({required this.label, required this.time, this.accent = false});

  final String label;
  final String time;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: accent ? palette.accentSoft : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
