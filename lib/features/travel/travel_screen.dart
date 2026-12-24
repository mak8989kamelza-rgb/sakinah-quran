import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// مواقيت الطريق: مواقيت مكانك جنب مواقيت المكان اللي مسافر له.
class TravelScreen extends StatefulWidget {
  const TravelScreen({super.key});

  @override
  State<TravelScreen> createState() => _TravelScreenState();
}

class _TravelScreenState extends State<TravelScreen> {
  String? _destinationId;

  @override
  void initState() {
    super.initState();
    // اقتراح أول: مكة (لو مش هي مدينتك).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _destinationId != null) return;
      final current = AppScope.of(context).state.city.id;
      if (current != 'makkah') setState(() => _destinationId = 'makkah');
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;
    final from = state.city;
    final to = _destinationId == null
        ? null
        : Cities.byId(_destinationId!);
    final now = DateTime.now();

    PrayerTimes timesFor(City city) => PrayerTimes.compute(
          date: now,
          city: city,
          method: state.method,
          offsets: state.prayerOffsets,
        );

    const order = [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];

    return PremiumPage(
      title: 'مواقيت الطريق',
      subtitle: 'قارن مواقيت مكانك بالمكان اللي مسافر له',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 26),
        children: [
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.flight_takeoff_rounded,
                        size: 16, color: palette.accent),
                    const SizedBox(width: 6),
                    Text(
                      'مسافر إلى',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _destinationId,
                    isExpanded: true,
                    hint: const Text('اختار المدينة',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    items: [
                      for (final c in Cities.all)
                        if (c.id != from.id)
                          DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name,
                                style:
                                    const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                          ),
                    ],
                    onChanged: (v) => setState(() => _destinationId = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (to == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Text(
                'اختار مدينة السفر وهتشوف مواقيت الصلاة هناك جنب مواقيتك، والفرق بالساعات لو التوقيت مختلف.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  height: 1.9,
                  color: Theme.of(context).hintColor,
                ),
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _CityHeader(name: from.name, label: 'انت'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CityHeader(name: to.name, label: 'هناك'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final prayer in order)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SoftCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 54,
                        child: Text(
                          prayer.label,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          PrayerTimes.formatTime(timesFor(from).local(prayer, from)),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          PrayerTimes.formatTime(timesFor(to).local(prayer, to)),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: palette.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (from.timeZone != to.timeZone)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${to.name} بتوقيت ${to.timeZone} — المواقيت معروضة بتوقيت المكان نفسه.',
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
        ],
      ),
    );
  }
}

class _CityHeader extends StatelessWidget {
  const _CityHeader({required this.name, required this.label});

  final String name;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            color: Theme.of(context).hintColor,
          ),
        ),
        Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: palette.accent,
          ),
        ),
      ],
    );
  }
}
