import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/models.dart';
import 'package:sakinah/data/mushaf_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late QuranData quran;
  late MushafRepository repo;

  setUpAll(() async {
    quran = QuranData.fromJsonString(
        File('assets/quran/quran.json').readAsStringSync());
    final raw = File('assets/data/quran_pages.json').readAsStringSync();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
      final key = utf8.decode(message!.buffer.asUint8List());
      if (key == 'assets/data/quran_pages.json') {
        return ByteData.view(Uint8List.fromList(utf8.encode(raw)).buffer);
      }
      return null;
    });
    repo = await MushafRepository.load();
  });

  test('صفحة ٢ فيها ٥ آيات بس (البقرة ١–٥)', () {
    final ayahs = repo.ayahsOf(2, quran);
    expect(ayahs.length, 5);
    expect(ayahs.first.surah, 2);
    expect(ayahs.first.ayah, 1);
    expect(ayahs.first.startsSurah, isTrue);
    expect(ayahs.last.ayah, 5);
  });

  test('صفحة ١ فيها الفاتحة كلها (٧ آيات)', () {
    final ayahs = repo.ayahsOf(1, quran);
    expect(ayahs.length, 7);
    expect(ayahs.every((a) => a.surah == 1), isTrue);
  });

  test('آخر صفحة فيها الإخلاص والفلق والناس (١٥ آية)', () {
    final ayahs = repo.ayahsOf(604, quran);
    expect(ayahs.length, 15);
    expect(ayahs.where((a) => a.startsSurah).map((a) => a.surah).toList(),
        [112, 113, 114]);
  });

  test('مجموع آيات كل الصفحات = ٦٢٣٦', () {
    var total = 0;
    for (var page = 1; page <= MushafRepository.pageCount; page++) {
      total += repo.ayahsOf(page, quran).length;
    }
    expect(total, 6236);
  });
}
