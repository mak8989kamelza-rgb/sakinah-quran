import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/prayer_times.dart';

void main() {
  test('الافتراضي سوهاج وطهطا مش في القايمة', () {
    expect(Cities.defaultCityId, 'sohag');
    expect(Cities.byId(Cities.defaultCityId).name, 'سوهاج');
    expect(Cities.all.any((c) => c.id == 'tahta'), isFalse);
    expect(Cities.all.any((c) => c.name.contains('طهطا')), isFalse);
  });

  test('كل محافظات مصر موجودة', () {
    const gov = [
      'القاهرة', 'الجيزة', 'الإسكندرية', 'القليوبية', 'الشرقية', 'الدقهلية',
      'الغربية', 'المنوفية', 'كفر الشيخ', 'البحيرة', 'دمياط', 'بورسعيد',
      'الإسماعيلية', 'السويس', 'شمال سيناء', 'جنوب سيناء', 'بني سويف',
      'الفيوم', 'المنيا', 'أسيوط', 'سوهاج', 'قنا', 'الأقصر', 'أسوان',
      'البحر الأحمر', 'الوادي الجديد', 'مطروح',
    ];
    for (final g in gov) {
      expect(Cities.all.any((c) => c.name.startsWith(g)), isTrue,
          reason: 'المحافظة $g ناقصة');
    }
  });

  test('البحث بيلاقي بأشكال الكتابة المختلفة', () {
    expect(Cities.search('سوهاج').first.id, 'sohag');
    expect(Cities.search('اسيوط').any((c) => c.id == 'asyut'), isTrue);
    expect(Cities.search('الإسكندرية').any((c) => c.id == 'alex'), isTrue);
    expect(Cities.search('القاهره').any((c) => c.id == 'cairo'), isTrue);
    expect(Cities.search('الزقازيق').first.id, 'sharqia');
    expect(Cities.search('').length, Cities.all.length);
  });
}
