import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/features/home/home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('المسافة بين التنوين والألف بتتشال للعرض بس', () {
    const raw = 'وَٱللَّهُ أَنۢبَتَكُم مِّنَ ٱلۡأَرۡضِ نَبَاتࣰ ا';
    final shown = ayahForDisplay(raw);
    expect(shown.endsWith('نَبَاتࣰا'), isTrue);
    expect(shown.contains('ࣰ '), isFalse);
  });

  test('كل آيات المصحف: العرض ما بيضيّعش أي حرف', () {
    return rootBundle.loadString('assets/quran/quran.json').then((raw) {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final surahs = data['surahs'] as List<dynamic>;
      var checked = 0;
      for (final s in surahs) {
        final ayahs = (s as Map<String, dynamic>)['ayahs'] as List<dynamic>;
        for (final a in ayahs) {
          final original = a as String;
          final shown = ayahForDisplay(original);
          // نفس الحروف بالظبط، الفرق الوحيد ممكن يكون مسافة واحدة اتشالت.
          final strippedOriginal = original.replaceAll(' ', '');
          final strippedShown = shown.replaceAll(' ', '');
          expect(strippedShown, strippedOriginal,
              reason: 'نص الآية اتغيّر في العرض');
          checked++;
        }
      }
      expect(checked, 6236);
    });
  });

}
