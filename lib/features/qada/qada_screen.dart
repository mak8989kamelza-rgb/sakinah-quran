import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// سجل الفوائت: كل صلاة فاتت وعايز تقضيها، وعدّاد القضاء التدريجي.
class QadaScreen extends StatelessWidget {
  const QadaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final total = state.qadaTotal;
    final done = state.qadaDone;
    final perDay = 5;

    return PremiumPage(
      title: 'الفوائت والقضاء',
      subtitle: 'سجّل اللي فاتك واقضيه بالتدريج',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [palette.primary, palette.deep],
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              children: [
                Text(
                  'فاضل عليك',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${toArabicDigits(total)} صلاة',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  total == 0
                      ? 'مفيش فوائت مسجّلة · الحمد لله'
                      : 'قضيت ${toArabicDigits(done)} صلاة لحد دلوقتي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                if (total > 0) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (done / (done + total)).clamp(0.0, 1.0),
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation(palette.accentSoft),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'خطة بسيطة: مع كل فرض بتصلّيه، صلّي واحدة قضاء — يعني ${toArabicDigits(perDay)} في اليوم.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      height: 1.7,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionHeader('كل صلاة على حدة'),
          Card(
            child: Column(
              children: [
                for (final prayer in const [
                  Prayer.fajr,
                  Prayer.dhuhr,
                  Prayer.asr,
                  Prayer.maghrib,
                  Prayer.isha,
                ])
                  _QadaRow(
                    prayer: prayer,
                    count: state.qadaFor(prayer),
                    onAdd: () => state.addQada(prayer, 1),
                    onRemove: () => state.addQada(prayer, -1),
                    onDone: () => state.markQadaDone(prayer),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'اضغط «قضيت» كل مرة بتقضي صلاة، والعدد بينقص لوحده. الأعداد محفوظة على جهازك بس.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                height: 1.7,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QadaRow extends StatelessWidget {
  const _QadaRow({
    required this.prayer,
    required this.count,
    required this.onAdd,
    required this.onRemove,
    required this.onDone,
  });

  final Prayer prayer;
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.label,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  count == 0 ? 'مفيش فائت' : '${toArabicDigits(count)} صلاة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    color: count == 0
                        ? Theme.of(context).hintColor
                        : palette.accent,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: count == 0 ? null : onRemove,
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
          ),
          IconButton(
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
          ),
          FilledButton.tonal(
            onPressed: count == 0 ? null : onDone,
            child: const Text('قضيت',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5)),
          ),
        ],
      ),
    );
  }
}
