import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/prayer_times.dart';
import 'package:sakinah/services/silent_mode.dart';

void main() {
  final city = Cities.byId('sohag');
  final startOfDay = DateTime.utc(2026, 6, 1, 0, 0);

  test('٥ نوافذ صمت في اليوم، كل واحدة بطول المدة المطلوبة', () {
    final windows = SilentMode.windowsFor(
      city: city,
      method: CalcMethod.egyptian,
      delayMinutes: 5,
      durationMinutes: 15,
      now: startOfDay,
      days: 1,
    );
    expect(windows.length, 5);
    for (final w in windows) {
      expect(w.end.difference(w.start), const Duration(minutes: 15));
    }
  });

  test('النافذة الأولى بتبدأ بعد أذان الفجر بالتأخير بالظبط', () {
    final times = PrayerTimes.compute(
      date: startOfDay,
      city: city,
      method: CalcMethod.egyptian,
    );
    final windows = SilentMode.windowsFor(
      city: city,
      method: CalcMethod.egyptian,
      delayMinutes: 7,
      durationMinutes: 20,
      now: startOfDay,
      days: 1,
    );
    expect(
      windows.first.start,
      times.times[Prayer.fajr]!.add(const Duration(minutes: 7)),
    );
    expect(
      windows.last.start,
      times.times[Prayer.isha]!.add(const Duration(minutes: 7)),
    );
  });

  test('تأخير صفر: الصمت يبدأ مع الأذان نفسه', () {
    final times = PrayerTimes.compute(
      date: startOfDay,
      city: city,
      method: CalcMethod.egyptian,
    );
    final windows = SilentMode.windowsFor(
      city: city,
      method: CalcMethod.egyptian,
      delayMinutes: 0,
      durationMinutes: 10,
      now: startOfDay,
      days: 1,
    );
    expect(windows.first.start, times.times[Prayer.fajr]);
  });

  test('النوافذ اللي خلصت مبتتحسبش، وباقي الأيام بتتجدول', () {
    final lateNow = DateTime.utc(2026, 6, 1, 23, 0);
    final windows = SilentMode.windowsFor(
      city: city,
      method: CalcMethod.egyptian,
      delayMinutes: 5,
      durationMinutes: 15,
      now: lateNow,
      days: 2,
    );
    expect(windows.length, 5);
    for (final w in windows) {
      expect(w.end.isAfter(lateNow), isTrue);
    }
  });

  test('الصلاة المستثناة مبتاخدش نافذة', () {
    final windows = SilentMode.windowsFor(
      city: city,
      method: CalcMethod.egyptian,
      delayMinutes: 0,
      durationMinutes: 15,
      now: startOfDay,
      days: 1,
      prayers: const {Prayer.fajr, Prayer.maghrib},
    );
    expect(windows.length, 2);
  });
}
