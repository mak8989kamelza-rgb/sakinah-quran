import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

/// بداية صفحة في مصحف المدينة.
class MushafPageStart {
  const MushafPageStart({
    required this.page,
    required this.surah,
    required this.ayah,
  });

  final int page;
  final int surah;
  final int ayah;
}

/// آية على صفحة، مع علم لو الصفحة فيها بداية سورة.
class MushafAyah {
  const MushafAyah({
    required this.surah,
    required this.ayah,
    required this.text,
    required this.startsSurah,
  });

  final int surah;
  final int ayah;
  final String text;
  final bool startsSurah;
}

/// خريطة صفحات المصحف (٦٠٤) + تجهيز محتوى الصفحة من نص القرآن المخزّن.
class MushafRepository {
  MushafRepository._(this.source, this._starts);

  final String source;
  final List<MushafPageStart> _starts;

  static const pageCount = 604;

  static Future<MushafRepository> load() async {
    final raw = await rootBundle.loadString('assets/data/quran_pages.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final starts = (map['pages'] as List)
        .map((e) => MushafPageStart(
              page: (e as Map<String, dynamic>)['p'] as int,
              surah: e['s'] as int,
              ayah: e['a'] as int,
            ))
        .toList();
    return MushafRepository._((map['source'] ?? '') as String, starts);
  }

  List<MushafPageStart> get starts => List.unmodifiable(_starts);

  /// الصفحة اللي فيها آية معيّنة.
  int pageOf(int surah, int ayah) {
    var page = 1;
    for (final start in _starts) {
      if (start.surah < surah ||
          (start.surah == surah && start.ayah <= ayah)) {
        page = start.page;
      } else {
        break;
      }
    }
    return page;
  }

  /// آيات صفحة معيّنة بالترتيب، مع تعليم أول آية في كل سورة.
  List<MushafAyah> ayahsOf(int page, QuranData data) {
    final index = (page - 1).clamp(0, _starts.length - 1);
    final start = _starts[index];
    final next = index + 1 < _starts.length
        ? _starts[index + 1]
        : const MushafPageStart(page: pageCount + 1, surah: 115, ayah: 1);

    final out = <MushafAyah>[];
    var surah = start.surah;
    var ayah = start.ayah;
    while (surah < next.surah ||
        (surah == next.surah && ayah < next.ayah)) {
      if (surah < 1 || surah > data.surahs.length) break;
      final surahData = data.surahs[surah - 1];
      if (ayah < 1 || ayah > surahData.ayahCount) break;
      out.add(MushafAyah(
        surah: surah,
        ayah: ayah,
        text: surahData.ayahs[ayah - 1],
        startsSurah: ayah == 1,
      ));
      ayah++;
      if (ayah > surahData.ayahCount) {
        surah++;
        ayah = 1;
      }
    }
    return out;
  }

  String surahName(int number, QuranData data) {
    if (number < 1 || number > data.surahs.length) return '';
    return data.surahs[number - 1].name;
  }
}
