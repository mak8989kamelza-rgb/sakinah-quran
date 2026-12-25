import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/hisn_repository.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// «حصن المسلم» كامل: ١٣٤ باب من أذكار الكتاب والسنة، بحث في العناوين.
class HisnScreen extends StatefulWidget {
  const HisnScreen({super.key, this.initialChapterId});

  /// لو اتبعت رقم باب (من لينك أو من شاشة تانية) بيفتحه على طول.
  final int? initialChapterId;

  @override
  State<HisnScreen> createState() => _HisnScreenState();
}

class _HisnScreenState extends State<HisnScreen> {
  HisnBook? _book;
  String _query = '';

  @override
  void initState() {
    super.initState();
    HisnRepository.load().then((book) {
      if (!mounted) return;
      setState(() => _book = book);
      final wanted = widget.initialChapterId;
      if (wanted != null) {
        for (final chapter in book.chapters) {
          if (chapter.id == wanted) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HisnChapterScreen(
                  chapter: chapter,
                  source: book.source,
                ),
              ),
            );
            break;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final book = _book;
    final chapters = book?.search(_query) ?? const <HisnChapter>[];

    return PremiumPage(
      title: 'حصن المسلم',
      subtitle: book == null ? 'بيحمّل…' : '${toArabicDigits(book.chapters.length)} باب',
      child: book == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
              children: [
                SoftCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      icon: Icon(Icons.search_rounded,
                          size: 19, color: palette.accent),
                      hintText: 'دوّر على باب… مثال: النوم، السفر، الطعام',
                      hintStyle: const TextStyle(
                          fontFamily: 'Cairo', fontSize: 12.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final chapter in chapters)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SoftCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HisnChapterScreen(
                            chapter: chapter,
                            source: book.source,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: palette.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              toArabicDigits(chapter.id),
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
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
                                  chapter.title,
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${toArabicDigits(chapter.texts.length)} ذكر',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 10.5,
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_left_rounded,
                              size: 20, color: Theme.of(context).hintColor),
                        ],
                      ),
                    ),
                  ),
                if (chapters.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'مفيش باب بالاسم ده. جرّب كلمة تانية.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// نص باب واحد مع مصدره.
class HisnChapterScreen extends StatelessWidget {
  const HisnChapterScreen({
    super.key,
    required this.chapter,
    required this.source,
  });

  final HisnChapter chapter;
  final String source;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return PremiumPage(
      title: chapter.title,
      subtitle: 'حصن المسلم',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          for (final text in chapter.texts)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Text(
                  text,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 19,
                    height: 1.95,
                    color: context.isDark ? AppColors.cream : palette.deep,
                  ),
                ),
              ),
            ),
          if (chapter.footnote.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                chapter.footnote,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  height: 1.7,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            'المصدر: $source',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 9.5,
              height: 1.7,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }
}
