import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../services/tafsir_service.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// التفسير الميسر لكل آية · أوفلاين بالكامل.
class TafsirScreen extends StatefulWidget {
  const TafsirScreen({super.key, this.initialSurah});

  final int? initialSurah;

  @override
  State<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends State<TafsirScreen> {
  final _service = TafsirService.instance;
  bool _ready = false;
  late int _surahNumber;
  List<Surah> _surahs = const [];

  bool _started = false;

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.initialSurah ?? 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _boot();
  }

  Future<void> _boot() async {
    final repo = AppScope.of(context).quran;
    final data = repo.isLoaded ? repo.data! : await repo.load();
    await _service.load();
    if (!mounted) return;
    setState(() {
      _surahs = data.surahs;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final surah = _ready ? _surahs[_surahNumber - 1] : null;

    return PremiumPage(
      title: 'التفسير الميسر',
      subtitle: _ready
          ? 'سورة ${surah!.name} · ${toArabicDigits(surah.ayahCount)} ${surah.ayahCount >= 3 && surah.ayahCount <= 10 ? 'آيات' : 'آية'}'
          : 'بيحمّل',
      actions: [
        if (_ready)
          PopupMenuButton<int>(
            tooltip: 'اختار السورة',
            onSelected: (v) => setState(() => _surahNumber = v),
            itemBuilder: (_) => [
              for (final s in _surahs)
                PopupMenuItem<int>(
                  value: s.number,
                  child: Text(
                    '${toArabicDigits(s.number)}. ${s.name}',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
                  ),
                ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded, size: 15, color: palette.accent),
                  const SizedBox(width: 5),
                  Text(
                    'السور',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: palette.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
      child: !_ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 26),
              children: [
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(
                    children: [
                      Icon(Icons.verified_rounded, size: 16, color: palette.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'التفسير الميسر · نخبة من العلماء، مجمع الملك فهد لطباعة المصحف الشريف',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 9.5,
                            height: 1.6,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < surah!.ayahCount; i++) ...[
                  SoftCard(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          surah.ayahs[i],
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'AmiriQuran',
                            fontSize: 19,
                            height: 1.9,
                            color: context.isDark ? palette.accentSoft : palette.deep,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: context.isDark ? 0.12 : 0.07),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _service.forAyah(surah.number, i + 1) ?? 'التفسير مش متاح للآية دي.',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11.5,
                              height: 1.9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }
}
