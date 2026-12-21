import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/prayer_times.dart';

void main() {
  const cairo = City(
    id: 'cairo',
    name: 'القاهرة',
    lat: 30.0444,
    lng: 31.2357,
    utcOffset: Duration(hours: 2),
  );

  test('مواقيت القاهرة مرتبة ترتيبًا صحيحًا', () {
    final day = PrayerTimes.compute(
      date: DateTime(2026, 6, 21),
      city: cairo,
      method: CalcMethod.egyptian,
    );
    final times = [
      for (final p in Prayer.values) day.times[p]!,
    ];
    for (var i = 1; i < times.length; i++) {
      expect(times[i].isAfter(times[i - 1]), isTrue,
          reason: '${Prayer.values[i].label} يجب أن تكون بعد ${Prayer.values[i - 1].label}');
    }
  });

  test('فجر القاهرة في يونيو بين ٣ و٥ صباحًا بتوقيت المدينة', () {
    final day = PrayerTimes.compute(
      date: DateTime(2026, 6, 21),
      city: cairo,
      method: CalcMethod.egyptian,
    );
    final fajr = day.local(Prayer.fajr, cairo);
    expect(fajr.hour, inInclusiveRange(3, 4));
  });

  test('المغرب في ديسمبر بين ٤ و٦ مساءً', () {
    final day = PrayerTimes.compute(
      date: DateTime(2026, 12, 21),
      city: cairo,
      method: CalcMethod.egyptian,
    );
    final maghrib = day.local(Prayer.maghrib, cairo);
    expect(maghrib.hour, inInclusiveRange(16, 17));
  });

  test('الصلاة القادمة تكون بعد اللحظة الحالية', () {
    final day = PrayerTimes.compute(
      date: DateTime(2026, 12, 21),
      city: cairo,
      method: CalcMethod.egyptian,
    );
    final now = day.times[Prayer.dhuhr]!.add(const Duration(minutes: 30));
    final next = day.nextPrayer(now, cairo);
    expect(next.at.isAfter(now), isTrue);
    expect(next.prayer, Prayer.asr);
  });

  test('بعد العشاء تكون الصلاة القادمة فجر الغد', () {
    final day = PrayerTimes.compute(
      date: DateTime(2026, 12, 21),
      city: cairo,
      method: CalcMethod.egyptian,
    );
    final now = day.times[Prayer.isha]!.add(const Duration(minutes: 10));
    final next = day.nextPrayer(now, cairo);
    expect(next.prayer, Prayer.fajr);
    expect(next.at.isAfter(now), isTrue);
  });

  test('تنسيق الوقت بنظام ١٢ ساعة', () {
    expect(PrayerTimes.formatTime(DateTime(2026, 1, 1, 13, 5)), '1:05 م');
    expect(PrayerTimes.formatTime(DateTime(2026, 1, 1, 0, 30)), '12:30 ص');
  });
}
