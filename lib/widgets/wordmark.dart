import 'package:flutter/material.dart';

import '../core/theme.dart';

/// اسم التطبيق «سكينة» بخط أميري مزخرف وتدرّج ذهبي.
class SakinahWordmark extends StatelessWidget {
  const SakinahWordmark({
    super.key,
    this.size = 30,
    this.gold = false,
    this.color,
  });

  final double size;

  /// تدرّج ذهبي (يُستخدم على الخلفيات الغامقة).
  final bool gold;

  /// لون ثابت بدل التدرّج.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Text(
      'سكينة',
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: 'Amiri',
        fontWeight: FontWeight.w700,
        fontSize: size,
        height: 1.32,
        letterSpacing: 0.5,
        color: gold ? Colors.white : (color ?? Theme.of(context).colorScheme.onSurface),
      ),
    );

    if (!gold && color != null) return text;

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.accentSoft, palette.accent, Color.lerp(palette.accent, Colors.black, 0.28)!],
        stops: const [0, 0.6, 1],
      ).createShader(rect),
      child: text,
    );
  }
}

/// زخرفة رفيعة تحت الاسم.
class SakinahRule extends StatelessWidget {
  const SakinahRule({super.key, this.width = 90});

  final double width;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: width,
      height: 10,
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: palette.accent.withValues(alpha: 0.55))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
          Expanded(child: Container(height: 1, color: palette.accent.withValues(alpha: 0.55))),
        ],
      ),
    );
  }
}
