import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

class AsmaScreen extends StatelessWidget {
  const AsmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final names = scope.asma.names;
    final palette = context.palette;

    return PremiumPage(
      title: 'أسماء الله الحسنى',
      subtitle: '${toArabicDigits(names.length)} اسمًا · اضغط على أي اسم لعرضه',
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 26),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.28,
        ),
        itemCount: names.length,
        itemBuilder: (context, index) {
          final item = names[index];
          return SoftCard(
            padding: const EdgeInsets.all(12),
            onTap: () => _showName(context, item.number, item.name),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NumberBadge(text: toArabicDigits(item.number), size: 30),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontWeight: FontWeight.w700,
                      fontSize: 26,
                      height: 1.2,
                      color: context.isDark ? palette.accentSoft : palette.deep,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showName(BuildContext context, int number, String name) {
    final palette = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [palette.primary, palette.deep],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'الاسم ${toArabicDigits(number)}',
              style: TextStyle(fontSize: 12, color: palette.accent.withValues(alpha: 0.9)),
            ),
            const SizedBox(height: 14),
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontWeight: FontWeight.w700,
                fontSize: 54,
                height: 1.3,
                color: palette.accentSoft,
              ),
            ),
            const SizedBox(height: 16),
            Container(width: 120, height: 1, color: palette.accent.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              '﴿وَلِلَّهِ الْأَسْمَاءُ الْحُسْنَى فَادْعُوهُ بِهَا﴾',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
