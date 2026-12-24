import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';
import '../quran/surah_screen.dart';

/// ختمة القرآن: تتابع خلّصت كام صفحة من ٦٠٤، ومعدل يومي، ومتى تخلص.
class KhatmaScreen extends StatelessWidget {
  const KhatmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final palette = context.palette;
    final read = state.khatmaPagesRead;
    final total = AppState.khatmaTotalPages;
    final progress = read / total;
    final left = total - read;
    final daysLeft = state.khatmaDaysLeft;
    final finish = DateTime.now().add(Duration(days: daysLeft));

    return PremiumPage(
      title: 'ختمة القرآن',
      subtitle: '${toArabicDigits(read)} من ${toArabicDigits(total)} صفحة',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            child: Column(
              children: [
                SizedBox(
                  width: 170,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => CircularProgressIndicator(
                            value: value,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            backgroundColor: Colors.white.withValues(alpha: 0.14),
                            valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'خلصت ${toArabicDigits(read)} صفحة',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  left == 0
                      ? 'ربنا يتقبل منك · الختمة كاملة'
                      : 'باقي ${toArabicDigits(left)} صفحة • بمعدل ${toArabicDigits(state.khatmaPagesPerDay)} صفحة في اليوم تخلص في ${toArabicDigits(daysLeft)} يوم',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    height: 1.8,
                    color: palette.accentSoft,
                  ),
                ),
                if (left > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'يعني حوالي ${_dateLabel(finish)}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.speed_rounded, size: 18, color: palette.accent),
                    const SizedBox(width: 8),
                    const Text(
                      'وردك اليومي',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '${toArabicDigits(state.khatmaPagesPerDay)} صفحة',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: state.khatmaPagesPerDay.toDouble().clamp(1, 60),
                  min: 1,
                  max: 60,
                  divisions: 59,
                  activeColor: palette.accent,
                  onChanged: (v) => state.setKhatmaPagesPerDay(v.round()),
                ),
                Text(
                  '٦٠ صفحة في اليوم = ختمة كل ١٠ أيام، ٢٠ صفحة = شهر.',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10.5,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'سجّل اللي قرأته',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final step in const [1, 5, 10, 20])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: OutlinedButton(
                            onPressed: () => state.addKhatmaPages(step),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              side: BorderSide(color: palette.accent.withValues(alpha: 0.45)),
                            ),
                            child: Text(
                              '+${toArabicDigits(step)}',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: palette.accent),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => state.addKhatmaPages(-1),
                      icon: const Icon(Icons.remove_circle_outline_rounded, size: 16),
                      label: const Text('صفحة', style: TextStyle(fontSize: 11.5)),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => state.resetKhatma(),
                      icon: const Icon(Icons.restart_alt_rounded, size: 16),
                      label: const Text('ختمة جديدة', style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () {
              final lastRead = state.lastRead;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SurahScreen(
                    surahNumber: lastRead?.surah ?? 1,
                    initialAyah: lastRead?.ayah ?? 1,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.menu_book_rounded, size: 18),
            label: const Text('كمّل قراءتك'),
          ),
        ],
      ),
    );
  }

  String _dateLabel(DateTime date) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return '${toArabicDigits(date.day)} ${months[date.month - 1]}';
  }
}
