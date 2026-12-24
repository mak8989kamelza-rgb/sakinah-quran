import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

/// تطبيع النص العربي للبحث: إزالة التشكيل وتوحيد الحروف.
String normalizeArabic(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    // التشكيل وعلامات الوقف والأرقام الصغيرة
    if ((rune >= 0x0610 && rune <= 0x061A) ||
        (rune >= 0x064B && rune <= 0x065F) ||
        (rune >= 0x0670 && rune <= 0x0670) ||
        (rune >= 0x06D6 && rune <= 0x06ED) ||
        (rune >= 0x08D3 && rune <= 0x08FF) ||
        rune == 0x0640 ||
        rune == 0x0653) {
      continue;
    }
    var ch = String.fromCharCode(rune);
    switch (ch) {
      case 'أ':
      case 'إ':
      case 'آ':
      case 'ٱ':
      case 'ٲ':
      case 'ٳ':
        ch = 'ا';
        break;
      case 'ى':
      case 'ي':
      case 'ئ':
        ch = 'ي';
        break;
      case 'ؤ':
        ch = 'و';
        break;
      case 'ة':
        ch = 'ه';
        break;
    }
    buffer.write(ch);
  }
  // إزالة كل المسافات حتى تُطابَق الكلمات المقطوعة بعلامات الوقف مثل «هُدࣰ ى».
  return buffer
      .toString()
      .replaceAll(RegExp(r'[^\u0621-\u064A\u0660-\u0669a-zA-Z0-9]'), '');
}

/// مستودع نص القرآن: تحميل، بحث، وتجهيز فهرس البحث.
class QuranRepository {
  QuranRepository({Future<String> Function(String path)? loader})
      : _loader = loader ?? rootBundle.loadString;

  final Future<String> Function(String path) _loader;

  QuranData? _data;
  List<String>? _normalizedAyahs;
  bool _indexing = false;

  QuranData? get data => _data;
  bool get isLoaded => _data != null;

  Future<QuranData> load() async {
    if (_data != null) return _data!;
    final raw = await _loader('assets/quran/quran.json');
    _data = QuranData.fromJsonString(raw);
    return _data!;
  }

  Surah surah(int number) => _data!.surahs[number - 1];

  /// يبني فهرس البحث مرة واحدة (يُستدعى في الخلفية عند الحاجة).
  void buildIndex() {
    if (_normalizedAyahs != null || _data == null || _indexing) return;
    _indexing = true;
    final flat = <String>[];
    for (final s in _data!.surahs) {
      for (final a in s.ayahs) {
        flat.add(normalizeArabic(a));
      }
    }
    _normalizedAyahs = flat;
    _indexing = false;
  }

  /// رقم الآية التراكمي في المصحف كله (١..٦٢٣٦) — بيستخدم لحساب تقدّم الختمة.
  int cumulativeIndex(int surahNumber, int ayahNumber) {
    if (_data == null) return 0;
    var total = 0;
    for (final s in _data!.surahs) {
      if (s.number < surahNumber) {
        total += s.ayahCount;
        continue;
      }
      total += (ayahNumber - 1).clamp(0, s.ayahCount - 1);
      break;
    }
    return total;
  }

  /// يحوّل رقم آية تراكمي إلى (سورة، آية).
  ({int surah, int ayah}) positionForIndex(int index) {
    var remaining = index;
    for (final s in _data!.surahs) {
      if (remaining < s.ayahCount) {
        return (surah: s.number, ayah: remaining + 1);
      }
      remaining -= s.ayahCount;
    }
    return (surah: 114, ayah: 6);
  }

  /// بحث في كل آيات القرآن. يعيد أول [limit] نتيجة.
  List<SearchHit> search(String query, {int limit = 100}) {
    final q = normalizeArabic(query);
    if (q.isEmpty || _data == null) return const [];
    buildIndex();
    final index = _normalizedAyahs!;
    final hits = <SearchHit>[];
    var cursor = 0;
    for (final surah in _data!.surahs) {
      for (var i = 0; i < surah.ayahs.length; i++) {
        if (index[cursor].contains(q)) {
          hits.add(SearchHit(
            surahNumber: surah.number,
            surahName: surah.name,
            ayahNumber: i + 1,
            text: surah.ayahs[i],
          ));
          if (hits.length >= limit) return hits;
        }
        cursor++;
      }
    }
    return hits;
  }
}
