import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/core/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('العدّاد يزيد واحدة في كل لمسة', () async {
    final state = await AppState.load();
    expect(state.tasbihCount, 0);
    await state.tasbihTap();
    await state.tasbihTap();
    expect(await state.tasbihTap(), 3);
    expect(state.tasbihCount, 3);
  });

  test('التصفير يعيد العدّاد للصفر ويُحفظ', () async {
    final state = await AppState.load();
    await state.tasbihTap();
    await state.tasbihTap();
    await state.tasbihReset();
    expect(state.tasbihCount, 0);

    final restarted = await AppState.load();
    expect(restarted.tasbihCount, 0);
  });

  test('العدد والهدف والذكر يُحفظون بين التشغيلات', () async {
    final state = await AppState.load();
    await state.tasbihSetDhikr('سبحان الله وبحمده');
    await state.tasbihSetTarget(100);
    await state.tasbihTap();

    final restarted = await AppState.load();
    expect(restarted.tasbihDhikr, 'سبحان الله وبحمده');
    expect(restarted.tasbihTarget, 100);
    expect(restarted.tasbihCount, 1);
  });

  test('الهدف لا يقبل أقل من واحد', () async {
    final state = await AppState.load();
    await state.tasbihSetTarget(0);
    expect(state.tasbihTarget, 1);
  });

  test('عدّاد الأذكار يزيد لكل ذكر على حدة', () async {
    final state = await AppState.load();
    expect(state.adhkarCount('morning_1'), 0);
    await state.adhkarTap('morning_1');
    await state.adhkarTap('morning_1');
    await state.adhkarTap('sleep_2');
    expect(state.adhkarCount('morning_1'), 2);
    expect(state.adhkarCount('sleep_2'), 1);

    await state.adhkarResetCategory(['morning_1']);
    expect(state.adhkarCount('morning_1'), 0);
    expect(state.adhkarCount('sleep_2'), 1);
  });
}
