import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';
import '../../services/prayer_verify.dart';
import '../../core/app_state.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final city = state.city;
    final now = DateTime.now();
    final today = PrayerTimes.compute(
        date: now, city: city, method: state.method, offsets: state.prayerOffsets);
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
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.mosque_rounded, color: palette.accentSoft, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'الصلاة القادمة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      next.prayer.label,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: palette.accentSoft,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      PrayerTimes.formatTime(today.local(next.prayer, city)),
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'بتتحسب على الجهاز، وبتتأكد من المصدر أول ما النت يشتغل',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    color: Colors.white.withValues(alpha: 0.62),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _VerificationCard(state: state),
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
                          child: Text(c.name,
                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 14)),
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
                            offsets: state.prayerOffsets,
                          );
                        }
                      }
                    },
                  ),
                ),
                Divider(height: 22, color: palette.accent.withValues(alpha: 0.18)),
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
                          child: Text(m.label,
                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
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
                isNext: next.prayer == prayer && today.times[prayer]!.isAfter(now),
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

/// حالة التحقق من مصدر خارجي للمواقيت.
class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final verified = state.prayerTimesVerified;
    final verification = state.verification;
    final matched = verification != null && verification.offsets.isEmpty;
    final diffs = verification == null
        ? const <String>[]
        : verification.offsets.entries
            .map((e) => '${e.key.label} ${e.value > 0 ? '+' : '−'}${toArabicDigits(e.value.abs())} د')
            .toList();

    final title = state.verifying
        ? 'بيتحقق من المواقيت...'
        : verified
            ? (matched ? 'المواقيت مطابقة للمصدر ✓' : 'المواقيت متحقَّق منها ✓')
            : 'المواقيت محسوبة على الجهاز';

    final subtitle = state.verifying
        ? 'لحظة واحدة'
        : verified
            ? (matched
                ? 'فرق أقل من دقيقتين — ${PrayerVerifyService.sourceLabel}'
                : 'اتظبطت: ${diffs.join(' • ')}')
            : 'من غير إنترنت — أول ما النت يشتغل هتتحقق لوحدها';

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          Icon(
            verified ? Icons.verified_rounded : Icons.wifi_off_rounded,
            color: verified ? palette.accent : Theme.of(context).hintColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    height: 1.6,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (state.verifying)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            TextButton(
              onPressed: () => state.verifyPrayerTimes(force: true),
              child: Text(
                verified ? 'تحديث' : 'تحقّق',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: palette.accent),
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
          style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, fontSize: 12.5),
        ),
        const Spacer(),
        if (value != null)
          Text(
            value!,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: palette.accent),
          ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.prayer, required this.time, required this.isNext});

  final Prayer prayer;
  final String time;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      color: isNext ? palette.accent.withValues(alpha: context.isDark ? 0.22 : 0.14) : null,
      child: Row(
        children: [
          Icon(
            isNext ? Icons.notifications_active_rounded : Icons.access_time_rounded,
            color: isNext ? palette.accent : Theme.of(context).hintColor,
            size: 18,
          ),
          const SizedBox(width: 12),
          Text(
            prayer.label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: isNext ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            time,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
              color: isNext ? palette.accent : null,
            ),
          ),
        ],
      ),
    );
  }
}
