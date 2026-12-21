import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/core/app_state.dart';
import 'package:sakinah/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('يبدأ بدون موضع قراءة محفوظ', () async {
    final state = await AppState.load();
    expect(state.lastRead, isNull);
  });

  test('يحفظ آخر موضع قراءة ويسترجعه بعد إعادة التشغيل', () async {
    final state = await AppState.load();
    await state.saveReadingPosition(2, 255);
    expect(state.lastRead, const ReadingPosition(surah: 2, ayah: 255));

    final restarted = await AppState.load();
    expect(restarted.lastRead, const ReadingPosition(surah: 2, ayah: 255));
    expect(restarted.lastRead!.surah, 2);
    expect(restarted.lastRead!.ayah, 255);
  });

  test('يتجاهل موضع قراءة غير صالح', () async {
    final state = await AppState.load();
    await state.saveReadingPosition(0, 5);
    await state.saveReadingPosition(115, 5);
    expect(state.lastRead, isNull);
  });

  test('يحدّث الموضع عند الانتقال لسورة أخرى', () async {
    final state = await AppState.load();
    await state.saveReadingPosition(18, 10);
    await state.saveReadingPosition(36, 1);
    final restarted = await AppState.load();
    expect(restarted.lastRead, const ReadingPosition(surah: 36, ayah: 1));
  });

  test('المفضلة تُحفظ وتُزال', () async {
    final state = await AppState.load();
    expect(state.isFavorite(1, 1), isFalse);
    await state.toggleFavorite(1, 1);
    expect(state.isFavorite(1, 1), isTrue);
    await state.toggleFavorite(1, 1);
    expect(state.isFavorite(1, 1), isFalse);

    await state.toggleFavorite(112, 3);
    final restarted = await AppState.load();
    expect(restarted.isFavorite(112, 3), isTrue);
    expect(restarted.favorites.length, 1);
  });
}
