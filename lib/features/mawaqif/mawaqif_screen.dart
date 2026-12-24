import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// أذكار المواقف: أذكار مرتّبة حسب الموقف (خروج، مسجد، طعام، غضب...) مع مصدر كل ذكر.
class MawaqifScreen extends StatefulWidget {
  const MawaqifScreen({super.key});

  @override
  State<MawaqifScreen> createState() => _MawaqifScreenState();
}

class _MawaqifScreenState extends State<MawaqifScreen> {
  List<({String title, List<String> texts, String source})> _items = const [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/adhkar_mawaqif.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final list = (data['categories'] as List)
          .map((e) => e as Map<String, dynamic>)
          .map((m) => (
                title: m['title'] as String,
                texts: (m['text'] as List).cast<String>(),
                source: (m['source'] as String?) ?? '',
              ))
          .toList();
      if (!mounted) return;
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filtered = _query.isEmpty
        ? _items
        : _items.where((i) => i.title.contains(_query)).toList();

    return PremiumPage(
      title: 'أذكار المواقف',
      subtitle: 'ذكر كل موقف في وقته · حصن المسلم',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: TextField(
              textDirection: TextDirection.rtl,
              onChanged: (v) => setState(() => _query = v.trim()),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
              decoration: InputDecoration(
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, size: 18, color: palette.accent),
                hintText: 'دوّر على الموقف (خروج، طعام، غضب...)',
                hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            for (var i = 0; i < filtered.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SoftCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: () => _openDhikr(context, filtered[i], i),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.accent.withValues(alpha: 0.14),
                        ),
                        child: Icon(Icons.place_rounded,
                            size: 15, color: palette.accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          filtered[i].title,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_back_ios_new_rounded,
                          size: 12, color: Theme.of(context).hintColor),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 6),
          Text(
            'المصدر: حصن المسلم · سعيد بن علي بن وهف القحطاني، ومصدر كل ذكر مكتوب تحته (البخاري/مسلم/أبو داود...).',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10,
              height: 1.8,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
    );
  }

  void _openDhikr(BuildContext context, dynamic item, int index) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DhikrSheet(
        title: item.title as String,
        texts: item.texts as List<String>,
        source: item.source as String,
        idPrefix: 'mawaqif_$index',
      ),
    );
  }
}

class _DhikrSheet extends StatefulWidget {
  const _DhikrSheet({
    required this.title,
    required this.texts,
    required this.source,
    required this.idPrefix,
  });

  final String title;
  final List<String> texts;
  final String source;
  final String idPrefix;

  @override
  State<_DhikrSheet> createState() => _DhikrSheetState();
}

class _DhikrSheetState extends State<_DhikrSheet> {
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, controller) => Container(
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: palette.accent.withValues(alpha: 0.25)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).hintColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: palette.accent,
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < widget.texts.length; i++) ...[
              Text(
                widget.texts[i],
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: 20,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  onTap: () => state.adhkarTap('${widget.idPrefix}_$i'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: palette.accent.withValues(alpha: 0.14),
                    ),
                    child: Text(
                      'عدد المرات: ${toArabicDigits(state.adhkarCount('${widget.idPrefix}_$i'))}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (widget.source.isNotEmpty) ...[
              Divider(color: palette.accent.withValues(alpha: 0.2)),
              Text(
                'المصدر: ${widget.source}',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10.5,
                  height: 1.8,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
