import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'surah_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final favorites = state.favorites.toList()
      ..sort((a, b) {
        final pa = a.split(':').map(int.parse).toList();
        final pb = b.split(':').map(int.parse).toList();
        return pa[0] != pb[0] ? pa[0].compareTo(pb[0]) : pa[1].compareTo(pb[1]);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: AppBackground(
        child: favorites.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'لا توجد آيات محفوظة بعد.\nاضغط أيقونة الحفظ بجانب أي آية في المصحف.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, height: 1.9),
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final parts = favorites[index].split(':').map(int.parse).toList();
                  final surahNumber = parts[0];
                  final ayahNumber = parts[1];
                  final surah = scope.quran.surah(surahNumber);
                  final text = surah.ayahs[ayahNumber - 1];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      title: Text(
                        'سورة ${surah.name} • آية ${toArabicDigits(ayahNumber)}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12.5,
                          color: AppColors.gold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          text,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'AmiriQuran',
                            fontSize: 17,
                            height: 1.9,
                          ),
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.bookmark_remove_rounded, size: 20),
                        onPressed: () => state.toggleFavorite(surahNumber, ayahNumber),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SurahScreen(
                            surahNumber: surahNumber,
                            initialAyah: ayahNumber,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
