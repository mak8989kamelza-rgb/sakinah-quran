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

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final city = state.city;
    final bearing = _bearingFor(city);

    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('اتجاه القبلة')),
      body: AppBackground(
        child: StreamBuilder<CompassEvent>(
          stream: FlutterCompass.events,
          builder: (context, snapshot) {
            final heading = snapshot.data?.heading;
            final hasCompass = heading != null;
            final rotation = hasCompass ? (bearing - heading) : bearing;

            return Column(
              children: [
                SizedBox(height: widget.embedded ? 60 : 12),
                Text(
                  'من ${city.name} إلى الكعبة',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                Text(
                  '${bearing.toStringAsFixed(1)}° عن الشمال',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 18),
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
                            gradient: const LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [AppColors.midGreen, AppColors.deepGreen],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.deepGreen.withValues(alpha: 0.3),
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
                                const Icon(Icons.navigation_rounded,
                                    size: 42, color: AppColors.softGold),
                                const SizedBox(height: 4),
                                Container(
                                  width: 3,
                                  height: 92,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [AppColors.softGold, Colors.transparent],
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
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.gold,
                          ),
                          child: const Icon(Icons.mosque_rounded,
                              color: AppColors.deepGreen, size: 30),
                        ),
                      ],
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
