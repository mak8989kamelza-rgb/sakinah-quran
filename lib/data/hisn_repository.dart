import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// باب من أبواب حصن المسلم.
class HisnChapter {
  const HisnChapter({
    required this.id,
    required this.title,
    required this.footnote,
    required this.texts,
  });

  final int id;
  final String title;
  final String footnote;
  final List<String> texts;

  factory HisnChapter.fromJson(Map<String, dynamic> json) => HisnChapter(
        id: json['id'] as int,
        title: (json['title'] as String).trim(),
        footnote: (json['footnote'] as String?)?.trim() ?? '',
        texts: (json['texts'] as List).map((e) => e as String).toList(),
      );
}

/// الكتاب كامل: المصدر + الأبواب.
class HisnBook {
  const HisnBook({required this.source, required this.chapters});

  final String source;
  final List<HisnChapter> chapters;

  static HisnBook fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return HisnBook(
      source: (map['source'] as String?) ?? '',
      chapters: (map['chapters'] as List)
          .map((e) => HisnChapter.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// بحث بسيط في عناوين الأبواب (بيتجاهل التشكيل والهمزات).
  List<HisnChapter> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return chapters;
    return chapters.where((c) => _normalize(c.title).contains(q)).toList();
  }

  static String _normalize(String input) {
    var t = input.trim();
    t = t.replaceAll(RegExp('[\u064B-\u0652\u0670]'), '');
    t = t.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا');
    t = t.replaceAll('ى', 'ي').replaceAll('ة', 'ه');
    t = t.replaceAll('ـ', '');
    return t;
  }
}

class HisnRepository {
  static Future<HisnBook> load() async {
    final raw = await rootBundle.loadString('assets/data/hisn_full.json');
    return HisnBook.fromJsonString(raw);
  }
}
