import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../data/prayer_times.dart';
import '../../services/prayer_notifications.dart';
import '../../services/silent_mode.dart';
import 'muezzin_picker_screen.dart';
import '../../widgets/common.dart';
import '../../widgets/premium.dart';

/// إعدادات الأذان: تفعيل الإشعارات، اختيار المؤذن، وكل صلاة على حدة.
class AdhanSettingsScreen extends StatefulWidget {
  const AdhanSettingsScreen({super.key});

  @override
  State<AdhanSettingsScreen> createState() => _AdhanSettingsScreenState();
}

class _AdhanSettingsScreenState extends State<AdhanSettingsScreen>
    with WidgetsBindingObserver {
  int _pending = 0;
  bool _loading = true;
  ({bool notifications, bool exact, bool battery})? _status;
  bool _silentAccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// لما يرجع من إعدادات النظام نشوف الإذن اتفتح ولا لأ.
  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final count = await PrayerNotifications.pendingCount();
    final status = await PrayerNotifications.systemStatus();
    final silentAccess = await SilentMode.hasAccess();
    if (!mounted) return;
    setState(() {
      _pending = count;
      _status = status;
      _silentAccess = silentAccess;
      _loading = false;
    });
  }

  /// يطلب كل الأذونات اللي الأذان محتاجها.
  Future<void> _requestAll() async {
    try {
      await PrayerNotifications.requestPermissions();
      await Permission.ignoreBatteryOptimizations.request();
    } catch (e) {
      debugPrint('permission request failed: $e');
    }
  }

  Future<void> _reschedule(AppState state) async {
    final ok = await PrayerNotifications.requestPermissions();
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
    if (!mounted) return;
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'تم جدولة $count أذان للـ ١٠ أيام القادمة'
              : 'الإشعارات مش مفعّلة · فعّل إذن الإشعارات من إعدادات الموبايل',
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
                    ? 'مجدول $_pending أذان · يشتغل والتطبيق مقفول'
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
          const SectionHeader('حالة النظام'),
          Card(
            child: Column(
              children: [
                _StatusRow(
                  ok: _status?.notifications ?? true,
                  title: 'إذن الإشعارات',
                  hint: 'من غيره الأذان مش هيظهر خالص',
                ),
                _StatusRow(
                  ok: _status?.exact ?? true,
                  title: 'منبهات دقيقة (Exact alarms)',
                  hint: 'من غيرها الأذان ممكن يتأخر دقايق',
                ),
                _StatusRow(
                  ok: _status?.battery ?? true,
                  title: 'خارج توفير البطارية',
                  hint: 'توفير البطارية بيأخر التنبيهات',
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.notifications_active_rounded,
                    color: context.accent,
                    size: 20,
                  ),
                  title: const Text(
                    'جرّب أذان بعد دقيقة',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5),
                  ),
                  subtitle: const Text(
                    'اقفل الشاشة أو اسحب التطبيق من الريكاسنت · لازم يرن',
                    style: TextStyle(fontSize: 11),
                  ),
                  onTap: () async {
                    var notifications =
                        await PrayerNotifications.notificationsEnabled();
                    if (!notifications) {
                      notifications =
                          await PrayerNotifications.requestPermissions();
                    }
                    if (!context.mounted) return;
                    if (!notifications) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'الإشعارات مقفولة — مفيش أذان هيظهر. اسمح بيها من إعدادات الموبايل',
                          ),
                          duration: Duration(seconds: 5),
                        ),
                      );
                      return;
                    }
                    final exact = await PrayerNotifications.scheduleTest(
                      muezzinId: state.muezzinId,
                      prayerLabel: state.city.name,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          exact
                              ? 'تم · هيأذن بعد دقيقة بالظبط'
                              : 'تم · بس بدون إذن المنبهات الدقيقة، ممكن يتأخر شوية',
                        ),
                      ),
                    );
                    await _refresh();
                  },
                ),
                if ((_status?.notifications ?? true) == false ||
                    (_status?.exact ?? true) == false ||
                    (_status?.battery ?? true) == false)
                  ListTile(
                    leading: Icon(
                      Icons.build_circle_rounded,
                      color: context.accent,
                      size: 20,
                    ),
                    title: const Text(
                      'إصلاح الأذونات الناقصة',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5),
                    ),
                    onTap: () async {
                      await _requestAll();
                      await _refresh();
                    },
                  ),
              ],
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
          const SectionHeader('الصامت التلقائي وقت الصلاة'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: state.silentEnabled,
                  activeThumbColor: context.accent,
                  title: const Text(
                    'يسكّت الموبايل وقت الصلاة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    state.silentEnabled
                        ? (_silentAccess
                            ? 'يبدأ بعد الأذان بـ${toArabicDigits(state.silentDelay)} دقيقة ويفضل ${toArabicDigits(state.silentMinutes)} دقيقة'
                            : 'محتاج إذن «عدم الإزعاج» من إعدادات الموبايل')
                        : 'الموبايل يفضل عادي · الأذان بيرن عادي',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  onChanged: (value) async {
                    await state.setSilentEnabled(value);
                    if (!mounted) return;
                    await _refresh();
                    if (!value || !mounted) return;
                    if (!_silentAccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('فعّل إذن عدم الإزعاج من الزرار اللي تحت'),
                        ),
                      );
                    }
                  },
                ),
                if (state.silentEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    dense: true,
                    title: const Text('يبدأ بعد الأذان بـ',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    trailing: DropdownButton<int>(
                      value: const [0, 2, 5, 10, 15, 20]
                              .contains(state.silentDelay)
                          ? state.silentDelay
                          : 5,
                      underline: const SizedBox.shrink(),
                      items: const [0, 2, 5, 10, 15, 20]
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  m == 0
                                      ? 'مباشرة'
                                      : '${toArabicDigits(m)} دقيقة',
                                  style: const TextStyle(
                                      fontFamily: 'Cairo', fontSize: 12.5),
                                ),
                              ))
                          .toList(),
                      onChanged: (v) async {
                        if (v == null) return;
                        await state.setSilentDelay(v);
                        if (mounted) await _refresh();
                      },
                    ),
                  ),
                  ListTile(
                    dense: true,
                    title: const Text('ويفضل لمدة',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    trailing: DropdownButton<int>(
                      value: const [5, 10, 15, 20, 30, 45, 60]
                              .contains(state.silentMinutes)
                          ? state.silentMinutes
                          : 15,
                      underline: const SizedBox.shrink(),
                      items: const [5, 10, 15, 20, 30, 45, 60]
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  '${toArabicDigits(m)} دقيقة',
                                  style: const TextStyle(
                                      fontFamily: 'Cairo', fontSize: 12.5),
                                ),
                              ))
                          .toList(),
                      onChanged: (v) async {
                        if (v == null) return;
                        await state.setSilentMinutes(v);
                        if (mounted) await _refresh();
                      },
                    ),
                  ),
                  if (!_silentAccess)
                    ListTile(
                      leading: Icon(Icons.do_not_disturb_on_rounded,
                          color: context.accent, size: 20),
                      title: const Text('افتح إعدادات «عدم الإزعاج»',
                          style:
                              TextStyle(fontFamily: 'Cairo', fontSize: 13.5)),
                      subtitle: const Text(
                        'إذن واحد بس · من غير ما تختار تطبيق من القايمة، سكينة بس',
                        style: TextStyle(fontSize: 11),
                      ),
                      onTap: () async {
                        await SilentMode.openAccessSettings();
                      },
                    )
                  else
                    ListTile(
                      leading: Icon(Icons.nightlight_round,
                          color: context.accent, size: 20),
                      title: const Text('جرّب الصامت دقيقة',
                          style:
                              TextStyle(fontFamily: 'Cairo', fontSize: 13.5)),
                      subtitle: const Text(
                        'هيسكّت دلوقتي ويفك لوحده بعد دقيقة',
                        style: TextStyle(fontSize: 11),
                      ),
                      onTap: () async {
                        final allowed = await SilentMode.hasAccess();
                        if (!context.mounted) return;
                        if (!allowed) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'محتاج إذن «عدم الإزعاج» الأول — من الزرار اللي فوق',
                              ),
                              action: SnackBarAction(
                                label: 'افتح الإذن',
                                onPressed: SilentMode.openAccessSettings,
                              ),
                            ),
                          );
                          return;
                        }
                        await SilentMode.silenceNow(1);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('اتفعّل · هيفك لوحده بعد دقيقة'),
                          ),
                        );
                      },
                    ),
                ],
              ],
            ),
          ),
          const SectionHeader('منبه الفجر والأذكار'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: state.fajrAlarm,
                  activeThumbColor: context.accent,
                  title: const Text('منبه الفجر',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                    'تنبيهات متكررة بعد الأذان (٥ و١٠ و٢٠ و٣٠ دقيقة) لحد ما تقوم',
                    style: TextStyle(fontSize: 11),
                  ),
                  onChanged: (value) async {
                    await state.setFajrAlarm(value);
                    if (!context.mounted) return;
                    await _reschedule(state);
                  },
                ),
                SwitchListTile(
                  value: state.adhkarReminder,
                  activeThumbColor: context.accent,
                  title: const Text('تذكير أذكار الصباح والمساء',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    state.adhkarReminder
                        ? '${_clockLabel(state.adhkarMorning)} و${_clockLabel(state.adhkarEvening)} كل يوم'
                        : 'إشعار يومي في وقتين تختارهم',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onChanged: (value) async {
                    await state.setAdhkarReminder(value);
                    await PrayerNotifications.scheduleAdhkarReminders(
                      enabled: value,
                      morningMinutes: state.adhkarMorning,
                      eveningMinutes: state.adhkarEvening,
                    );
                    if (mounted) setState(() {});
                  },
                ),
                if (state.adhkarReminder)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _toTimeOfDay(state.adhkarMorning),
                              );
                              if (picked == null) return;
                              final minutes = picked.hour * 60 + picked.minute;
                              await state.setAdhkarMorning(minutes);
                              await PrayerNotifications.scheduleAdhkarReminders(
                                enabled: true,
                                morningMinutes: minutes,
                                eveningMinutes: state.adhkarEvening,
                              );
                              if (mounted) setState(() {});
                            },
                            icon: const Icon(Icons.wb_sunny_rounded, size: 16),
                            label: Text('الصباح ${_clockLabel(state.adhkarMorning)}',
                                style: const TextStyle(fontSize: 11.5)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: _toTimeOfDay(state.adhkarEvening),
                              );
                              if (picked == null) return;
                              final minutes = picked.hour * 60 + picked.minute;
                              await state.setAdhkarEvening(minutes);
                              await PrayerNotifications.scheduleAdhkarReminders(
                                enabled: true,
                                morningMinutes: state.adhkarMorning,
                                eveningMinutes: minutes,
                              );
                              if (mounted) setState(() {});
                            },
                            icon: const Icon(Icons.nightlight_round, size: 16),
                            label: Text('المساء ${_clockLabel(state.adhkarEvening)}',
                                style: const TextStyle(fontSize: 11.5)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SectionHeader('تنبيه قبل الأذان'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in const [0, 5, 10, 15, 20])
                        ChoiceChip(
                          label: Text(m == 0 ? 'مقفول' : 'قبلها $m د'),
                          selected: state.preAdhanMinutes == m,
                          showCheckmark: false,
                          selectedColor: context.accent,
                          labelStyle: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: state.preAdhanMinutes == m
                                ? Colors.white
                                : null,
                          ),
                          onSelected: (_) async {
                            await state.setPreAdhanMinutes(m);
                            if (!context.mounted) return;
                            await _reschedule(state);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'إشعار بصوت عادي (مش صوت الأذان) قبل الصلاة، عشان تلحق تستعد.',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SectionHeader('تذكير الأذكار'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: state.sleepReminder,
                  activeThumbColor: context.accent,
                  title: const Text('تذكير أذكار النوم',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    state.sleepReminder
                        ? 'كل يوم ${_clockLabel(state.sleepMinutes)}'
                        : 'إشعار قبل النوم بأذكار النوم',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onChanged: (value) async {
                    await state.setSleepReminder(value);
                    await PrayerNotifications.scheduleSleepReminder(
                      enabled: value,
                      minutes: state.sleepMinutes,
                    );
                    if (mounted) setState(() {});
                  },
                ),
                if (state.sleepReminder)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _toTimeOfDay(state.sleepMinutes),
                        );
                        if (picked == null) return;
                        final minutes = picked.hour * 60 + picked.minute;
                        await state.setSleepMinutes(minutes);
                        await PrayerNotifications.scheduleSleepReminder(
                          enabled: true,
                          minutes: minutes,
                        );
                        if (mounted) setState(() {});
                      },
                      icon: const Icon(Icons.bedtime_rounded, size: 16),
                      label: Text('وقت التذكير ${_clockLabel(state.sleepMinutes)}',
                          style: const TextStyle(fontSize: 11.5)),
                    ),
                  ),
                SwitchListTile(
                  value: state.afterPrayerReminder,
                  activeThumbColor: context.accent,
                  title: const Text('تذكير أذكار بعد الصلاة',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                    'بعد كل فريضة بربع ساعة · لمدة أسبوع لقدام',
                    style: TextStyle(fontSize: 11),
                  ),
                  onChanged: (value) async {
                    await state.setAfterPrayerReminder(value);
                    await PrayerNotifications.scheduleAfterPrayerReminders(
                      enabled: value,
                      city: state.city,
                      method: state.method,
                      offsets: state.prayerOffsets,
                    );
                    if (mounted) setState(() {});
                  },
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
                    ? 'نفس الصوت لكل الصلوات · اضغط للاختيار والاستماع'
                    : 'كل صلاة بصوت مختلف · اضغط للتعديل',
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
            onPressed: () => _testAdhanSound(state),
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
                    '٤. المواقيت محسوبة على المدينة المختارة · غيّرها من شاشة المواقيت.',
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
  String _clockLabel(int minutes) {
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    final suffix = h < 12 ? 'ص' : 'م';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12:${m.toString().padLeft(2, '0')} $suffix';
  }

  TimeOfDay _toTimeOfDay(int minutes) =>
      TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60);

  /// «جرّب صوت الأذان»: بيتأكد من إذن الإشعارات الأول وبعدين بيشغّل الأذان،
  /// وبيقول للمستخدم بالظبط حصل إيه — بدل ما الزرار يبان كأنه مش شغال.
  Future<void> _testAdhanSound(AppState state) async {
    final messenger = ScaffoldMessenger.of(context);
    var enabled = await PrayerNotifications.notificationsEnabled();
    if (!enabled) {
      enabled = await PrayerNotifications.requestPermissions();
    }
    if (!enabled) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: const Text(
            'الإشعارات مقفولة للتطبيق — من إعدادات الموبايل: التطبيقات › سكينة › الإشعارات › اسمح',
          ),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'تمام',
            onPressed: () {},
          ),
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
          content: Text('الأذان شغال دلوقتي · لو مش سامع حاجة ارفع صوت الوسائط'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('تعذّر تشغيل الصوت: $e')),
      );
    }
    await _refresh();
  }
}


class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.ok, required this.title, required this.hint});

  final bool ok;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      dense: true,
      leading: Icon(
        ok ? Icons.check_circle_rounded : Icons.error_rounded,
        color: ok ? palette.accent : Colors.orangeAccent,
        size: 20,
      ),
      title: Text(
        title,
        style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
      ),
      subtitle: ok ? null : Text(hint, style: const TextStyle(fontSize: 10.5)),
    );
  }

}
