import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakinah/data/models.dart';
import 'package:sakinah/features/tafsir/tafsir_sheet.dart';
import 'package:sakinah/services/tafsir_service.dart';

void main() {
  testWidgets('شيت التفسير بيفتح ويوري نص التفسير الميسر', (tester) async {
    await tester.runAsync(() => TafsirService.instance.load());
    final surah = Surah(
      number: 112,
      name: 'الإخلاص',
      englishName: 'Al-Ikhlas',
      revelation: 'مكية',
      ayahs: [
        'قُلْ هُوَ اللَّهُ أَحَدٌ',
        'اللَّهُ الصَّمَدُ',
        'لَمْ يَلِدْ وَلَمْ يُولَدْ',
        'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showTafsirSheet(
                    context,
                    surah: surah,
                    ayahNumber: 1,
                  ),
                  child: const Text('افتح'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('افتح'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('التفسير الميسر'), findsWidgets);
    expect(find.textContaining('المتفرد'), findsWidgets);
  });
}
