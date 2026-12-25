import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../widgets/common.dart';

/// أول تشغيل: اختيار المدينة ثم تفعيل الأذان بالأذونات في نفس الشاشة.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  String _query = '';

  bool _notifications = false;
  bool _exact = false;
  bool _battery = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refreshPermissions();
  }

  Future<void> _refreshPermissions() async {
    if (kIsWeb) return;
    var notif = false, battery = false, exact = false;
    try {
      notif = await Permission.notification.status.isGranted;
      battery = await Permission.ignoreBatteryOptimizations.status.isGranted;
      exact = await PrayerNotifications.canScheduleExact();
    } catch (e) {
      debugPrint('permission status failed: $e');
    }
    if (!mounted) return;
    setState(() {
      _notifications = notif;
      _battery = battery;
      _exact = exact;
    });
  }

  Future<void> _requestAll() async {
    setState(() => _busy = true);
    try {
      await Permission.notification.request();
      await PrayerNotifications.requestExactPermission();
      await Permission.ignoreBatteryOptimizations.request();
    } catch (e) {
      debugPrint('permission request failed: $e');
    }
    await _refreshPermissions();
    if (!mounted) return;
    setState(() => _busy = false);
  }

  Future<void> _finish(AppState state) async {
    setState(() => _busy = true);
    await state.setAdhanEnabled(true);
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
    await state.setOnboarded(true);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context).state;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: _step == 0 ? _buildCityStep(state) : _buildAdhanStep(state),
        ),
      ),
    );
  }

  Widget _buildCityStep(AppState state) {
    final cities = Cities.search(_query);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 34),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 22),
          child: Text(
            'أهلاً بك في سكينة 🌙',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 6, 22, 14),
          child: Text(
            'خطوة ١ من ٢ · اختَر مدينتك عشان مواقيت الصلاة والأذان تبقى مضبوطة على مكانك.',
            style: TextStyle(fontSize: 12.5, color: Colors.grey, height: 1.8),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث عن مدينة...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Theme.of(context).cardTheme.color,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: cities.length,
            itemBuilder: (context, index) {
              final city = cities[index];
              final selected = city.id == state.cityId;
              return ListTile(
                leading: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.place_outlined,
                  color: selected ? AppColors.gold : Colors.grey,
                  size: 20,
                ),
                title: Text(city.name),
                subtitle: (city.id == Cities.defaultCityId)
                    ? const Text(
                        'الافتراضي',
                        style: TextStyle(fontSize: 10.5, color: AppColors.gold),
                      )
                    : null,
                onTap: () async {
                  await state.setCity(city.id);
                  await state.setCityChosen(true);
                  if (!mounted) return;
                  setState(() => _step = 1);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdhanStep(AppState state) {
    final allGood = _notifications && _exact;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 34, 18, 26),
      children: [
        const Text(
          'خطوة ٢ من ٢ · فعّل الأذان 🔔',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'عشان تسمع الأذان في وقته بالظبط وانت مش فاتح التطبيق، محتاجين ٣ أذونات منك. '
          'المدينة المختارة: ${state.city.name}.',
          style: const TextStyle(
            fontSize: 12.5,
            color: Colors.grey,
            height: 1.8,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              _PermissionRow(
                title: 'إشعارات',
                subtitle: 'عشان يوصلك تنبيه الأذان',
                granted: _notifications,
              ),
              const Divider(height: 1),
              _PermissionRow(
                title: 'منبهات دقيقة',
                subtitle: 'عشان الأذان ييجي في نفس الدقيقة',
                granted: _exact,
              ),
              const Divider(height: 1),
              _PermissionRow(
                title: 'استثناء من توفير البطارية',
                subtitle: 'عشان الأندرويد ما يأخرش التنبيه',
                granted: _battery,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _requestAll,
          icon: const Icon(Icons.check_circle_outline_rounded),
          label: const Text('السماح بالأذونات التلاتة'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            var enabled = await PrayerNotifications.notificationsEnabled();
            if (!enabled) {
              enabled = await PrayerNotifications.requestPermissions();
            }
            if (!enabled) {
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(
                  content: Text(
                    'الإشعارات مقفولة — اسمح بيها الأول عشان تسمع الأذان',
                  ),
                  duration: Duration(seconds: 5),
                ),
              );
              return;
            }
            try {
              await PrayerNotifications.showNow(
                muezzinId: state.muezzinId,
                prayerLabel: state.city.name,
              );
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('الأذان شغال دلوقتي · ارفع صوت الوسائط لو مش سامع'),
                ),
              );
            } catch (e) {
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text('تعذّر تشغيل الصوت: $e')),
              );
            }
          },
          icon: const Icon(Icons.volume_up_rounded),
          label: const Text('جرّب الأذان دلوقتي'),
        ),
        if (!allGood) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0x22C62828),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x55C62828)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFC62828),
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تحذير: طول ما إذن الإشعارات أو المنبهات الدقيقة مقفول، الأذان مش هيضرب في وقته. '
                    'تقدر تفتحهم من إعدادات الموبايل ← التطبيقات ← سكينة ← الإشعارات / المنبهات والتذكيرات.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.8,
                      color: Color(0xFFC62828),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        const Text(
          'مفتاح كل صلاة:',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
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
                  activeThumbColor: AppColors.gold,
                  dense: true,
                  title: Text(prayer.label),
                  onChanged: (v) => state.setAdhanPrayer(prayer, v),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _busy ? null : () => _finish(state),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: AppColors.deepGreen,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: const Text(
            'تمام، فعّل الأذان وابدأ',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(
          onPressed: () async {
            await state.setOnboarded(true);
            if (mounted) Navigator.of(context).pop();
          },
          child: const Text(
            'مش دلوقتي · هفعّله بعدين',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.title,
    required this.subtitle,
    required this.granted,
  });

  final String title;
  final String subtitle;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(
        granted ? Icons.check_circle_rounded : Icons.cancel_outlined,
        color: granted ? AppColors.gold : Colors.grey,
        size: 20,
      ),
      title: Text(title, style: const TextStyle(fontSize: 13.5)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: granted
          ? const Text(
              'مسموح',
              style: TextStyle(fontSize: 11, color: AppColors.gold),
            )
          : const Text(
              'مقفول',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
    );
  }
}
