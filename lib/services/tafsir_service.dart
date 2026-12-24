import 'dart:convert';

import 'package:flutter/services.dart';

/// التفسير الميسر · نص كامل محفوظ جوه التطبيق (أوفلاين).
///
/// المصدر: التفسير الميسر — نخبة من العلماء، مجمع الملك فهد لطباعة المصحف الشريف.
/// الترخيص: KFGQPC Mushaf terms (استخدام شخصي وتجاري مجانًا، بدون تعديل النص).
class TafsirService {
  TafsirService._();

  static final TafsirService instance = TafsirService._();

  Map<String, Map<String, String>>? _data;
  bool _loading = false;

  bool get isLoaded => _data != null;

  Future<void> load() async {
    if (_data != null || _loading) return;
    _loading = true;
    try {
      final raw = await rootBundle.loadString('assets/tafsir/muyassar.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _data = decoded.map(
        (surah, ayahs) => MapEntry(
          surah,
          (ayahs as Map<String, dynamic>).map(
            (ayah, text) => MapEntry(ayah, text as String),
          ),
        ),
      );
    } finally {
      _loading = false;
    }
  }

  String? forAyah(int surah, int ayah) => _data?['$surah']?['$ayah'];
}
