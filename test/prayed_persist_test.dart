import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/core/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('تعليم الصلاة بيتحفظ وبيفضل بعد قفل التطبيق وفتحه', () async {
    final state = await AppState.load();
    final today = DateTime.now();

    expect(state.isPrayed(today, 'asr'), isFalse);
    await state.togglePrayed(today, 'asr');
    expect(state.isPrayed(today, 'asr'), isTrue);
    expect(state.prayedOn(today), contains('asr'));

    // إعادة تشغيل: حالة جديدة من نفس التخزين
    final restarted = await AppState.load();
    expect(restarted.isPrayed(today, 'asr'), isTrue,
        reason: 'التعليم لازم يفضل محفوظ بعد إعادة الفتح');
    expect(restarted.prayedOn(today).length, 1);

    // الإلغاء بيتحفظ كمان
    await restarted.togglePrayed(today, 'asr');
    final again = await AppState.load();
    expect(again.isPrayed(today, 'asr'), isFalse);
  });

  test('كل صلوات اليوم بتتجمع صح', () async {
    final state = await AppState.load();
    final today = DateTime.now();
    for (final p in ['fajr', 'dhuhr', 'asr']) {
      await state.togglePrayed(today, p);
    }
    final restarted = await AppState.load();
    expect(restarted.prayedOn(today), containsAll(['fajr', 'dhuhr', 'asr']));
    expect(restarted.prayedOn(today).length, 3);
  });
}
