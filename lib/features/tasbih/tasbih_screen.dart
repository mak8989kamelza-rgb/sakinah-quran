import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  double _scale = 1;

  static const suggested = <({String text, int target})>[
    (text: 'سبحان الله', target: 33),
    (text: 'الحمد لله', target: 33),
    (text: 'الله أكبر', target: 34),
    (text: 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير', target: 100),
    (text: 'أستغفر الله', target: 100),
    (text: 'سبحان الله وبحمده', target: 100),
    (text: 'لا حول ولا قوة إلا بالله', target: 100),
    (text: 'اللهم صلِّ وسلم على نبينا محمد', target: 100),
  ];

  Future<void> _tap() async {
    final state = AppScope.of(context).state;
    final count = await state.tasbihTap();
    await HapticFeedback.lightImpact();
    if (count == state.tasbihTarget) {
      await HapticFeedback.heavyImpact();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إكمال ${toArabicDigits(state.tasbihTarget)} — تقبّل الله'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    setState(() => _scale = 0.94);
    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (mounted) setState(() => _scale = 1);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final progress = (state.tasbihCount / state.tasbihTarget).clamp(0.0, 1.0);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('السبحة'),
        actions: [
          IconButton(
            tooltip: 'تصفير',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () async {
              await state.tasbihReset();
              await HapticFeedback.mediumImpact();
            },
          ),
        ],
      ),
      body: AppBackground(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                state.tasbihDhikr,
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 22, height: 1.9),
              ),
            ),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: () => _pickDhikr(context),
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: const Text('تغيير الذكر'),
            ),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _tap,
                  child: AnimatedScale(
                    scale: _scale,
                    duration: const Duration(milliseconds: 120),
                    child: SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 10,
                              backgroundColor: dark
                                  ? Colors.white12
                                  : AppColors.darkGreen.withValues(alpha: 0.08),
                              valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                            ),
                          ),
                          Container(
                            width: 206,
                            height: 206,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: dark
                                    ? [const Color(0xFF12513F), AppColors.deepGreen]
                                    : [AppColors.midGreen, AppColors.darkGreen],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.deepGreen.withValues(alpha: 0.3),
                                  blurRadius: 22,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  toArabicDigits(state.tasbihCount),
                                  style: const TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 60,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.1,
                                  ),
                                ),
                                Text(
                                  'من ${toArabicDigits(state.tasbihTarget)}',
                                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 15, color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final target in const [33, 34, 99, 100, 1000])
                    ChoiceChip(
                      label: Text(toArabicDigits(target)),
                      selected: state.tasbihTarget == target,
                      onSelected: (_) => state.tasbihSetTarget(target),
                    ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 20),
              child: Text(
                'اضغط الدائرة للتسبيح — كل لمسة اهتزاز خفيف',
                style: TextStyle(fontSize: 11.5, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDhikr(BuildContext context) async {
    final state = AppScope.of(context).state;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('اختر ذكرًا', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          for (final item in suggested)
            ListTile(
              title: Text(
                item.text,
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 18, height: 1.8),
              ),
              subtitle: Text('${toArabicDigits(item.target)} مرة',
                  style: const TextStyle(fontSize: 11.5)),
              trailing: state.tasbihDhikr == item.text
                  ? const Icon(Icons.check_rounded, color: AppColors.gold)
                  : null,
              onTap: () async {
                await state.tasbihSetDhikr(item.text);
                await state.tasbihSetTarget(item.target);
                await state.tasbihReset();
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }
}
