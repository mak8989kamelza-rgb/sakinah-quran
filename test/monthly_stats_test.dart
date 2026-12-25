import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/core/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('إحصائيات الشهر بتعدّ الأيام والصلوات صح', () async {
    final state = await AppState.load();
    final month = DateTime(2026, 12);

    // يوم كامل ٥/٥
    for (final p in ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      await state.togglePrayed(DateTime(2026, 12, 1), p);
    }
    // يوم فيه صلاتين
    await state.togglePrayed(DateTime(2026, 12, 2), 'fajr');
    await state.togglePrayed(DateTime(2026, 12, 2), 'isha');
    // يوم في شهر تاني — مايتحسبش
    await state.togglePrayed(DateTime(2026, 11, 30), 'fajr');

    final counts = state.monthCounts(month);
    expect(counts['fajr'], 2);
    expect(counts['isha'], 2);
    expect(counts['dhuhr'], 1);
    expect(state.fullDaysInMonth(month), 1);
    expect(state.loggedDaysInMonth(month), 2);
    expect(state.prayedCountOn(DateTime(2026, 12, 1)), 5);
    expect(state.prayedCountOn(DateTime(2026, 12, 2)), 2);
    expect(state.prayedCountOn(DateTime(2026, 12, 3)), 0);
  });

  test('إلغاء التعليم بينقّص الإحصائيات', () async {
    final state = await AppState.load();
    final day = DateTime(2026, 12, 5);
    await state.togglePrayed(day, 'asr');
    expect(state.monthCounts(DateTime(2026, 12))['asr'], 1);
    await state.togglePrayed(day, 'asr');
    expect(state.monthCounts(DateTime(2026, 12))['asr'], isNull);
    expect(state.loggedDaysInMonth(DateTime(2026, 12)), 0);
  });
}
