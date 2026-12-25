import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// يتحقق إن ملف حصن المسلم الكامل سليم: كل باب عنده عنوان ونص، ومفيش باب فاضي.
void main() {
  test('ملف حصن المسلم الكامل سليم', () {
    final raw = File('assets/data/hisn_full.json').readAsStringSync();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final chapters = (data['chapters'] as List).cast<Map<String, dynamic>>();

    expect(chapters.length, greaterThan(100));
    expect(data['source'], isNotEmpty);

    final titles = <String>{};
    for (final c in chapters) {
      final title = (c['title'] as String).trim();
      expect(title, isNotEmpty, reason: 'باب من غير عنوان');
      expect(titles.add(title), isTrue, reason: 'عنوان مكرر: $title');
      final texts = (c['texts'] as List).cast<String>();
      expect(texts, isNotEmpty, reason: 'باب فاضي: $title');
      for (final t in texts) {
        expect(t.trim(), isNotEmpty);
      }
    }
  });
}
