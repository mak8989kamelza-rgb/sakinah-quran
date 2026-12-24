import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// الورد اليومي وتقدّم الختمة.
class WirdScreen extends StatelessWidget {
  const WirdScreen({super.key});

  /// يفتح مؤقّت ورد بالدقايق، ولما يخلص بيسجّل الورد كامل.
  void _startMinutesWird(BuildContext context, AppState state, int minutes) {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _MinutesWirdDialog(minutes: minutes),
    ).then((finished) async {
      if (finished == true) {
        await state.addWirdAyahs(state.wirdTarget);
      }
    });
  }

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
            const SectionHeader('ورد بالدقايق'),
            SoftCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'مش لازم عدد · اقرا بالوقت اللي عندك',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final minutes in const [2, 5, 10])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: OutlinedButton(
                              onPressed: () => _startMinutesWird(
                                  context, state, minutes),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                              child: Text(
                                '${toArabicDigits(minutes)} دقايق',
                                style: const TextStyle(
                                    fontFamily: 'Cairo', fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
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


/// مؤقّت ورد بالدقايق: عدّاد تنازلي بسيط، ولما يخلص بيرجّع true.
class _MinutesWirdDialog extends StatefulWidget {
  const _MinutesWirdDialog({required this.minutes});

  final int minutes;

  @override
  State<_MinutesWirdDialog> createState() => _MinutesWirdDialogState();
}

class _MinutesWirdDialogState extends State<_MinutesWirdDialog> {
  late int _remaining = widget.minutes * 60;
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          _timer?.cancel();
          _done = true;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final minutes = _remaining ~/ 60;
    final seconds = _remaining % 60;
    return AlertDialog(
      title: Text(
        _done ? 'خلص وردك ✓' : 'اقرا لحد ما الوقت يخلص',
        textAlign: TextAlign.center,
        style: const TextStyle(
            fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${toArabicDigits(minutes)}:${toArabicDigits(seconds.toString().padLeft(2, '0'))}',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: palette.accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _done
                ? 'اتسجّل ورد النهاردة كامل'
                : 'افتح المصحف واقرا من آخر موضع وقفت فيه',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              height: 1.7,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(_done),
          child: Text(
            _done ? 'تم' : 'خلصت بدري',
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
        ),
      ],
    );
  }
}
