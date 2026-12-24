import 'package:flutter/material.dart';

import '../../core/theme.dart';

import '../../widgets/common.dart';

/// الورد اليومي وتقدّم الختمة.
class WirdScreen extends StatelessWidget {
  const WirdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final state = scope.state;
    final totalAyahs = scope.quran.data!.surahs.fold<int>(0, (sum, s) => sum + s.ayahCount);
    final readAyahs = scope.quran.cumulativeIndex(
      state.lastRead?.surah ?? 1,
      state.lastRead?.ayah ?? 1,
    );
    final percent = totalAyahs == 0 ? 0.0 : (readAyahs / totalAyahs).clamp(0.0, 1.0);
    final today = state.todayWirdAyahs;
    final target = state.wirdTarget;
    final progress = target == 0 ? 0.0 : (today / target).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('الورد اليومي')),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Text('ورد اليوم',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 15)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 150,
                            height: 150,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 10,
                              backgroundColor:
                                  AppColors.gold.withValues(alpha: 0.15),
                              valueColor:
                                  const AlwaysStoppedAnimation(AppColors.gold),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                toArabicDigits(today),
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text('من ${toArabicDigits(target)} آية',
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      today >= target
                          ? 'ما شاء الله · خلّصت ورد النهاردة 🌿'
                          : 'باقي ${toArabicDigits(target - today)} آية تكمل وردك',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded,
                            color: AppColors.gold, size: 20),
                        const SizedBox(width: 6),
                        Text('${toArabicDigits(state.wirdStreak)} يوم متتابع',
                            style: const TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('هدفك اليومي'),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final option in const [10, 20, 50, 100, 208])
                          ChoiceChip(
                            label: Text('${toArabicDigits(option)} آية'),
                            selected: target == option,
                            onSelected: (_) => state.setWirdTarget(option),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '٢٠٨ آية يوميًا ≈ ختمة كاملة في شهر.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('تقدّم الختمة'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 12,
                        backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                        valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${(percent * 100).toStringAsFixed(1)}٪ من المصحف '
                      '(${toArabicDigits(readAyahs)} من ${toArabicDigits(totalAyahs)} آية)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    if (state.lastRead != null)
                      Text(
                        'آخر موضع: سورة ${scope.quran.surah(state.lastRead!.surah).name} · آية ${toArabicDigits(state.lastRead!.ayah)}',
                        style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 18, 10, 0),
              child: Text(
                'تقدّم الورد بيتحسب من موضع القراءة: كل ما تقرا آيات جديدة في المصحف وتوقف، بتتضاف لوردك.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
