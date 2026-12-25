import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/prayer_times.dart';

void main() {
  group('طريقة الحساب التلقائية حسب المدينة', () {
    test('مصر بتاخد الهيئة المصرية العامة للمساحة', () {
      for (final id in ['sohag', 'cairo', 'alex', 'aswan', 'matrouh']) {
        expect(
          defaultMethodForCity(Cities.byId(id)),
          CalcMethod.egyptian,
          reason: 'مدينة $id لازم تكون الهيئة المصرية',
        );
      }
    });

    test('السعودية بتاخد أم القرى', () {
      for (final id in ['makkah', 'madinah', 'riyadh', 'jeddah']) {
        expect(defaultMethodForCity(Cities.byId(id)), CalcMethod.ummAlQura);
      }
    });

    test('باقي الدول بترجع لرابطة العالم الإسلامي', () {
      for (final id in ['dubai', 'london', 'istanbul', 'newyork', 'khartoum']) {
        expect(defaultMethodForCity(Cities.byId(id)), CalcMethod.mwl);
      }
    });
  });
}
