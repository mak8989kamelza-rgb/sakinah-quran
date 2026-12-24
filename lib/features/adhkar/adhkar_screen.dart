import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

IconData adhkarIcon(String key) => switch (key) {
      'sun' => Icons.wb_sunny_rounded,
      'moon' => Icons.nightlight_round,
      'sunrise' => Icons.wb_twilight_rounded,
      'mosque' => Icons.mosque_rounded,
      'heart' => Icons.favorite_rounded,
      'home' => Icons.home_rounded,
      'travel' => Icons.flight_takeoff_rounded,
      'food' => Icons.restaurant_rounded,
      'beads' => Icons.radio_button_checked_rounded,
      _ => Icons.auto_awesome_rounded,
    };

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final categories = scope.adhkar.categories;
    return Scaffold(
      appBar: embedded ? null : AppBar(title: const Text('الأذكار')),
      body: AppBackground(
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(12, embedded ? 60 : 12, 12, 24),
          itemCount: categories.length + 1,
          itemBuilder: (context, index) {
            if (index == categories.length) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Text(
                  scope.adhkar.source,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10.5, color: Colors.grey, height: 1.7),
                ),
              );
            }
            final category = categories[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withValues(alpha: 0.16),
                  ),
                  child: Icon(adhkarIcon(category.icon), color: AppColors.gold, size: 22),
                ),
                title: Text(
                  category.title,
                  style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${toArabicDigits(category.items.length)} ذكر',
                  style: const TextStyle(fontSize: 11.5),
                ),
                trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AdhkarCategoryScreen(category: category)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdhkarCategoryScreen extends StatelessWidget {
  const AdhkarCategoryScreen({super.key, required this.category});

  final DhikrCategory category;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    return Scaffold(
      appBar: AppBar(
        title: Text(category.title),
        actions: [
          IconButton(
            tooltip: 'تصفير القسم',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () async {
              await state.adhkarResetCategory(category.items.map((e) => e.id).toList());
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تصفير عدّادات القسم')),
              );
            },
          ),
        ],
      ),
      body: AppBackground(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
          itemCount: category.items.length,
          itemBuilder: (context, index) {
            final dhikr = category.items[index];
            return _DhikrCard(dhikr: dhikr, index: index + 1);
          },
        ),
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({required this.dhikr, required this.index});

  final Dhikr dhikr;
  final int index;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final done = state.adhkarCount(dhikr.id);
    final completed = done >= dhikr.count;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              dhikr.text,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontFamily: 'Amiri', fontSize: 19, height: 2.1),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: completed
                        ? AppColors.gold.withValues(alpha: 0.22)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    '${toArabicDigits(done)} / ${toArabicDigits(dhikr.count)}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                if (completed)
                  const Icon(Icons.check_circle_rounded, color: AppColors.gold, size: 20),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: () async {
                    final next = await state.adhkarTap(dhikr.id);
                    await HapticFeedback.lightImpact();
                    if (next == dhikr.count) {
                      await HapticFeedback.mediumImpact();
                    }
                  },
                  child: const Text('سبّح'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
