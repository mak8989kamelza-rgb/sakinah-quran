import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakinah/core/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('تعليم الصلاة بيتحفظ ويرجع بعد ما التطبيق يقفل', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs);
    final day = DateTime(2026, 12, 25);

    expect(state.prayedOn(day).length, 0);
    expect(state.isPrayed(day, 'fajr'), isFalse);

    await state.togglePrayed(day, 'fajr');
    await state.togglePrayed(day, 'dhuhr');
    expect(state.prayedOn(day).length, 2);
    expect(state.isPrayed(day, 'fajr'), isTrue);

    // إعادة تحميل من نفس التخزين = نفس النتيجة
    final again = AppState(prefs);
    expect(again.prayedOn(day).length, 2);
    expect(again.isPrayed(day, 'dhuhr'), isTrue);

    // يوم تاني منفصل
    expect(again.prayedOn(DateTime(2026, 12, 24)).length, 0);

    // التعليم مرتين بيرجّعها
    await again.togglePrayed(day, 'fajr');
    expect(again.isPrayed(day, 'fajr'), isFalse);
    expect(again.prayedOn(day).length, 1);
  });

  test('السلسلة بتزيد لما الخمسة يتعلّموا في يوم كامل', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = AppState(prefs);
    final today = DateTime.now();

    for (final p in ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      await state.togglePrayed(today, p);
    }
    expect(state.prayerStreak, 1);
  });
}
