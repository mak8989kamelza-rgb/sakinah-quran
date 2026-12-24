import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/wordmark.dart';

/// سبلاش: الاسم المزخرف على أخضر غامق، ثم يفتح التطبيق.
class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1600),
  });

  final Widget child;
  final Duration duration;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _done = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    return const SplashScreen();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF072A20),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.4, -0.7),
            radius: 1.3,
            colors: [Color(0xFF17614A), Color(0xFF0B3B2E), Color(0xFF06211A)],
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Crescent(size: 58),
                SizedBox(height: 16),
                _GoldWord(),
                SizedBox(height: 12),
                SakinahRule(width: 110),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoldWord extends StatelessWidget {
  const _GoldWord();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF6E7B8), Color(0xFFC9A44C), Color(0xFFA9862F)],
        stops: [0, 0.62, 1],
      ).createShader(rect),
      child: const Text(
        'سكينة',
        style: TextStyle(
          fontFamily: 'Amiri',
          fontWeight: FontWeight.w700,
          fontSize: 66,
          height: 1.05,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// هلال ذهبي على خلفية غامقة.
class Crescent extends StatelessWidget {
  const Crescent({super.key, this.size = 58, this.background = const Color(0xFF0B3B2E)});

  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF3DFA6), Color(0xFFC9A44C)],
              ),
            ),
          ),
          Positioned(
            left: size * 0.31,
            top: -size * 0.09,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(shape: BoxShape.circle, color: background),
            ),
          ),
        ],
      ),
    );
  }
}
