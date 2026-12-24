import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final city = state.city;
    final now = DateTime.now();
    final today = PrayerTimes.compute(date: now, city: city, method: state.method);
    final next = today.nextPrayer(now, city);
    const order = [
      Prayer.fajr,
      Prayer.sunrise,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 26),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_city_rounded, color: AppColors.gold, size: 20),
                        const SizedBox(width: 8),
                        const Text('المدينة',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const Spacer(),
                        Text(city.name,
                            style: const TextStyle(fontSize: 12, color: AppColors.gold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: city.id,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(14),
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
                              );
                            }
                          }
                        },
                      ),
                    ),
                    const Divider(height: 18),
                    Row(
                      children: [
                        const Icon(Icons.calculate_rounded, color: AppColors.gold, size: 20),
                        const SizedBox(width: 8),
                        const Text('طريقة الحساب',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<CalcMethod>(
                        value: state.method,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(14),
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
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('مواقيت اليوم'),
            for (final prayer in order)
              _PrayerRow(
                prayer: prayer,
                time: PrayerTimes.formatTime(today.local(prayer, city)),
                isNext: next.prayer == prayer && today.times[prayer]!.isAfter(now),
              ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                'المواقيت تُحسب على الجهاز من موقع الشمس (بدون إنترنت وبدون موقع GPS). '
                'لا يُراعى التوقيت الصيفي للمدن خارج مصر.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: Colors.grey, height: 1.8),
              ),
            ),
          ],
        ),
      ),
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
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      color: isNext ? AppColors.gold.withValues(alpha: 0.18) : null,
      child: ListTile(
        leading: Icon(
          isNext ? Icons.notifications_active_rounded : Icons.access_time_rounded,
          color: isNext ? AppColors.gold : Colors.grey,
          size: 20,
        ),
        title: Text(
          prayer.label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: Text(
          time,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
            color: isNext ? AppColors.gold : null,
          ),
        ),
      ),
    );
  }
}
