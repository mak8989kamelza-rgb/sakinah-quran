import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/mushaf_repository.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// مصحف بالصفحات: ٦٠٤ صفحة على ترتيب مصحف المدينة.
class MushafPagesScreen extends StatefulWidget {
  const MushafPagesScreen({super.key, this.initialPage});

  final int? initialPage;

  @override
  State<MushafPagesScreen> createState() => _MushafPagesScreenState();
}

class _MushafPagesScreenState extends State<MushafPagesScreen> {
  static const _kPage = 'mushaf_page';

  MushafRepository? _repo;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final repo = await MushafRepository.load();
    if (!mounted) return;
    setState(() {
      _repo = repo;
      _page = (widget.initialPage ?? prefs.getInt(_kPage) ?? 1)
          .clamp(1, MushafRepository.pageCount);
    });
    if (widget.initialPage != null) {
      prefs.setInt(_kPage, _page);
    }
  }

  void _go(int delta) {
    final target = (_page + delta).clamp(1, MushafRepository.pageCount);
    if (target == _page) return;
    setState(() => _page = target);
    SharedPreferences.getInstance().then((p) => p.setInt(_kPage, target));
  }

  Future<void> _jump(QuranData data) async {
    final controller = TextEditingController(text: '$_page');
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('روح لصفحة',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: '١ – ٦٠٤'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              final n = int.tryParse(controller.text.trim());
              Navigator.pop(ctx, n);
            },
            child: const Text('روح'),
          ),
        ],
      ),
    );
    if (value == null) return;
    final target = value.clamp(1, MushafRepository.pageCount);
    setState(() => _page = target);
    SharedPreferences.getInstance().then((p) => p.setInt(_kPage, target));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = AppScope.of(context).quran.data;
    final repo = _repo;

    if (data == null || repo == null) {
      return const PremiumPage(
        title: 'المصحف بالصفحات',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final ayahs = repo.ayahsOf(_page, data);

    return PremiumPage(
      title: 'المصحف',
      subtitle: 'مصحف المدينة · ٦٠٤ صفحة',
      actions: [
        GestureDetector(
          onTap: () => _jump(data),
          child: Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.my_location_rounded, size: 15, color: palette.accent),
                const SizedBox(width: 5),
                Text(
                  toArabicDigits(_page),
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
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              children: [
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final ayah in ayahs) ...[
                        if (ayah.startsSurah) _SurahBand(name: repo.surahName(ayah.surah, data)),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: ayah.text),
                                TextSpan(
                                  text: ' ۝${toArabicDigits(ayah.ayah)} ',
                                  style: TextStyle(
                                    fontSize: 21,
                                    color: palette.accent,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.justify,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 23,
                              height: 2.1,
                              color: context.isDark
                                  ? AppColors.cream
                                  : palette.deep,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Center(
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.accent.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            toArabicDigits(_page),
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: palette.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            decoration: BoxDecoration(
              color: context.isDark ? palette.darkBg : palette.lightBg,
              border: Border(
                top: BorderSide(color: palette.accent.withValues(alpha: 0.15)),
              ),
            ),
            child: Row(
              children: [
                _PageButton(
                  icon: Icons.chevron_right_rounded,
                  label: 'اللي قبلها',
                  onTap: _page > 1 ? () => _go(-1) : null,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'صفحة ${toArabicDigits(_page)} من ٦٠٤',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: palette.accent,
                        ),
                      ),
                      Text(
                        '${toArabicDigits(ayahs.length)} ${_ayahWord(ayahs.length)} في الصفحة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                _PageButton(
                  icon: Icons.chevron_left_rounded,
                  label: 'اللي بعدها',
                  onTap: _page < MushafRepository.pageCount ? () => _go(1) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// صيغة العدد مع كلمة «آية» بالعربي الصح.
String _ayahWord(int count) {
  if (count == 1) return 'آية واحدة';
  if (count == 2) return 'آيتان';
  if (count >= 3 && count <= 10) return 'آيات';
  return 'آية';
}

class _SurahBand extends StatelessWidget {
  const _SurahBand({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 12, top: 4),
      padding: const EdgeInsets.symmetric(vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.accent.withValues(alpha: 0.3)),
      ),
      child: Text(
        'سورة $name',
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: palette.accent,
        ),
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.accent.withValues(alpha: enabled ? 0.12 : 0.04),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: enabled
                  ? palette.accent
                  : Theme.of(context).hintColor.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: enabled
                    ? palette.accent
                    : Theme.of(context).hintColor.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
