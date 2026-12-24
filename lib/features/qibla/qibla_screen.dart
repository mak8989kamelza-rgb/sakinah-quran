import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';

/// اتجاه القبلة: يحسب زاوية الكعبة من إحداثيات المدينة ويستخدم بوصلة الجهاز.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  static const _kaabaLat = 21.4224779;
  static const _kaabaLng = 39.8251832;

  /// زاوية القبلة من الشمال الحقيقي.
  double _bearingFor(City city) {
    final lat1 = city.lat * math.pi / 180;
    final lat2 = _kaabaLat * math.pi / 180;
    final dLng = (_kaabaLng - city.lng) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    final deg = math.atan2(y, x) * 180 / math.pi;
    return (deg + 360) % 360;
  }

  /// آخر قراءات البوصلة · بنوسطها عشان نقلل الاهتزاز.
  final List<double> _recent = [];

  double _smoothed(double heading) {
    _recent.add(heading);
    if (_recent.length > 24) _recent.removeAt(0);
    var sinSum = 0.0;
    var cosSum = 0.0;
    for (final h in _recent) {
      sinSum += math.sin(h * math.pi / 180);
      cosSum += math.cos(h * math.pi / 180);
    }
    final avg = math.atan2(sinSum, cosSum) * 180 / math.pi;
    return (avg + 360) % 360;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final city = state.city;
    final bearing = _bearingFor(city);
    final locked = state.qiblaLocked;

    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('اتجاه القبلة')),
      body: AppBackground(
        child: StreamBuilder<CompassEvent>(
          stream: FlutterCompass.events,
          builder: (context, snapshot) {
            final rawHeading = snapshot.data?.heading;
            final hasCompass = rawHeading != null;
            final heading =
                hasCompass ? _smoothed(rawHeading) : null;
            // لو المستخدم ثبّت الاتجاه، السهم بيتحرك بالنسبة للوضع المثبّت.
            final rotation = locked != null
                ? (bearing - locked)
                : (hasCompass ? (bearing - heading!) : bearing);
            // السهم بيطلع لفوق لما الموبايل يبقى في اتجاه القبلة.
            final aligned = ((rotation % 360) + 360) % 360;
            final onQibla = hasCompass && (aligned < 5 || aligned > 355);

            return Column(
              children: [
                SizedBox(height: widget.embedded ? 60 : 12),
                Text(
                  'من ${city.name} إلى الكعبة',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                Text(
                  '${bearing.toStringAsFixed(1)}° عن الشمال',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w700,
                    color: context.palette.accent,
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: onQibla
                        ? context.palette.accent.withValues(alpha: 0.18)
                        : Colors.transparent,
                  ),
                  child: Text(
                    locked != null
                        ? 'مثبّت على السجادة — السهم دلوقتي بالنسبة للوضع اللي ثبّتّه'
                        : onQibla
                            ? 'أنت في اتجاه القبلة ✓'
                            : 'لفّ الموبايل لحد ما السهم يطلع لفوق ☝️',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: onQibla
                          ? context.palette.accent
                          : Theme.of(context).hintColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // قرص البوصلة
                        Container(
                          width: 290,
                          height: 290,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                context.palette.primary,
                                context.palette.deep,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: context.palette.deep.withValues(alpha: 0.3),
                                blurRadius: 26,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                        ),
                        // اتجاهات أصلية
                        SizedBox(
                          width: 290,
                          height: 290,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              _Cardinal(label: 'ش', angle: 0),
                              _Cardinal(label: 'ج', angle: 90),
                              _Cardinal(label: 'جن', angle: 180),
                              _Cardinal(label: 'غ', angle: 270),
                            ],
                          ),
                        ),
                        // سهم القبلة
                        AnimatedRotation(
                          turns: rotation / 360,
                          duration: const Duration(milliseconds: 220),
                          child: SizedBox(
                            width: 290,
                            height: 290,
                            child: Column(
                              children: [
                                const SizedBox(height: 18),
                                Icon(Icons.navigation_rounded,
                                    size: 42,
                                    color: context.palette.accentSoft),
                                const SizedBox(height: 4),
                                Container(
                                  width: 3,
                                  height: 92,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        context.palette.accentSoft,
                                        Colors.transparent,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.palette.accent,
                          ),
                          child: Icon(Icons.mosque_rounded,
                              color: context.palette.deep, size: 30),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: hasCompass
                                ? () => state.setQiblaLocked(
                                    locked == null ? heading : null)
                                : null,
                            icon: Icon(
                              locked == null
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              size: 16,
                            ),
                            label: Text(
                              locked == null
                                  ? (hasCompass
                                      ? 'ثبّت الاتجاه على السجادة'
                                      : 'التثبيت محتاج بوصلة الموبايل')
                                  : 'إلغاء التثبيت',
                              style: const TextStyle(
                                  fontFamily: 'Cairo', fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (locked != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'الاتجاه متثبّت · حُطّ الموبايل على السجادة والسهم ثابت',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        color: context.palette.accent,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 26),
                  child: Text(
                    hasCompass
                        ? 'حرّك الموبايل بشكل رقم ٨ لو السهم مش ثابت، والسهم الذهبي هو اتجاه القبلة.'
                        : 'جهازك مش بيرسل بيانات البوصلة. السهم بيشاور على الزاوية الحقيقية للقبلة من الشمال.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11.5, color: Colors.grey, height: 1.8),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Cardinal extends StatelessWidget {
  const _Cardinal({required this.label, required this.angle});

  final String label;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Transform.rotate(
            angle: -angle * math.pi / 180,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
