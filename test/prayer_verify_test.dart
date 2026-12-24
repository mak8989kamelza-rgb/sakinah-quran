import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/prayer_times.dart';

void main() {
  test('التصحيحات بتتطبق على المواقيت بالدقائق', () {
    final city = Cities.byId('tahta');
    final date = DateTime.utc(2026, 12, 24);

    final plain = PrayerTimes.compute(date: date, city: city, method: CalcMethod.egyptian);
    final shifted = PrayerTimes.compute(
      date: date,
      city: city,
      method: CalcMethod.egyptian,
      offsets: const {Prayer.fajr: 2, Prayer.isha: -3},
    );

    expect(
      shifted.times[Prayer.fajr]!.difference(plain.times[Prayer.fajr]!).inMinutes,
      2,
    );
    expect(
      shifted.times[Prayer.isha]!.difference(plain.times[Prayer.isha]!).inMinutes,
      -3,
    );
    expect(shifted.times[Prayer.dhuhr], plain.times[Prayer.dhuhr]);
    expect(shifted.offsets[Prayer.fajr], 2);
  });
}
