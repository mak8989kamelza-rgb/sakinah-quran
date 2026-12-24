import 'package:flutter/material.dart';

import '../core/theme.dart';

/// صفحة داخلية بستايل التطبيق: خلفية متدرّجة + هيدر مخصّص بدل الـAppBar.
class PremiumPage extends StatelessWidget {
  const PremiumPage({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.child,
    this.embedded = false,
    this.showBack = true,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? child;
  final bool embedded;
  final bool showBack;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDark;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: dark ? palette.darkBg : palette.lightBg,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [palette.darkBg, Color.lerp(palette.darkBg, palette.primary, 0.16)!]
                : [palette.lightBg, Color.lerp(palette.lightBg, palette.accent, 0.07)!],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(14, embedded ? 10 : 6, 14, 8),
                child: Row(
                  children: [
                    if (!embedded && showBack && canPop)
                      _RoundIcon(
                        icon: Icons.arrow_forward_rounded,
                        onTap: () => Navigator.of(context).maybePop(),
                      )
                    else
                      const SizedBox(width: 4),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: dark ? palette.accentSoft : palette.deep,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 1),
                            Text(
                              subtitle!,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11.5,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
              Expanded(
                child: Padding(padding: padding, child: child ?? const SizedBox.shrink()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.accent.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(icon, size: 20, color: palette.accent),
        ),
      ),
    );
  }
}

/// كارت ناعم بحدود ذهبية خفيفة وظل بسيط.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
    this.color,
    this.gradient,
    this.border = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? context.cardColor) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border
            ? Border.all(color: palette.accent.withValues(alpha: context.isDark ? 0.2 : 0.14))
            : null,
        boxShadow: [
          BoxShadow(
            color: palette.deep.withValues(alpha: context.isDark ? 0.3 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// شارة رقم دائرية.
class NumberBadge extends StatelessWidget {
  const NumberBadge({super.key, required this.text, this.size = 38});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.accent.withValues(alpha: 0.14),
        border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: size * 0.32,
          fontWeight: FontWeight.w700,
          color: palette.accent,
        ),
      ),
    );
  }
}

/// شريط تقدّم رفيع بلون الثيم.
class ThinProgress extends StatelessWidget {
  const ThinProgress({super.key, required this.value, this.height = 6});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: palette.accent.withValues(alpha: 0.16),
        valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
      ),
    );
  }
}
