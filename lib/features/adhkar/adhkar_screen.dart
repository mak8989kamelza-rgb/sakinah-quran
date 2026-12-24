import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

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
    final state = scope.state;
    final categories = scope.adhkar.categories;
    final palette = context.palette;

    var totalItems = 0;
    var totalDone = 0;
    for (final c in categories) {
      totalItems += c.items.length;
      for (final d in c.items) {
        if (state.adhkarCount(d.id) >= d.count) totalDone += 1;
      }
    }

    return PremiumPage(
      embedded: embedded,
      title: 'الأذكار',
      subtitle: '${toArabicDigits(categories.length)} قسمًا',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: palette.accentSoft, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'تقدّمك في أذكار اليوم',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${toArabicDigits(totalDone)} من ${toArabicDigits(totalItems)}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.accentSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: totalItems == 0 ? 0 : totalDone / totalItems,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final category in categories) ...[
            _CategoryCard(category: category),
            const SizedBox(height: 10),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
            child: Text(
              scope.adhkar.source,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: Theme.of(context).hintColor,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final DhikrCategory category;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final done = category.items.where((d) => state.adhkarCount(d.id) >= d.count).length;
    final progress = category.items.isEmpty ? 0.0 : done / category.items.length;

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AdhkarCategoryScreen(category: category)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.accent.withValues(alpha: 0.14),
              border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
            ),
            child: Icon(adhkarIcon(category.icon), color: palette.accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: ThinProgress(value: progress)),
                    const SizedBox(width: 10),
                    Text(
                      '${toArabicDigits(done)} من ${toArabicDigits(category.items.length)}',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: Theme.of(context).hintColor),
        ],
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
    final palette = context.palette;
    final done = category.items.where((d) => state.adhkarCount(d.id) >= d.count).length;

    return PremiumPage(
      title: category.title,
      subtitle: '${toArabicDigits(done)} من ${toArabicDigits(category.items.length)} مكتمل',
      actions: [
        Material(
          color: palette.accent.withValues(alpha: 0.14),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () async {
              await state.adhkarResetCategory(category.items.map((e) => e.id).toList());
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تصفير عدّادات القسم')),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Icon(Icons.restart_alt_rounded, size: 20, color: palette.accent),
            ),
          ),
        ),
      ],
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
        itemCount: category.items.length,
        itemBuilder: (context, index) {
          final dhikr = category.items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DhikrCard(dhikr: dhikr, index: index + 1),
          );
        },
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
    final palette = context.palette;
    final done = state.adhkarCount(dhikr.id);
    final completed = done >= dhikr.count;

    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NumberBadge(text: toArabicDigits(index), size: 26),
              const Spacer(),
              if (completed)
                Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: palette.accent, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      'تم',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dhikr.text,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: 'Amiri', fontSize: 19, height: 2.05),
          ),
          const SizedBox(height: 12),
          ThinProgress(value: dhikr.count == 0 ? 0 : done / dhikr.count),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: completed ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
                ),
                child: Text(
                  '${toArabicDigits(done)} / ${toArabicDigits(dhikr.count)}',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () async {
                  await state.adhkarTap(dhikr.id);
                  await HapticFeedback.lightImpact();
                  if (done + 1 == dhikr.count) {
                    await HapticFeedback.mediumImpact();
                  }
                },
                child: const Text('سبّح'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
