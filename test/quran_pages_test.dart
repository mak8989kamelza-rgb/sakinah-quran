import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/models.dart';

/// يتحقق إن خريطة صفحات المصحف (٦٠٤ صفحة) سليمة ومطابقة لنص القرآن المخزّن.
void main() {
  late QuranData quran;
  late List<Map<String, dynamic>> pages;

  setUpAll(() {
    quran = QuranData.fromJsonString(
        File('assets/quran/quran.json').readAsStringSync());
    final raw = jsonDecode(
            File('assets/data/quran_pages.json').readAsStringSync())
        as Map<String, dynamic>;
    pages = (raw['pages'] as List).cast<Map<String, dynamic>>();
    expect(raw['source'], isNotEmpty);
  });

  test('٦٠٤ صفحة بالظبط وكلها مرتّبة', () {
    expect(pages.length, 604);
    expect(pages.first['p'], 1);
    expect(pages.last['p'], 604);
    expect(pages.first['s'], 1);
    expect(pages.first['a'], 1);

    var prev = 0;
    for (final page in pages) {
      final flat = (page['s'] as int) * 1000 + (page['a'] as int);
      expect(flat, greaterThan(prev), reason: 'الصفحة ${page['p']} مش مرتّبة');
      prev = flat;
    }
  });

  test('مجموع آيات الصفحات = ٦٢٣٦ (كل القرآن مرة واحدة)', () {
    var total = 0;
    for (var i = 0; i < pages.length; i++) {
      final s = pages[i]['s'] as int;
      final a = pages[i]['a'] as int;
      final nextS = i + 1 < pages.length ? pages[i + 1]['s'] as int : 115;
      final nextA = i + 1 < pages.length ? pages[i + 1]['a'] as int : 1;

      if (nextS == s) {
        total += nextA - a;
      } else {
        total += quran.surahs[s - 1].ayahCount - a + 1;
        for (var k = s + 1; k < nextS; k++) {
          total += quran.surahs[k - 1].ayahCount;
        }
        total += nextA - 1;
      }
    }
    expect(total, 6236);
  });

  test('آخر صفحة فيها قصار السور (الإخلاص والفلق والناس)', () {
    final last = pages.last;
    expect(last['s'], 112);
    expect(last['a'], 1);
  });
}
