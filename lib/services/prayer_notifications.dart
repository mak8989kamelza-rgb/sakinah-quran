import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/app_state.dart';
import '../data/prayer_times.dart';

/// مؤذن متاح للاختيار (ملفات صوتية بترخيص CC0 مدمجة في التطبيق).
class Muezzin {
  const Muezzin({
    required this.id,
    required this.name,
    required this.asset,
    required this.credit,
    this.seconds,
  });

  final String id;
  final String name;

  /// اسم الملف في res/raw و assets/audio بدون الامتداد.
  final String asset;

  /// مصدر الصوت ورخصته.
  final String credit;

  final int? seconds;

  String get durationLabel {
    final s = seconds;
    if (s == null) return '';
    final m = s ~/ 60;
    final r = s % 60;
    return m == 0 ? '$r ث' : '$m:${r.toString().padLeft(2, '0')}';
  }

  static const all = <Muezzin>[
    Muezzin(
      id: 'adhan_2',
      name: 'أذان متوسط',
      asset: 'adhan_2',
      credit: 'Aaqib Azeez · CC0',
      seconds: 87,
    ),
    Muezzin(
      id: 'adhan_maahur',
      name: 'أذان مقام ماهور',
      asset: 'adhan_maahur',
      credit: 'Saeed Hatamzadeh · CC BY-SA 4.0',
      seconds: 168,
    ),
    Muezzin(
      id: 'adhan_haram',
      name: 'أذان هادئ طويل',
      asset: 'adhan_haram',
      credit: 'Mahfoudou · CC BY-SA 4.0',
      seconds: 210,
    ),
    Muezzin(
      id: 'adhan_hassan',
      name: 'أذان مسجد الحسن الثاني',
      asset: 'adhan_hassan',
      credit: 'Fraguando · CC BY-SA 4.0',
      seconds: 176,
    ),
  ];

  static Muezzin byId(String id) =>
      all.firstWhere((m) => m.id == id, orElse: () => all.first);
}

/// جدولة إشعارات الأذان في نفس وقت كل صلاة، وتشتغل والتطبيق مقفول.
class PrayerNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static bool exactAllowed = true;

  /// لكل مؤذن قناة إشعارات بصوته · أندرويد ما بيسمحش بتغيير صوت القناة بعد إنشائها.
  static String channelIdFor(Muezzin muezzin) => 'adhan_ch_${muezzin.id}';

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('timezone init failed: $e');
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// يطلب إذن الإشعارات (أندرويد ١٣+) وإذن المنبهات الدقيقة.
  static Future<bool> requestPermissions() async {
    await init();
    final android = _android;
    if (android == null) return true;
    final granted = await android.requestNotificationsPermission() ?? false;
    exactAllowed = await android.requestExactAlarmsPermission() ?? false;
    if (!exactAllowed) {
      exactAllowed = await android.canScheduleExactNotifications() ?? false;
    }
    return granted;
  }

  static Future<bool> notificationsEnabled() async {
    await init();
    final android = _android;
    if (android == null) return true;
    return await android.areNotificationsEnabled() ?? false;
  }

  /// هل الأندرويد بيسمح بمنبهات دقيقة؟
  static Future<bool> canScheduleExact() async {
    await init();
    final android = _android;
    if (android == null) return true;
    return await android.canScheduleExactNotifications() ?? false;
  }

  /// يطلب إذن المنبهات الدقيقة.
  static Future<bool> requestExactPermission() async {
    await init();
    final android = _android;
    if (android == null) return true;
    final granted = await android.requestExactAlarmsPermission() ?? false;
    exactAllowed = granted;
    return granted;
  }

  static Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  /// يلغي الإشعارات اللي رقمها في المدى ده بس، ويسيب الباقي (أذكار/جمعة) شغال.
  static Future<void> cancelRange({required int from, required int to}) async {
    await init();
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id >= from && request.id < to) {
        await _plugin.cancel(id: request.id);
      }
    }
  }

  /// مدى أرقام إشعارات الأذان (يوم × ١٠ + ترتيب الصلاة).
  static const adhanIdRange = (from: 0, to: 100);

  /// يعرض أذانًا فوريًا للتجربة.
  static Future<void> showNow({
    required String muezzinId,
    required String prayerLabel,
  }) async {
    await init();
    final muezzin = Muezzin.byId(muezzinId);
    await _plugin.show(
      id: 9999,
      title: 'الأذان · $prayerLabel',
      body: 'الله أكبر، الله أكبر',
      notificationDetails: _details(muezzin),
    );
  }

  /// إشعار التذكير قبل الأذان · صوت إشعار عادي، مش صوت الأذان.
  static const _reminderChannelId = 'adhan_reminder_v1';

  static NotificationDetails get _reminderDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _reminderChannelId,
          'تذكير قبل الأذان',
          channelDescription: 'تنبيه قبل وقت الصلاة بدقايق',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          color: Color(0xFF0B3B2E),
        ),
      );

  static const _fajrAlarmChannelId = 'fajr_alarm_v1';

  static NotificationDetails get _fajrAlarmDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _fajrAlarmChannelId,
          'منبه الفجر',
          channelDescription: 'تنبيهات متكررة بعد أذان الفجر لحد ما تقوم',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          color: Color(0xFF0B3B2E),
        ),
      );

  static const _adhkarChannelId = 'adhkar_reminder_v1';

  static NotificationDetails get _adhkarDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _adhkarChannelId,
          'تذكير الأذكار',
          channelDescription: 'تذكير أذكار الصباح والمساء',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          color: Color(0xFF0B3B2E),
        ),
      );

  /// تذكير أذكار الصباح والمساء · إشعار يومي في وقتين يختارهم المستخدم.
  /// [morningMinutes] و[eveningMinutes] دقايق من نص الليل.
  static Future<void> scheduleAdhkarReminders({
    required bool enabled,
    required int morningMinutes,
    required int eveningMinutes,
  }) async {
    await init();
    await _plugin.cancel(id: 7001);
    await _plugin.cancel(id: 7002);
    if (!enabled) return;
    final now = DateTime.now();
    Future<void> daily(int id, int minutes, String title, String body) async {
      final at = DateTime(now.year, now.month, now.day)
          .add(Duration(minutes: minutes));
      final first = at.isAfter(now) ? at : at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(first, tz.local),
        notificationDetails: _adhkarDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'adhkar:reminder',
      );
    }

    await daily(7001, morningMinutes, 'أذكار الصباح', 'ابدأ يومك بذكر الله');
    await daily(7002, eveningMinutes, 'أذكار المساء', 'اختم يومك بذكر الله');
  }

  /// تذكير أذكار النوم · إشعار يومي واحد في الوقت اللي يختاره.
  static Future<void> scheduleSleepReminder({
    required bool enabled,
    required int minutes,
  }) async {
    await init();
    await _plugin.cancel(id: 7003);
    if (!enabled) return;
    final now = DateTime.now();
    final at = DateTime(now.year, now.month, now.day)
        .add(Duration(minutes: minutes));
    final first = at.isAfter(now) ? at : at.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: 7003,
      title: 'أذكار النوم',
      body: 'اقرأ أذكار النوم قبل ما تنام · من حصن المسلم',
      scheduledDate: tz.TZDateTime.from(first, tz.local),
      notificationDetails: _adhkarDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'adhkar:sleep',
    );
  }

  /// تذكير أذكار بعد الصلاة · بعد كل فريضة بـ[delayMinutes] دقيقة، ٧ أيام لقدام.
  static Future<int> scheduleAfterPrayerReminders({
    required bool enabled,
    required City city,
    required CalcMethod method,
    Map<Prayer, int> offsets = const {},
    int delayMinutes = 15,
    int days = 7,
  }) async {
    await init();
    await cancelRange(from: 7100, to: 7200);
    if (!enabled) return 0;

    const prayers = [
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    ];
    final now = DateTime.now();
    var scheduled = 0;
    for (var day = 0; day < days; day++) {
      final date = now.add(Duration(days: day));
      final times = PrayerTimes.compute(
          date: date, city: city, method: method, offsets: offsets);
      for (final prayer in prayers) {
        final instant = times.times[prayer];
        if (instant == null) continue;
        final when = instant.add(Duration(minutes: delayMinutes));
        if (!when.isAfter(now)) continue;
        try {
          await _plugin.zonedSchedule(
            id: 7100 + day * 10 + prayer.index,
            title: 'أذكار بعد صلاة ${prayer.label}',
            body: 'سبحان الله ٣٣ · الحمد لله ٣٣ · الله أكبر ٣٤',
            scheduledDate: tz.TZDateTime.from(when, tz.local),
            notificationDetails: _adhkarDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: 'adhkar:after_prayer',
          );
          scheduled++;
        } catch (e) {
          debugPrint('after-prayer reminder failed: $e');
        }
      }
    }
    return scheduled;
  }

  static NotificationDetails _details(Muezzin muezzin) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelIdFor(muezzin),
        'أذان · ${muezzin.name}',
        channelDescription: 'أذان كل صلاة في وقتها بالظبط',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(muezzin.asset),
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        styleInformation: const BigTextStyleInformation(''),
        color: const Color(0xFF0B3B2E),
        enableVibration: true,
        fullScreenIntent: false,
      ),
    );
  }

  /// حالة النظام على الجهاز: إشعارات مفعّلة؟ منبهات دقيقة؟ التطبيق خارج توفير البطارية؟
  static Future<({bool notifications, bool exact, bool battery})> systemStatus() async {
    await init();
    final android = _android;
    var notifications = true;
    var exact = true;
    if (android != null) {
      try {
        notifications = await android.areNotificationsEnabled() ?? true;
      } catch (_) {
        notifications = true;
      }
      try {
        exact = await android.canScheduleExactNotifications() ?? true;
      } catch (_) {
        exact = true;
      }
      exactAllowed = exact;
    }
    var battery = true;
    try {
      battery = await Permission.ignoreBatteryOptimizations.status.isGranted;
    } catch (_) {
      battery = true;
    }
    return (notifications: notifications, exact: exact, battery: battery);
  }

  /// يجدول أذان تجريبي بعد [after] · للتأكد إنه بيرن والتطبيق مقفول.
  static Future<bool> scheduleTest({
    required String muezzinId,
    required String prayerLabel,
    Duration after = const Duration(minutes: 1),
  }) async {
    await init();
    final android = _android;
    if (android != null) {
      final canExact = await android.canScheduleExactNotifications() ?? false;
      exactAllowed = canExact;
      if (!canExact) {
        try {
          exactAllowed = await android.requestExactAlarmsPermission() ?? false;
        } catch (_) {}
      }
    }
    final muezzin = Muezzin.byId(muezzinId);
    final when = tz.TZDateTime.now(tz.local).add(after);
    await _plugin.zonedSchedule(
      id: 8888,
      title: 'أذان تجريبي · $prayerLabel',
      body: 'الله أكبر، الله أكبر',
      scheduledDate: when,
      notificationDetails: _details(muezzin),
      androidScheduleMode: exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'prayer:test',
    );
    return exactAllowed;
  }

  /// يجدول أذان الأيام القادمة لكل الصلوات المفعّلة.
  /// يرجع عدد الإشعارات المجدولة.
  static Future<int> scheduleAhead({
    required City city,
    required CalcMethod method,
    required Set<Prayer> prayers,
    required String muezzinId,
    Map<Prayer, String> prayerMuezzins = const {},
    Map<Prayer, int> offsets = const {},
    int preAdhanMinutes = 0,
    bool fajrAlarm = false,
    int days = 10,
  }) async {
    await init();
    await cancelRange(from: adhanIdRange.from, to: adhanIdRange.to);
    if (prayers.isEmpty) return 0;

    // لكل صلاة مؤذنها (ولو مفيش اختيار خاص، المؤذن العام).
    final muezzinFor = <Prayer, Muezzin>{
      for (final prayer in prayers)
        prayer: Muezzin.byId(prayerMuezzins[prayer] ?? muezzinId),
    };
    final detailsFor = <String, NotificationDetails>{
      for (final m in muezzinFor.values) m.id: _details(m),
    };
    final mode = exactAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now();
    var scheduled = 0;
    for (var day = 0; day < days; day++) {
      final date = now.add(Duration(days: day));
      final times = PrayerTimes.compute(
          date: date, city: city, method: method, offsets: offsets);
      for (final prayer in prayers) {
        final instant = times.times[prayer];
        if (instant == null || !instant.isAfter(now)) continue;
        final when = tz.TZDateTime.from(instant, tz.local);
        final id = day * 10 + prayer.index;
        try {
          await _plugin.zonedSchedule(
            id: id,
            title: 'حان وقت صلاة ${prayer.label}',
            body: 'الله أكبر، الله أكبر · ${city.name}',
            scheduledDate: when,
            notificationDetails: detailsFor[muezzinFor[prayer]!.id]!,
            androidScheduleMode: mode,
            payload: 'prayer:${prayer.name}',
          );
          scheduled++;
        } catch (e) {
          debugPrint('schedule failed for $prayer day $day: $e');
        }
      }
    }
    return scheduled;
  }

  static const _fridayChannelId = 'friday_khutbah_v1';

  /// تذكير أسبوعي قبل خطبة الجمعة (يتكرر كل جمعة لوحده).
  static Future<void> scheduleFridayReminder({
    required DateTime khutbahLocal,
    required int minutes,
  }) async {
    await init();
    await _plugin.cancel(id: 9401);
    if (minutes <= 0) return;
    final when = tz.TZDateTime.from(
      khutbahLocal.subtract(Duration(minutes: minutes)),
      tz.local,
    );
    try {
      await _plugin.zonedSchedule(
        id: 9401,
        title: 'الجمعة · الخطبة بعد ${minutes} دقيقة',
        body: 'جهّز نفسك للجمعة · تقبّل الله',
        scheduledDate: when,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _fridayChannelId,
            'تذكير الجمعة',
            channelDescription: 'تنبيه قبل خطبة الجمعة',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: exactAllowed
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: 'jumuah:reminder',
      );
    } catch (e) {
      debugPrint('friday reminder failed: $e');
    }
  }

  /// يعيد جدولة الأذان حسب إعدادات [state] الحالية.
  static Future<int> rescheduleFor(AppState state) async {
    if (!state.adhanEnabled) {
      await cancelRange(from: adhanIdRange.from, to: adhanIdRange.to);
      await state.setAdhanScheduledCount(0);
      return 0;
    }
    final count = await scheduleAhead(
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
    return count;
  }

  /// المواقيت القادمة المجدولة (للعرض في الإعدادات).
  static Future<int> pendingCount() async {
    await init();
    final list = await _plugin.pendingNotificationRequests();
    return list.length;
  }
}
