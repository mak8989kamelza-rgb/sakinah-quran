import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/tafsir_service.dart';
import '../../widgets/common.dart';

/// شيت التفسير اللي بيفتح من جوه قارئ السورة.
Future<void> showTafsirSheet(
  BuildContext context, {
  required Surah surah,
  required int ayahNumber,
}) {
  final palette = context.palette;
  final tafsir = TafsirService.instance.forAyah(surah.number, ayahNumber);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.accent.withValues(alpha: 0.25)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.menu_book_rounded, size: 17, color: palette.accent),
                const SizedBox(width: 8),
                Text(
                  'التفسير الميسر · ${surah.name} ${toArabicDigits(ayahNumber)}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close_rounded,
                      size: 18, color: Theme.of(context).hintColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              surah.ayahs[ayahNumber - 1],
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 19,
                height: 1.9,
                color: context.isDark ? palette.accentSoft : palette.deep,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: palette.accent
                    .withValues(alpha: context.isDark ? 0.12 : 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                tafsir ?? 'التفسير مش متاح للآية دي.',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  height: 1.9,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'المصدر: التفسير الميسر · مجمع الملك فهد لطباعة المصحف الشريف',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 9,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
