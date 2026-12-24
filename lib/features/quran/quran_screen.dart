import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import 'surah_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final _controller = TextEditingController();
  String _query = '';
  List<SearchHit> _hits = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    final scope = AppScope.of(context);
    setState(() {
      _query = value.trim();
      _hits = _query.isEmpty ? const [] : scope.quran.search(_query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final surahs = scope.quran.data!.surahs;
    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('المصحف')),
      body: AppBackground(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, widget.embedded ? 60 : 12, 16, 8),
              child: TextField(
                controller: _controller,
                onChanged: _onQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث في القرآن...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _controller.clear();
                            _onQuery('');
                          },
                        ),
                  filled: true,
                  fillColor: Theme.of(context).cardTheme.color,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: _query.isEmpty
                  ? _SurahList(surahs: surahs)
                  : _SearchResults(query: _query, hits: _hits),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({required this.surahs});

  final List<Surah> surahs;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        final s = surahs[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: _NumberBadge(number: s.number),
            title: Text(
              'سورة ${s.name}',
              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${s.revelation} • ${toArabicDigits(s.ayahCount)} آية',
              style: const TextStyle(fontSize: 11.5),
            ),
            trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SurahScreen(surahNumber: s.number)),
            ),
          ),
        );
      },
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.query, required this.hits});

  final String query;
  final List<SearchHit> hits;

  @override
  Widget build(BuildContext context) {
    if (hits.isEmpty) {
      return Center(
        child: Text('لا توجد نتائج لـ «$query»', style: const TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Text(
            '${toArabicDigits(hits.length)} نتيجة',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: hits.length,
            itemBuilder: (context, index) {
              final hit = hits[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SurahScreen(
                        surahNumber: hit.surahNumber,
                        initialAyah: hit.ayahNumber,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سورة ${hit.surahName} • آية ${toArabicDigits(hit.ayahNumber)}',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: AppColors.gold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          hit.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 17, height: 1.9),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.gold.withValues(alpha: 0.18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Text(
        toArabicDigits(number),
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w700,
          color: AppColors.gold,
          fontSize: 13,
        ),
      ),
    );
  }
}
