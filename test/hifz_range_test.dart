import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/models.dart';
import 'package:sakinah/features/quran/hifz_screen.dart';

void main() {
  late QuranData data;

  setUpAll(() {
    final raw = File('assets/quran/quran.json').readAsStringSync();
    data = QuranData.fromJsonString(raw);
  });

  test('نطاق الحفظ بيتبع عدد آيات السورة المختارة', () {
    final fatiha = hifzRangeForSurah(data.surahs[0]);
    expect(fatiha.from, 1);
    expect(fatiha.to, 7);
    expect(fatiha.current, 1);

    final maida = hifzRangeForSurah(data.surahs[4]);
    expect(maida.to, 120);

    expect(hifzRangeForSurah(data.surahs[1]).to, 286);
    expect(hifzRangeForSurah(data.surahs[113]).to, 6);
    expect(maida.to == fatiha.to, isFalse);
  });

  test('كل سورة في الملف عدد آياتها صح ومطابق للاسم', () {
    expect(data.surahs.length, 114);
    expect(data.surahs[0].name, 'الفاتحة');
    expect(data.surahs[4].name, 'المائدة');
    expect(data.surahs[113].name, 'الناس');
    for (final s in data.surahs) {
      expect(s.ayahs.length, s.ayahCount);
      expect(s.ayahs, isNotEmpty);
    }
  });
}
