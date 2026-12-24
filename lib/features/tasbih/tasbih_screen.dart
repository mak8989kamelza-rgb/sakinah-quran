import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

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
          content: Text('تم إكمال ${toArabicDigits(state.tasbihTarget)} · تقبّل الله'),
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
    final palette = context.palette;
    final dark = context.isDark;

    return PremiumPage(
      title: 'السبحة',
      subtitle: 'ذكرك الحالي: ${state.tasbihDhikr}',
      actions: [
        Material(
          color: palette.accent.withValues(alpha: 0.14),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () async {
              await state.tasbihReset();
              await HapticFeedback.mediumImpact();
            },
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Icon(Icons.restart_alt_rounded, size: 20, color: palette.accent),
            ),
          ),
        ),
      ],
      child: Column(
        children: [
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                state.tasbihDhikr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.w700,
                  fontSize: 27,
                  height: 1.6,
                  color: dark ? palette.accentSoft : palette.deep,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => _pickDhikr(context),
            icon: Icon(Icons.swap_horiz_rounded, size: 18, color: palette.accent),
            label: Text('تغيير الذكر', style: TextStyle(color: palette.accent, fontSize: 12.5)),
          ),
          Expanded(
            child: Center(
              child: GestureDetector(
                onTap: _tap,
                child: AnimatedScale(
                  scale: _scale,
                  duration: const Duration(milliseconds: 110),
                  child: SizedBox(
                    width: 268,
                    height: 268,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 268,
                          height: 268,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) => CircularProgressIndicator(
                              value: value,
                              strokeWidth: 12,
                              strokeCap: StrokeCap.round,
                              backgroundColor: palette.accent.withValues(alpha: 0.16),
                              valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                            ),
                          ),
                        ),
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [palette.primary, palette.deep],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: palette.deep.withValues(alpha: 0.35),
                                blurRadius: 26,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${state.tasbihCount}',
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 68,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'من ${toArabicDigits(state.tasbihTarget)}',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  color: palette.accentSoft,
                                  fontWeight: FontWeight.w600,
                                ),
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
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                for (final target in const [33, 34, 99, 100, 1000])
                  ChoiceChip(
                    label: Text(toArabicDigits(target)),
                    selected: state.tasbihTarget == target,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: state.tasbihTarget == target ? palette.deep : null,
                    ),
                    selectedColor: palette.accent,
                    onSelected: (_) => state.tasbihSetTarget(target),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 2, 24, 18),
            child: Text(
              'اضغط الدائرة للتسبيح · كل لمسة اهتزاز خفيف',
              style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor),
            ),
          ),
        ],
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
                  ? Icon(Icons.check_rounded, color: context.accent)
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
