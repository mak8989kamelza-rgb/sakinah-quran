import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// مصحف الأطفال: قصار السور بخط كبير، وتعليم «حفظتها» مع شهادة إتمام.
class KidsScreen extends StatelessWidget {
  const KidsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final palette = context.palette;
    final memorized = state.kidsMemorized.length;
    // آخر ٢٠ سورة (من الناس لأعلى).
    final surahs = [
      for (var n = 114; n > 94; n--) scope.quran.surah(n),
    ];

    return PremiumPage(
      title: 'مصحف الأطفال',
      subtitle: 'قصار السور بخط كبير',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              children: [
                Icon(Icons.emoji_events_rounded,
                    size: 34, color: palette.accentSoft),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${toArabicDigits(memorized)} من ${toArabicDigits(surahs.length)} سورة',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        memorized == 0
                            ? 'اختار سورة، اقراها بصوت عالي، وبعدين علّم «حفظتها»'
                            : memorized == surahs.length
                                ? 'ما شاء الله · خلّصت كل السور!'
                                : 'كمّل، فاضل ${toArabicDigits(surahs.length - memorized)} سورة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10.5,
                          height: 1.7,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final surah in surahs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _KidsSurahScreen(surahNumber: surah.number),
                  ),
                ),
                child: SoftCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.accent.withValues(alpha: 0.14),
                        ),
                        child: Text(
                          toArabicDigits(surah.number),
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: palette.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              surah.name,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${toArabicDigits(surah.ayahCount)} آية',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10.5,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (state.isMemorized(surah.number))
                        Icon(Icons.verified_rounded,
                            size: 20, color: palette.accent),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KidsSurahScreen extends StatelessWidget {
  const _KidsSurahScreen({required this.surahNumber});

  final int surahNumber;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final palette = context.palette;
    final surah = scope.quran.surah(surahNumber);

    return Scaffold(
      appBar: AppBar(
        title: Text(surah.name,
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 16)),
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            for (var i = 0; i < surah.ayahs.length; i++) ...[
              Text(
                surah.ayahs[i],
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 28,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  '﴿${toArabicDigits(i + 1)}﴾',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: palette.accent,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: () => state.toggleMemorized(surahNumber),
              icon: Icon(
                state.isMemorized(surahNumber)
                    ? Icons.check_circle_rounded
                    : Icons.check_circle_outline_rounded,
                size: 18,
              ),
              label: Text(
                state.isMemorized(surahNumber) ? 'محفوظة ✓' : 'حفظتها',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
