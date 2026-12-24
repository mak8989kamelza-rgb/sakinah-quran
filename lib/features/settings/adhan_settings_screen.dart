import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import 'muezzin_picker_screen.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// إعدادات الأذان: تفعيل الإشعارات، اختيار المؤذن، وكل صلاة على حدة.
class AdhanSettingsScreen extends StatefulWidget {
  const AdhanSettingsScreen({super.key});

  @override
  State<AdhanSettingsScreen> createState() => _AdhanSettingsScreenState();
}

class _AdhanSettingsScreenState extends State<AdhanSettingsScreen> {
  int _pending = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final count = await PrayerNotifications.pendingCount();
    if (!mounted) return;
    setState(() {
      _pending = count;
      _loading = false;
    });
  }

  Future<void> _reschedule(AppState state) async {
    final ok = await PrayerNotifications.requestPermissions();
    final count = await PrayerNotifications.scheduleAhead(
      city: state.city,
      method: state.method,
      prayers: state.adhanPrayers,
      muezzinId: state.muezzinId,
      prayerMuezzins: state.prayerMuezzins,
      offsets: state.prayerOffsets,
    );
    await state.setAdhanScheduledCount(count);
    if (!mounted) return;
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'تم جدولة $count أذان للـ ١٠ أيام القادمة'
              : 'الإشعارات مش مفعّلة — فعّل إذن الإشعارات من إعدادات الموبايل',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;

    return PremiumPage(
      title: 'الأذان والتنبيهات',
      subtitle: 'أذان تلقائي في وقت كل صلاة',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
        children: [
          Card(
            child: SwitchListTile(
              value: state.adhanEnabled,
              activeThumbColor: context.accent,
              title: const Text(
                'أذان تلقائي في وقت كل صلاة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                _loading
                    ? 'جاري الحساب...'
                    : _pending > 0
                    ? 'مجدول $_pending أذان — يشتغل والتطبيق مقفول'
                    : 'مش مجدول أي أذان دلوقتي',
                style: const TextStyle(fontSize: 11.5),
              ),
              onChanged: (value) async {
                await state.setAdhanEnabled(value);
                if (!context.mounted) return;
                await _reschedule(state);
              },
            ),
          ),
          const SectionHeader('الصلوات المفعّلة'),
          Card(
            child: Column(
              children: [
                for (final prayer in const [
                  Prayer.fajr,
                  Prayer.dhuhr,
                  Prayer.asr,
                  Prayer.maghrib,
                  Prayer.isha,
                ])
                  SwitchListTile(
                    value: state.adhanPrayers.contains(prayer),
                    activeThumbColor: context.accent,
                    dense: true,
                    title: Text(prayer.label),
                    onChanged: state.adhanEnabled
                        ? (value) async {
                            await state.setAdhanPrayer(prayer, value);
                            if (!context.mounted) return;
                            await _reschedule(state);
                          }
                        : null,
                  ),
              ],
            ),
          ),
          const SectionHeader('صوت الأذان'),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.record_voice_over_rounded,
                color: context.accent,
              ),
              title: Text(
                Muezzin.byId(state.muezzinId).name,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                state.prayerMuezzins.isEmpty
                    ? 'نفس الصوت لكل الصلوات — اضغط للاختيار والاستماع'
                    : 'كل صلاة بصوت مختلف — اضغط للتعديل',
                style: const TextStyle(fontSize: 11.5),
              ),
              trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MuezzinPickerScreen()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => PrayerNotifications.showNow(
              muezzinId: state.muezzinId,
              prayerLabel: state.city.name,
            ),
            icon: const Icon(Icons.volume_up_rounded, size: 18),
            label: const Text('جرّب صوت الأذان دلوقتي'),
          ),
          const SectionHeader('مهم'),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '١. لازم تسمح للإشعارات (أندرويد ١٣+).\n'
                    '٢. لازم تسمح بـ «المنبهات والتذكيرات» عشان الأذان ييجي في نفس الثانية.\n'
                    '٣. شيل التطبيق من «توفير البطارية» في إعدادات الموبايل، وإلا الأندرويد ممكن يأخر التنبيه.\n'
                    '٤. المواقيت محسوبة على المدينة المختارة — غيّرها من شاشة المواقيت.',
                    style: TextStyle(fontSize: 12, height: 2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _reschedule(state),
            icon: const Icon(Icons.notifications_active_rounded),
            label: const Text('إعادة جدولة الأذان'),
          ),
        ],
      ),
    );
  }
}
