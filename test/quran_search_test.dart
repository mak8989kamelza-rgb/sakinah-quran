import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/quran_repository.dart';

const _fixture = {
  'source': 'اختبار',
  'surahs': [
    {
      'n': 1,
      'name': 'الفاتحة',
      'en': 'Al-Faatiha',
      'rev': 'مكية',
      'ayahs': [
        'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
        'ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ',
        'ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
      ],
    },
    {
      'n': 2,
      'name': 'البقرة',
      'en': 'Al-Baqara',
      'rev': 'مدنية',
      'ayahs': [
        'الٓمٓ',
        'ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِۛ هُدࣰ ى لِّلۡمُتَّقِينَ',
      ],
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('تطبيع النص يزيل التشكيل ويوحّد الحروف', () {
    expect(normalizeArabic('ٱلرَّحۡمَٰنِ'), 'الرحمن');
    expect(normalizeArabic('إِنَّمَا'), 'انما');
    expect(normalizeArabic('صَلَاة'), 'صلاه');
    expect(normalizeArabic('  فاطمة  '), 'فاطمه');
  });

  test('البحث يجد الآية بدون تشكيل', () async {
    final repo = QuranRepository(loader: (_) async => jsonEncode(_fixture));
    await repo.load();
    final hits = repo.search('الرحمن');
    expect(hits.length, 2);
    expect(hits.first.surahNumber, 1);
    expect(hits.first.ayahNumber, 1);
    expect(hits[1].ayahNumber, 3);
  });

  test('البحث يتجاهل التشكيل في الاستعلام أيضًا', () async {
    final repo = QuranRepository(loader: (_) async => jsonEncode(_fixture));
    await repo.load();
    final withDiacritics = repo.search('ٱلۡحَمۡدُ');
    final withoutDiacritics = repo.search('الحمد');
    expect(withDiacritics.length, 1);
    expect(withoutDiacritics.length, 1);
    expect(withDiacritics.first.ayahNumber, 2);
  });

  test('البحث يرجع نتائج من أكثر من سورة', () async {
    final repo = QuranRepository(loader: (_) async => jsonEncode(_fixture));
    await repo.load();
    final hits = repo.search('هدى');
    expect(hits, isNotEmpty);
    expect(hits.first.surahNumber, 2);
  });

  test('البحث الفارغ لا يرجع نتائج ويحترم الحد الأقصى', () async {
    final repo = QuranRepository(loader: (_) async => jsonEncode(_fixture));
    await repo.load();
    expect(repo.search(''), isEmpty);
    expect(repo.search('   '), isEmpty);
    expect(repo.search('الرحيم', limit: 1).length, 1);
  });

  test('تحميل السور وبياناتها', () async {
    final repo = QuranRepository(loader: (_) async => jsonEncode(_fixture));
    await repo.load();
    expect(repo.data!.surahs.length, 2);
    expect(repo.surah(2).name, 'البقرة');
    expect(repo.surah(2).ayahCount, 2);
    expect(repo.surah(1).revelation, 'مكية');
  });
}
