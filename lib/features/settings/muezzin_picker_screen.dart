import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// اختيار صوت الأذان: تسمع قبل ما تختار، ومؤذن لكل صلاة لو حبيت.
class MuezzinPickerScreen extends StatefulWidget {
  const MuezzinPickerScreen({super.key});

  @override
  State<MuezzinPickerScreen> createState() => _MuezzinPickerScreenState();
}

class _MuezzinPickerScreenState extends State<MuezzinPickerScreen> {
  final _player = AudioPlayer();
  String? _playing;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = null);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(Muezzin muezzin) async {
    if (_playing == muezzin.id) {
      await _player.stop();
      if (mounted) setState(() => _playing = null);
      return;
    }
    setState(() => _playing = muezzin.id);
    try {
      await _player.stop();
      await _player.play(AssetSource('audio/${muezzin.asset}.ogg'));
    } catch (_) {
      if (mounted) setState(() => _playing = null);
    }
  }

  Future<void> _reschedule(AppState state) async {
    final count = await PrayerNotifications.scheduleAhead(
      city: state.city,
      method: state.method,
      prayers: state.adhanPrayers,
      muezzinId: state.muezzinId,
      prayerMuezzins: state.prayerMuezzins,
      preAdhanMinutes: state.preAdhanMinutes,
      fajrAlarm: state.fajrAlarm,
      offsets: state.prayerOffsets,
    );
    await state.setAdhanScheduledCount(count);
  }

  Future<void> _choose(AppState state, Muezzin muezzin) async {
    await state.setMuezzin(muezzin.id);
    await state.clearPrayerMuezzins();
    await _reschedule(state);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم اختيار «${muezzin.name}» لكل الصلوات')),
    );
  }

  Future<void> _chooseForPrayer(AppState state, Prayer prayer) async {
    final palette = context.palette;
    final picked = await showModalBottomSheet<Muezzin>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.accent.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
              child: Text(
                'مؤذن صلاة ${prayer.label}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            for (final m in Muezzin.all)
              ListTile(
                dense: true,
                title: Text(
                  m.name,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 13.5),
                ),
                subtitle: Text(
                  m.durationLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                trailing: state.muezzinFor(prayer) == m.id
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: palette.accent,
                        size: 18,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(m),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    await state.setPrayerMuezzin(prayer, picked.id);
    await _reschedule(state);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('صلاة ${prayer.label}: ${picked.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    final palette = context.palette;

    return PremiumPage(
      title: 'صوت الأذان',
      subtitle: 'اسمع قبل ما تختار · كل الأصوات جوه التطبيق وبدون نت',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
        children: [
          for (final muezzin in Muezzin.all) ...[
            SoftCard(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              onTap: () => _choose(state, muezzin),
              color:
                  state.muezzinId == muezzin.id && state.prayerMuezzins.isEmpty
                  ? palette.accent.withValues(alpha: 0.12)
                  : null,
              child: Row(
                children: [
                  Material(
                    color: palette.accent.withValues(alpha: 0.16),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _toggle(muezzin),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Icon(
                          _playing == muezzin.id
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                          size: 22,
                          color: palette.accent,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              muezzin.name,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              muezzin.durationLabel,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 10.5,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          muezzin.credit,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 9.5,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (state.muezzinId == muezzin.id &&
                      state.prayerMuezzins.isEmpty)
                    Icon(
                      Icons.check_circle_rounded,
                      color: palette.accent,
                      size: 20,
                    )
                  else
                    Icon(
                      Icons.radio_button_unchecked,
                      color: Theme.of(context).hintColor.withValues(alpha: 0.5),
                      size: 20,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 6, bottom: 8),
            child: Text(
              'مؤذن لكل صلاة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ),
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final prayer in const [
                  Prayer.fajr,
                  Prayer.dhuhr,
                  Prayer.asr,
                  Prayer.maghrib,
                  Prayer.isha,
                ])
                  ListTile(
                    dense: true,
                    title: Text(
                      prayer.label,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.5,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          Muezzin.byId(state.muezzinFor(prayer)).name,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 11.5,
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 18,
                          color: Theme.of(context).hintColor,
                        ),
                      ],
                    ),
                    onTap: () => _chooseForPrayer(state, prayer),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'الأصوات من موقع ويكيميديا كومنز برخص مفتوحة، '
              'واسم صاحب كل صوت ورخصته مكتوب تحته.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10,
                height: 1.7,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
