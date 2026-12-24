import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/tafsir_service.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';
import '../../widgets/tilawa_bar.dart';

class SurahScreen extends StatefulWidget {
  const SurahScreen({super.key, required this.surahNumber, this.initialAyah});

  final int surahNumber;
  final int? initialAyah;

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  final _scrollController = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  Timer? _saveTimer;
  int _visibleAyah = 1;

  @override
  void initState() {
    super.initState();
    _visibleAyah = widget.initialAyah ?? 1;
    // تحميل التفسير في الخلفية عشان يبقى جاهز لما تحتاجه
    TafsirService.instance.load().catchError((_) {});
    _positions.itemPositions.addListener(_onPositions);
    if (widget.initialAyah != null && widget.initialAyah! > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.jumpTo(index: widget.initialAyah!);
      });
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _positions.itemPositions.removeListener(_onPositions);
    super.dispose();
  }

  void _onPositions() {
    final visible = _positions.itemPositions.value;
    if (visible.isEmpty) return;
    final first = visible
        .where((p) => p.index > 0)
        .fold<int?>(null, (min, p) => min == null || p.index < min ? p.index : min);
    if (first == null) return;
    _visibleAyah = first; // رقم الآية = index لأن 0 ترويسة السورة
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), _persistPosition);
  }

  Future<void> _persistPosition() async {
    if (!mounted) return;
    final scope = AppScope.of(context);
    final state = scope.state;
    final previous = state.lastRead;
    final oldIndex = previous == null
        ? 0
        : scope.quran.cumulativeIndex(previous.surah, previous.ayah);
    final newIndex = scope.quran.cumulativeIndex(widget.surahNumber, _visibleAyah);
    await state.saveReadingPosition(widget.surahNumber, _visibleAyah);
    if (newIndex > oldIndex) {
      await state.addWirdAyahs(newIndex - oldIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final surah = scope.quran.surah(widget.surahNumber);
    final state = scope.state;
    final fontSize = 23.0 * state.fontScale;

    return PremiumPage(
      title: 'سورة ${surah.name}',
      subtitle: '${surah.revelation} • ${toArabicDigits(surah.ayahCount)} آية',
      actions: [
        IconButton(
          tooltip: 'تصغير الخط',
          icon: const Icon(Icons.text_decrease_rounded, size: 20),
          onPressed: () => state.setFontScale(state.fontScale - 0.1),
        ),
        IconButton(
          tooltip: 'تكبير الخط',
          icon: const Icon(Icons.text_increase_rounded, size: 20),
          onPressed: () => state.setFontScale(state.fontScale + 0.1),
        ),
      ],
      child: Column(
        children: [
          Expanded(
            child: ScrollablePositionedList.builder(
          itemScrollController: _scrollController,
          itemPositionsListener: _positions,
          itemCount: surah.ayahs.length + 1,
          padding: const EdgeInsets.only(bottom: 32),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _SurahHeader(surah: surah);
            }
            final ayahNumber = index;
            final isFavorite = state.isFavorite(surah.number, ayahNumber);
            return Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await state.saveReadingPosition(surah.number, ayahNumber);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم حفظ موضع القراءة عند الآية ${toArabicDigits(ayahNumber)}'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.gold.withValues(alpha: 0.16),
                              ),
                              child: Text(
                                toArabicDigits(ayahNumber),
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10.5,
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () => _showTafsir(context, surah, ayahNumber),
                              child: Icon(
                                Icons.menu_book_rounded,
                                size: 18,
                                color: AppColors.gold.withValues(alpha: 0.75),
                              ),
                            ),
                            const SizedBox(width: 14),
                            InkWell(
                              onTap: () => state.toggleFavorite(surah.number, ayahNumber),
                              child: Icon(
                                isFavorite
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 19,
                                color: isFavorite ? AppColors.gold : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          surah.ayahs[index - 1],
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'AmiriQuran',
                            fontSize: fontSize,
                            height: 2.0,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
            ),
          ),
          TilawaBar(surahNumber: surah.number, surahName: surah.name),
        ],
      ),
    );
  }

  Future<void> _showTafsir(
    BuildContext context,
    Surah surah,
    int ayahNumber,
  ) async {
    final palette = context.palette;
    final tafsir = TafsirService.instance.forAyah(surah.number, ayahNumber);
    await showModalBottomSheet<void>(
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
                  child: Icon(Icons.close_rounded, size: 18, color: Theme.of(context).hintColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                        color: palette.accent.withValues(alpha: context.isDark ? 0.12 : 0.07),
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
          ],
        ),
        ),
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final showBasmala = surah.number != 1 && surah.number != 9;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.midGreen, AppColors.deepGreen],
        ),
      ),
      child: Column(
        children: [
          Text(
            'سورة ${surah.name}',
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.softGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${surah.revelation} • ${toArabicDigits(surah.ayahCount)} آية',
            style: const TextStyle(fontSize: 11.5, color: Colors.white70),
          ),
          if (showBasmala) ...[
            const SizedBox(height: 16),
            const Text(
              'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: 24,
                color: Colors.white,
                height: 2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
