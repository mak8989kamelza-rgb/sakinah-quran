import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/prayer_times.dart';
import '../services/prayer_verify.dart';
import '../services/silent_mode.dart';

/// حالة التطبيق العامة: الإعدادات، آخر موضع قراءة، المفضلة، السبحة، تقدّم الأذكار.
class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    _themeMode = _readTheme();
    _fontScale = _prefs.getDouble(_kFontScale) ?? 1.0;
    _lastRead = ReadingPosition.fromJsonString(_prefs.getString(_kLastRead));
    _favorites = (_prefs.getStringList(_kFavorites) ?? const []).toSet();
    _tasbihCount = _prefs.getInt(_kTasbihCount) ?? 0;
    _tasbihTarget = _prefs.getInt(_kTasbihTarget) ?? 33;
    _tasbihDhikr = _prefs.getString(_kTasbihDhikr) ?? 'سبحان الله';
    _cityId = _prefs.getString(_kCity) ?? Cities.defaultCityId;
    _cityChosen = _prefs.getBool(_kCityChosen) ?? false;
    _onboarded = _prefs.getBool(_kOnboarded) ?? false;
    _paletteId = _prefs.getString(_kPalette) ?? 'navygold';
    _method = CalcMethod.values.firstWhere(
      (m) => m.name == (_prefs.getString(_kMethod) ?? 'egyptian'),
      orElse: () => CalcMethod.egyptian,
    );
    _methodChosen = _prefs.getBool(_kMethodChosen) ?? false;
    if (!_methodChosen) {
      _method = defaultMethodForCity(Cities.byId(_cityId));
    }
    _loadPrayed();
    _umrahDone = (_prefs.getStringList(_kUmrahDone) ?? const [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    _loadAdhkarProgress();
    _loadAdhanAndWird();
    _loadVerification();
    _heroImageId = _prefs.getString(_kHeroImage) ?? 'haram';
    _qiblaLocked = _prefs.getDouble(_kQiblaLock);
    _loadQada();
    _masjidName = _prefs.getString(_kMasjidName) ?? '';
    _masjidOffset = _prefs.getInt(_kMasjidOffset) ?? 0;
    _silentEnabled = _prefs.getBool(_kSilentEnabled) ?? false;
    _silentDelay = _prefs.getInt(_kSilentDelay) ?? 5;
    _silentMinutes = _prefs.getInt(_kSilentMinutes) ?? 15;
  }

  static const _kTheme = 'theme_mode';
  static const _kFontScale = 'quran_font_scale';
  static const _kLastRead = 'last_read';
  static const _kFavorites = 'favorites';
  static const _kTasbihCount = 'tasbih_count';
  static const _kTasbihTarget = 'tasbih_target';
  static const _kTasbihDhikr = 'tasbih_dhikr';
  static const _kCity = 'prayer_city';
  static const _kCityChosen = 'city_chosen';
  static const _kOnboarded = 'onboarded';
  static const _kPalette = 'palette_id';
  static const _kMethod = 'prayer_method';
  static const _kMethodChosen = 'prayer_method_manual';
  static const _kAdhkar = 'adhkar_progress';
  static const _kAdhkarDay = 'adhkar_progress_day';
  static const _kAdhkarStart = 'adhkar_cycle_start';
  static const _kAdhanEnabled = 'adhan_enabled';
  static const _kAdhanPrayers = 'adhan_prayers';
  static const _kMuezzin = 'adhan_muezzin';
  static const _kPrayerMuezzins = 'adhan_prayer_muezzins';
  static const _kPreAdhan = 'adhan_pre_minutes';
  static const _kKhatmaRead = 'khatma_pages_read';
  static const _kKhatmaPerDay = 'khatma_pages_per_day';
  static const _kImsakOffset = 'imsak_offset_minutes';
  static const _kFajrAlarm = 'fajr_alarm';
  static const _kAdhkarReminder = 'adhkar_reminder_enabled';
  static const _kSleepReminder = 'sleep_reminder_enabled';
  static const _kSleepMinutes = 'sleep_reminder_minutes';
  static const _kAfterPrayerReminder = 'after_prayer_reminder_enabled';
  static const _kAdhkarMorning = 'adhkar_morning_minutes';
  static const _kAdhkarEvening = 'adhkar_evening_minutes';
  static const _kAdhanScheduled = 'adhan_scheduled_count';
  static const _kWirdTarget = 'wird_target';
  static const _kUmrahDone = 'umrah_steps_done';
  static const _kPrayed = 'prayed_prayers';
  static const _kWirdAyahs = 'wird_today_ayahs';
  static const _kWirdDay = 'wird_day';
  static const _kWirdStreak = 'wird_streak';
  static const _kWirdLastDay = 'wird_last_complete_day';
  static const _kWirdHistory = 'wird_history';
  static const _kFamily = 'family_counters';
  static const _kKids = 'kids_memorized';
  static const _kKhutbahLog = 'khutbah_log';
  static const _kFridayReminder = 'friday_reminder_minutes';
  static const _kHeroImage = 'hero_image';
  static const _kQiblaLock = 'qibla_locked_heading';
  static const _kQada = 'qada_counts';
  static const _kQadaDone = 'qada_done';
  static const _kMasjidName = 'masjid_name';
  static const _kMasjidOffset = 'masjid_offset';
  static const _kSilentEnabled = 'silent_mode_enabled';
  static const _kSilentDelay = 'silent_delay_minutes';
  static const _kSilentMinutes = 'silent_minutes';
  static const _kVerify = 'prayer_verification';
  static const _kVerifyDay = 'prayer_verification_day';

  final SharedPreferences _prefs;

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppState(prefs);
  }

  // ---------- الثيم ----------
  late ThemeMode _themeMode;
  ThemeMode get themeMode => _themeMode;

  ThemeMode _readTheme() {
    final v = _prefs.getString(_kTheme) ?? 'system';
    return switch (v) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_kTheme, mode.name);
  }

  // ---------- حجم خط المصحف ----------
  late double _fontScale;
  double get fontScale => _fontScale;

  Future<void> setFontScale(double value) async {
    _fontScale = value.clamp(0.8, 2.0);
    notifyListeners();
    await _prefs.setDouble(_kFontScale, _fontScale);
  }

  // ---------- آخر موضع قراءة ----------
  ReadingPosition? _lastRead;
  ReadingPosition? get lastRead => _lastRead;

  Future<void> saveReadingPosition(int surah, int ayah) async {
    if (surah < 1 || surah > 114 || ayah < 1) return;
    _lastRead = ReadingPosition(surah: surah, ayah: ayah);
    notifyListeners();
    await _prefs.setString(_kLastRead, _lastRead!.encode());
  }

  // ---------- المفضلة ----------
  late Set<String> _favorites;
  Set<String> get favorites => Set.unmodifiable(_favorites);

  static String favKey(int surah, int ayah) => '$surah:$ayah';

  bool isFavorite(int surah, int ayah) => _favorites.contains(favKey(surah, ayah));

  Future<void> toggleFavorite(int surah, int ayah) async {
    final key = favKey(surah, ayah);
    if (!_favorites.remove(key)) _favorites.add(key);
    notifyListeners();
    await _prefs.setStringList(_kFavorites, _favorites.toList());
  }

  // ---------- السبحة ----------
  late int _tasbihCount;
  late int _tasbihTarget;
  late String _tasbihDhikr;

  int get tasbihCount => _tasbihCount;
  int get tasbihTarget => _tasbihTarget;
  String get tasbihDhikr => _tasbihDhikr;

  /// يزيد العدّاد واحدة ويعيد العدد الجديد.
  Future<int> tasbihTap() async {
    _tasbihCount += 1;
    notifyListeners();
    await _prefs.setInt(_kTasbihCount, _tasbihCount);
    return _tasbihCount;
  }

  Future<void> tasbihReset() async {
    _tasbihCount = 0;
    notifyListeners();
    await _prefs.setInt(_kTasbihCount, 0);
  }

  Future<void> tasbihSetTarget(int target) async {
    _tasbihTarget = target < 1 ? 1 : target;
    notifyListeners();
    await _prefs.setInt(_kTasbihTarget, _tasbihTarget);
  }

  Future<void> tasbihSetDhikr(String dhikr) async {
    _tasbihDhikr = dhikr;
    notifyListeners();
    await _prefs.setString(_kTasbihDhikr, dhikr);
  }

  // ---------- المواقيت ----------
  late String _cityId;
  late CalcMethod _method;

  String get cityId => _cityId;
  CalcMethod get method => _method;
  City get city => Cities.byId(_cityId);

  bool _cityChosen = false;
  bool get cityChosen => _cityChosen;

  /// هل المستخدم اختار طريقة الحساب بنفسه؟ لو لأ، بتتحدد تلقائيًا حسب المدينة.
  late bool _methodChosen;
  bool get methodChosen => _methodChosen;

  /// الطريقة اللي بتتحدد تلقائيًا للمدينة الحالية.
  CalcMethod get autoMethod => defaultMethodForCity(city);

  bool _onboarded = false;
  bool get onboarded => _onboarded;

  String _paletteId = 'navygold';
  String get paletteId => _paletteId;

  Future<void> setPaletteId(String id) async {
    _paletteId = id;
    notifyListeners();
    await _prefs.setString(_kPalette, id);
  }

  Future<void> setOnboarded(bool value) async {
    _onboarded = value;
    notifyListeners();
    await _prefs.setBool(_kOnboarded, value);
  }

  Future<void> setCityChosen(bool value) async {
    _cityChosen = value;
    notifyListeners();
    await _prefs.setBool(_kCityChosen, value);
  }

  Future<void> setCity(String id) async {
    _cityId = id;
    if (!_methodChosen) {
      _method = defaultMethodForCity(Cities.byId(id));
      await _prefs.setString(_kMethod, _method.name);
    }
    _verification = null;
    notifyListeners();
    await _prefs.setString(_kCity, id);
    await _prefs.remove(_kVerify);
    await _prefs.remove(_kVerifyDay);
    if (_silentEnabled) await applySilentMode();
  }

  Future<void> setMethod(CalcMethod m) async {
    _method = m;
    _methodChosen = true;
    await _prefs.setBool(_kMethodChosen, true);
    _verification = null;
    notifyListeners();
    await _prefs.setString(_kMethod, m.name);
    await _prefs.remove(_kVerify);
    await _prefs.remove(_kVerifyDay);
    if (_silentEnabled) await applySilentMode();
  }

  /// يرجع لطريقة الحساب التلقائية (حسب المدينة) ويلغي الاختيار اليدوي.
  Future<void> resetMethodToAuto() async {
    _methodChosen = false;
    await _prefs.setBool(_kMethodChosen, false);
    await setMethod(defaultMethodForCity(city));
    _methodChosen = false;
    await _prefs.setBool(_kMethodChosen, false);
  }

  // ---------- التحقق من المواقيت مقابل مصدر خارجي ----------
  PrayerVerification? _verification;
  bool _verifying = false;

  /// آخر نتيجة تحقق محفوظة (null يعني المواقيت محسوبة محليًا بس).
  PrayerVerification? get verification => _verification;
  bool get verifying => _verifying;

  /// التصحيحات المطبّقة على الحساب المحلي.
  Map<Prayer, int> get prayerOffsets {
    final v = _verification;
    if (v == null) return const {};
    if (v.cityId != _cityId || v.method != _method) return const {};
    return v.offsets;
  }

  /// هل المواقيت الحالية متحقَّق منها (أو مطابقة) لمصدر خارجي؟
  bool get prayerTimesVerified {
    final v = _verification;
    return v != null && v.cityId == _cityId && v.method == _method;
  }

  String get _verifyDayKey => _todayKey();

  void _loadVerification() {
    final raw = _prefs.getString(_kVerify);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _verification = PrayerVerification.fromJson(json);
    } catch (_) {
      _verification = null;
    }
  }

  /// يتحقق من المواقيت لو فيه إنترنت (مرة كل يوم، أو لو [force]).
  /// لو مفيش نت بيرجع false وبيسيب الحساب المحلي شغال عادي.
  Future<bool> verifyPrayerTimes({bool force = false}) async {
    if (_verifying) return false;
    final today = _verifyDayKey;
    if (!force && _prefs.getString(_kVerifyDay) == today && prayerTimesVerified) {
      return true;
    }
    _verifying = true;
    notifyListeners();
    try {
      final result = await PrayerVerifyService.check(
        city: city,
        method: _method,
        date: DateTime.now(),
      );
      if (result == null) return false;
      _verification = result;
      await _prefs.setString(_kVerify, jsonEncode(result.toJson()));
      await _prefs.setString(_kVerifyDay, today);
      return true;
    } finally {
      _verifying = false;
      notifyListeners();
    }
  }

  /// يشيل التصحيح ويرجع للحساب المحلي.
  Future<void> clearVerification() async {
    _verification = null;
    notifyListeners();
    await _prefs.remove(_kVerify);
    await _prefs.remove(_kVerifyDay);
  }

  // ---------- تقدّم الأذكار (عدّاد لكل ذكر، يتصفّر كل يوم) ----------
  final Map<String, int> _adhkarCounts = {};

  /// العدّاد بيتصفّر بعد ٢٤ ساعة من أول فتح (زي سكون)، مش نص الليل.
  static const adhkarCycle = Duration(hours: 24);

  void _loadAdhkarProgress() {
    final startedAt = _prefs.getInt(_kAdhkarStart);
    if (startedAt == null) return;
    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(startedAt),
    );
    if (age >= adhkarCycle) return; // خلصت الـ٢٤ ساعة: نبدأ من صفر
    final raw = _prefs.getString(_kAdhkar);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      map.forEach((k, v) => _adhkarCounts[k] = (v as num).toInt());
    } catch (_) {}
  }

  int adhkarCount(String dhikrId) => _adhkarCounts[dhikrId] ?? 0;

  /// بداية الدورة الحالية للعدّادات (بتتجدد كل ٢٤ ساعة).
  DateTime? get adhkarCycleStart {
    final startedAt = _prefs.getInt(_kAdhkarStart);
    return startedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(startedAt);
  }

  Future<int> adhkarTap(String dhikrId) async {
    final startedAt = _prefs.getInt(_kAdhkarStart);
    final expired = startedAt == null ||
        DateTime.now().difference(
              DateTime.fromMillisecondsSinceEpoch(startedAt),
            ) >=
            adhkarCycle;
    if (expired) {
      // دورة جديدة: نصّفر كل العدّادات ونبدأ من الآن.
      _adhkarCounts.clear();
      await _prefs.setString(_kAdhkar, jsonEncode(_adhkarCounts));
      await _prefs.setInt(
          _kAdhkarStart, DateTime.now().millisecondsSinceEpoch);
    }
    final next = (_adhkarCounts[dhikrId] ?? 0) + 1;
    _adhkarCounts[dhikrId] = next;
    notifyListeners();
    await _prefs.setString(_kAdhkar, jsonEncode(_adhkarCounts));
    await _prefs.setString(
        _kAdhkarDay, DateTime.now().toIso8601String().substring(0, 10));
    return next;
  }

  Future<void> adhkarResetCategory(List<String> ids) async {
    for (final id in ids) {
      _adhkarCounts.remove(id);
    }
    notifyListeners();
    await _prefs.setString(_kAdhkar, jsonEncode(_adhkarCounts));
  }

  // ---------- الأذان ----------
  bool _adhanEnabled = false;
  Set<Prayer> _adhanPrayers = {
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  };
  String _muezzinId = 'adhan_2';
  int _adhanScheduled = 0;

  bool get adhanEnabled => _adhanEnabled;
  Set<Prayer> get adhanPrayers => Set.unmodifiable(_adhanPrayers);
  String get muezzinId => _muezzinId;

  /// تنبيه قبل الأذان بكام دقيقة (٠ = مقفول).
  int _preAdhanMinutes = 0;
  int get preAdhanMinutes => _preAdhanMinutes;

  // ---------- مصحف الأطفال ----------
  Set<int> _kidsMemorized = {};

  Set<int> get kidsMemorized => Set.unmodifiable(_kidsMemorized);

  bool isMemorized(int surah) => _kidsMemorized.contains(surah);

  Future<void> toggleMemorized(int surah) async {
    if (!_kidsMemorized.remove(surah)) _kidsMemorized.add(surah);
    notifyListeners();
    await _prefs.setStringList(
        _kKids, _kidsMemorized.map((e) => e.toString()).toList());
  }

  // ---------- سبحة العائلة ----------
  final Map<String, int> _family = {};

  Map<String, int> get familyCounters => Map.unmodifiable(_family);

  int get familyTotal => _family.values.fold(0, (a, b) => a + b);

  void _loadFamily() {
    final raw = _prefs.getString(_kFamily);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _family
        ..clear()
        ..addAll(map.map((k, v) => MapEntry(k, (v as num).toInt())));
    } catch (_) {}
  }

  Future<void> _saveFamily() async {
    await _prefs.setString(_kFamily, jsonEncode(_family));
    notifyListeners();
  }

  Future<void> addFamilyMember(String name) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    _family.putIfAbsent(clean, () => 0);
    await _saveFamily();
  }

  Future<void> removeFamilyMember(String name) async {
    _family.remove(name);
    await _saveFamily();
  }

  Future<void> familyTap(String name) async {
    _family[name] = (_family[name] ?? 0) + 1;
    await _saveFamily();
  }

  Future<void> resetFamily() async {
    for (final key in _family.keys.toList()) {
      _family[key] = 0;
    }
    await _saveFamily();
  }

  // ---------- الجمعة: سجل الخطب وتذكير ----------
  Set<String> _khutbahLog = {};
  int _fridayReminderMinutes = 60;

  /// أيام الجمعة اللي حضرت خطبتها (yyyy-mm-dd).
  Set<String> get khutbahLog => Set.unmodifiable(_khutbahLog);

  /// قبل خطبة الجمعة بكام دقيقة التنبيه (٠ = مقفول).
  int get fridayReminderMinutes => _fridayReminderMinutes;

  int get khutbahCount => _khutbahLog.length;

  bool attendedKhutbah(DateTime day) =>
      _khutbahLog.contains(day.toIso8601String().substring(0, 10));

  Future<void> toggleKhutbah(DateTime day) async {
    final key = day.toIso8601String().substring(0, 10);
    if (!_khutbahLog.remove(key)) _khutbahLog.add(key);
    notifyListeners();
    await _prefs.setStringList(_kKhutbahLog, _khutbahLog.toList());
  }

  Future<void> setFridayReminder(int minutes) async {
    _fridayReminderMinutes = minutes.clamp(0, 240);
    notifyListeners();
    await _prefs.setInt(_kFridayReminder, _fridayReminderMinutes);
  }

  // ---------- الفوائت والقضاء ----------
  final Map<String, int> _qada = {};
  int _qadaDone = 0;

  void _loadQada() {
    final raw = _prefs.getString(_kQada);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _qada
          ..clear()
          ..addAll(map.map((k, v) => MapEntry(k, (v as num).toInt())));
      } catch (_) {}
    }
    _qadaDone = _prefs.getInt(_kQadaDone) ?? 0;
  }

  int qadaFor(Prayer prayer) => _qada[prayer.name] ?? 0;

  int get qadaTotal => _qada.values.fold(0, (a, b) => a + b);

  int get qadaDone => _qadaDone;

  Future<void> _saveQada() async {
    await _prefs.setString(_kQada, jsonEncode(_qada));
    await _prefs.setInt(_kQadaDone, _qadaDone);
    notifyListeners();
  }

  Future<void> addQada(Prayer prayer, int delta) async {
    final next = qadaFor(prayer) + delta;
    if (next <= 0) {
      _qada.remove(prayer.name);
    } else {
      _qada[prayer.name] = next;
    }
    await _saveQada();
  }

  /// قضيت واحدة من الصلاة دي: العدد ينقص وعدّاد القضاء يزيد.
  Future<void> markQadaDone(Prayer prayer) async {
    if (qadaFor(prayer) <= 0) return;
    await addQada(prayer, -1);
    _qadaDone++;
    await _saveQada();
  }

  // ---------- تثبيت اتجاه القبلة ----------
  double? _qiblaLocked;

  /// اتجاه الموبايل وقت ما المستخدم ثبّته على السجادة (null = مش مثبّت).
  double? get qiblaLocked => _qiblaLocked;

  Future<void> setQiblaLocked(double? heading) async {
    _qiblaLocked = heading;
    notifyListeners();
    if (heading == null) {
      await _prefs.remove(_kQiblaLock);
    } else {
      await _prefs.setDouble(_kQiblaLock, heading);
    }
  }

  // ---------- مسجدي (فارق دقايق المسجد) ----------
  late String _masjidName;
  late int _masjidOffset;

  String get masjidName => _masjidName;

  /// المسجد بيأخر (+)/يقدّم (−) كام دقيقة عن حساب التطبيق.
  int get masjidOffset => _masjidOffset;

  bool get hasMasjid => _masjidName.trim().isNotEmpty || _masjidOffset != 0;

  Future<void> setMasjid({String? name, int? offset}) async {
    if (name != null) {
      _masjidName = name.trim();
      await _prefs.setString(_kMasjidName, _masjidName);
    }
    if (offset != null) {
      _masjidOffset = offset.clamp(-30, 30);
      await _prefs.setInt(_kMasjidOffset, _masjidOffset);
    }
    notifyListeners();
  }

  /// وقت إقامة الصلاة في المسجد (لو محدد).
  DateTime? masjidTimeFor(DateTime prayerTime) =>
      _masjidOffset == 0 ? null : prayerTime.add(Duration(minutes: _masjidOffset));

  // ---------- خلفية كارت الصلاة ----------
  /// خلفيات كارت الصلاة: (المعرّف، الاسم، مسار الصورة أو null).
  static const heroImages = <({String id, String name, String? asset})>[
    (id: 'haram', name: 'المسجد الحرام', asset: 'assets/images/haram.webp'),
    (id: 'mushaf', name: 'مصحف مفتوح', asset: 'assets/images/mushaf.webp'),
    (id: 'pattern', name: 'زخرفة إسلامية', asset: 'assets/images/pattern.webp'),
    (id: 'none', name: 'بدون صورة', asset: null),
  ];

  late String _heroImageId;
  String get heroImageId => _heroImageId;

  String? get heroImageAsset => heroImages
      .firstWhere((h) => h.id == _heroImageId,
          orElse: () => heroImages.first)
      .asset;

  Future<void> setHeroImage(String id) async {
    _heroImageId = id;
    notifyListeners();
    await _prefs.setString(_kHeroImage, id);
  }

  // ---------- الصامت التلقائي وقت الصلاة ----------
  late bool _silentEnabled;
  late int _silentDelay;
  late int _silentMinutes;

  bool get silentEnabled => _silentEnabled;

  /// بعد الأذان بكام دقيقة يبدأ الصمت (عشان الأذان نفسه يرن).
  int get silentDelay => _silentDelay;

  /// الصمت يفضل كام دقيقة.
  int get silentMinutes => _silentMinutes;

  Future<void> setSilentEnabled(bool value) async {
    _silentEnabled = value;
    notifyListeners();
    await _prefs.setBool(_kSilentEnabled, value);
    await applySilentMode();
  }

  Future<void> setSilentDelay(int minutes) async {
    _silentDelay = minutes.clamp(0, 30);
    notifyListeners();
    await _prefs.setInt(_kSilentDelay, _silentDelay);
    await applySilentMode();
  }

  Future<void> setSilentMinutes(int minutes) async {
    _silentMinutes = minutes.clamp(5, 60);
    notifyListeners();
    await _prefs.setInt(_kSilentMinutes, _silentMinutes);
    await applySilentMode();
  }

  /// يجدول (أو يلغي) نوافذ الصمت حسب الإعدادات والمواقيت الحالية.
  Future<int> applySilentMode() async {
    if (!SilentMode.supported) return 0;
    if (!_silentEnabled) {
      await SilentMode.cancel();
      return 0;
    }
    final windows = SilentMode.windowsFor(
      city: city,
      method: _method,
      offsets: prayerOffsets,
      delayMinutes: _silentDelay,
      durationMinutes: _silentMinutes,
      now: DateTime.now(),
    );
    return SilentMode.schedule(windows);
  }

  // ---------- ختمة القرآن ----------
  int _khatmaPagesRead = 0;
  int get khatmaPagesRead => _khatmaPagesRead;

  int _khatmaPagesPerDay = 20;
  int get khatmaPagesPerDay => _khatmaPagesPerDay;

  static const khatmaTotalPages = 604;

  Future<void> setKhatmaPagesRead(int pages) async {
    _khatmaPagesRead = pages.clamp(0, khatmaTotalPages);
    notifyListeners();
    await _prefs.setInt(_kKhatmaRead, _khatmaPagesRead);
  }

  Future<void> addKhatmaPages(int pages) => setKhatmaPagesRead(_khatmaPagesRead + pages);

  Future<void> setKhatmaPagesPerDay(int pages) async {
    _khatmaPagesPerDay = pages < 1 ? 1 : pages;
    notifyListeners();
    await _prefs.setInt(_kKhatmaPerDay, _khatmaPagesPerDay);
  }

  Future<void> resetKhatma() async {
    _khatmaPagesRead = 0;
    notifyListeners();
    await _prefs.setInt(_kKhatmaRead, 0);
  }

  /// عدد الأيام المتبقية لإتمام الختمة بالمعدل الحالي.
  int get khatmaDaysLeft {
    final left = khatmaTotalPages - _khatmaPagesRead;
    if (left <= 0) return 0;
    return (left / _khatmaPagesPerDay).ceil();
  }

  // ---------- رمضان ----------
  Map<String, Set<String>> _prayed = {};

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _loadPrayed() {
    final raw = _prefs.getString(_kPrayed);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _prayed = decoded.map(
        (day, list) => MapEntry(day, (list as List).map((e) => '$e').toSet()),
      );
    } catch (_) {
      _prayed = {};
    }
  }

  Set<String> prayedOn(DateTime day) =>
      Set.unmodifiable(_prayed[dayKey(day)] ?? const <String>{});

  bool isPrayed(DateTime day, String prayer) =>
      (_prayed[dayKey(day)] ?? const <String>{}).contains(prayer);

  Future<void> togglePrayed(DateTime day, String prayer) async {
    final key = dayKey(day);
    final set = _prayed[key] ?? <String>{};
    if (!set.remove(prayer)) set.add(prayer);
    if (set.isEmpty) {
      _prayed.remove(key);
    } else {
      _prayed[key] = set;
    }
    await _prefs.setString(
      _kPrayed,
      jsonEncode(_prayed.map((k, v) => MapEntry(k, v.toList()))),
    );
    notifyListeners();
  }

  /// عدد الأيام المتتالية اللي اتعلّمت فيها الصلوات الخمس.
  int get prayerStreak {
    var streak = 0;
    var day = DateTime.now();
    for (var i = 0; i < 400; i++) {
      final count = (_prayed[dayKey(day)] ?? const <String>{}).length;
      if (count >= 5) {
        streak++;
      } else if (i == 0) {
        // النهاردة لسه ممكن يكمل، منكسرش السلسلة
      } else {
        break;
      }
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// إحصائيات الشهر: عدد الأيام اللي اتعلّمت فيها كل صلاة.
  Map<String, int> monthCounts(DateTime month) {
    final counts = <String, int>{};
    for (final entry in _prayed.entries) {
      final parts = entry.key.split('-');
      if (parts.length != 3) continue;
      if (int.tryParse(parts[0]) != month.year) continue;
      if (int.tryParse(parts[1]) != month.month) continue;
      for (final prayer in entry.value) {
        counts[prayer] = (counts[prayer] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// عدد الأيام في الشهر اللي اتعلّمت فيها الصلوات الخمس كاملة.
  int fullDaysInMonth(DateTime month) {
    var full = 0;
    for (final entry in _prayed.entries) {
      final parts = entry.key.split('-');
      if (parts.length != 3) continue;
      if (int.tryParse(parts[0]) != month.year) continue;
      if (int.tryParse(parts[1]) != month.month) continue;
      if (entry.value.length >= 5) full++;
    }
    return full;
  }

  /// عدد الأيام في الشهر اللي فيها أي صلاة معلّمة.
  int loggedDaysInMonth(DateTime month) {
    var days = 0;
    for (final entry in _prayed.entries) {
      final parts = entry.key.split('-');
      if (parts.length != 3) continue;
      if (int.tryParse(parts[0]) != month.year) continue;
      if (int.tryParse(parts[1]) != month.month) continue;
      if (entry.value.isNotEmpty) days++;
    }
    return days;
  }

  /// عدد الصلوات المعلّمة في يوم واحد (لخريطة الشهر).
  int prayedCountOn(DateTime day) => (_prayed[dayKey(day)] ?? const <String>{}).length;

  late Set<int> _umrahDone;
  Set<int> get umrahDone => Set.unmodifiable(_umrahDone);

  Future<void> toggleUmrahStep(int index) async {
    if (!_umrahDone.remove(index)) _umrahDone.add(index);
    await _prefs.setStringList(
      _kUmrahDone,
      _umrahDone.map((e) => e.toString()).toList(),
    );
    notifyListeners();
  }

  Future<void> resetUmrahSteps() async {
    _umrahDone = <int>{};
    await _prefs.setStringList(_kUmrahDone, const []);
    notifyListeners();
  }

  int _imsakOffset = 10;
  int get imsakOffset => _imsakOffset;

  Future<void> setImsakOffset(int minutes) async {
    _imsakOffset = minutes.clamp(0, 60);
    notifyListeners();
    await _prefs.setInt(_kImsakOffset, _imsakOffset);
  }

  bool _fajrAlarm = false;
  bool get fajrAlarm => _fajrAlarm;

  Future<void> setFajrAlarm(bool value) async {
    _fajrAlarm = value;
    notifyListeners();
    await _prefs.setBool(_kFajrAlarm, value);
  }

  bool _adhkarReminder = false;
  bool get adhkarReminder => _adhkarReminder;

  int _adhkarMorning = 390; // ٦:٣٠ ص
  int get adhkarMorning => _adhkarMorning;

  int _adhkarEvening = 1110; // ٦:٣٠ م
  int get adhkarEvening => _adhkarEvening;

  Future<void> setAdhkarReminder(bool value) async {
    _adhkarReminder = value;
    notifyListeners();
    await _prefs.setBool(_kAdhkarReminder, value);
  }

  Future<void> setAdhkarMorning(int minutes) async {
    _adhkarMorning = minutes;
    notifyListeners();
    await _prefs.setInt(_kAdhkarMorning, minutes);
  }

  Future<void> setAdhkarEvening(int minutes) async {
    _adhkarEvening = minutes;
    notifyListeners();
    await _prefs.setInt(_kAdhkarEvening, minutes);
  }

  bool _sleepReminder = false;
  bool get sleepReminder => _sleepReminder;

  int _sleepMinutes = 1320; // ١٠:٠٠ م
  int get sleepMinutes => _sleepMinutes;

  bool _afterPrayerReminder = false;
  bool get afterPrayerReminder => _afterPrayerReminder;

  Future<void> setSleepReminder(bool value) async {
    _sleepReminder = value;
    notifyListeners();
    await _prefs.setBool(_kSleepReminder, value);
  }

  Future<void> setSleepMinutes(int minutes) async {
    _sleepMinutes = minutes;
    notifyListeners();
    await _prefs.setInt(_kSleepMinutes, minutes);
  }

  Future<void> setAfterPrayerReminder(bool value) async {
    _afterPrayerReminder = value;
    notifyListeners();
    await _prefs.setBool(_kAfterPrayerReminder, value);
  }

  Future<void> setPreAdhanMinutes(int minutes) async {
    _preAdhanMinutes = minutes < 0 ? 0 : minutes;
    notifyListeners();
    await _prefs.setInt(_kPreAdhan, _preAdhanMinutes);
  }

  /// مؤذن كل صلاة على حدة (لو مفيش، بيستخدم المؤذن العام).
  Map<Prayer, String> _prayerMuezzins = const {};
  Map<Prayer, String> get prayerMuezzins => _prayerMuezzins;

  String muezzinFor(Prayer prayer) => _prayerMuezzins[prayer] ?? _muezzinId;

  Future<void> setPrayerMuezzin(Prayer prayer, String muezzinId) async {
    _prayerMuezzins = {..._prayerMuezzins, prayer: muezzinId};
    notifyListeners();
    await _prefs.setString(
      _kPrayerMuezzins,
      jsonEncode({for (final e in _prayerMuezzins.entries) e.key.name: e.value}),
    );
  }

  Future<void> clearPrayerMuezzins() async {
    _prayerMuezzins = const {};
    notifyListeners();
    await _prefs.remove(_kPrayerMuezzins);
  }
  int get adhanScheduledCount => _adhanScheduled;

  void _loadAdhanAndWird() {
    _adhanEnabled = _prefs.getBool(_kAdhanEnabled) ?? false;
    final list = _prefs.getStringList(_kAdhanPrayers);
    if (list != null && list.isNotEmpty) {
      _adhanPrayers = list
          .map((e) => Prayer.values.firstWhere((p) => p.name == e,
              orElse: () => Prayer.fajr))
          .toSet();
    }
    _muezzinId = _prefs.getString(_kMuezzin) ?? 'adhan_2';
    _preAdhanMinutes = _prefs.getInt(_kPreAdhan) ?? 0;
    _khatmaPagesRead = _prefs.getInt(_kKhatmaRead) ?? 0;
    _khatmaPagesPerDay = _prefs.getInt(_kKhatmaPerDay) ?? 20;
    _imsakOffset = _prefs.getInt(_kImsakOffset) ?? 10;
    _fajrAlarm = _prefs.getBool(_kFajrAlarm) ?? false;
    _adhkarReminder = _prefs.getBool(_kAdhkarReminder) ?? false;
    _adhkarMorning = _prefs.getInt(_kAdhkarMorning) ?? 390;
    _adhkarEvening = _prefs.getInt(_kAdhkarEvening) ?? 1110;
    _sleepReminder = _prefs.getBool(_kSleepReminder) ?? false;
    _sleepMinutes = _prefs.getInt(_kSleepMinutes) ?? 1320;
    _afterPrayerReminder = _prefs.getBool(_kAfterPrayerReminder) ?? false;
    final prayerMuezzins = _prefs.getString(_kPrayerMuezzins);
    if (prayerMuezzins != null) {
      try {
        final raw = jsonDecode(prayerMuezzins) as Map<String, dynamic>;
        _prayerMuezzins = {
          for (final e in raw.entries)
            Prayer.values.firstWhere((p) => p.name == e.key): e.value as String,
        };
      } catch (_) {
        _prayerMuezzins = const {};
      }
    }
    _adhanScheduled = _prefs.getInt(_kAdhanScheduled) ?? 0;
    _wirdTarget = _prefs.getInt(_kWirdTarget) ?? 20;
    _wirdStreak = _prefs.getInt(_kWirdStreak) ?? 0;
    _loadWirdHistory();
    _khutbahLog = (_prefs.getStringList(_kKhutbahLog) ?? const []).toSet();
    _loadFamily();
    _kidsMemorized = (_prefs.getStringList(_kKids) ?? const [])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    _fridayReminderMinutes = _prefs.getInt(_kFridayReminder) ?? 60;
    final savedDay = _prefs.getString(_kWirdDay);
    _todayWirdAyahs =
        savedDay == _todayKey() ? (_prefs.getInt(_kWirdAyahs) ?? 0) : 0;
  }

  static String _todayKey() =>
      DateTime.now().toIso8601String().substring(0, 10);

  Future<void> setAdhanEnabled(bool value) async {
    _adhanEnabled = value;
    notifyListeners();
    await _prefs.setBool(_kAdhanEnabled, value);
  }

  Future<void> setAdhanPrayer(Prayer prayer, bool enabled) async {
    if (enabled) {
      _adhanPrayers.add(prayer);
    } else {
      _adhanPrayers.remove(prayer);
    }
    notifyListeners();
    await _prefs.setStringList(
        _kAdhanPrayers, _adhanPrayers.map((p) => p.name).toList());
  }

  Future<void> setMuezzin(String id) async {
    _muezzinId = id;
    notifyListeners();
    await _prefs.setString(_kMuezzin, id);
  }

  Future<void> setAdhanScheduledCount(int count) async {
    _adhanScheduled = count;
    notifyListeners();
    await _prefs.setInt(_kAdhanScheduled, count);
  }

  // ---------- الورد اليومي ----------
  int _wirdTarget = 20;
  int _todayWirdAyahs = 0;
  int _wirdStreak = 0;

  /// آخر ٦٠ يوم: تاريخ → عدد الآيات المقروءة.
  final Map<String, int> _wirdHistory = {};

  Map<String, int> get wirdHistory => Map.unmodifiable(_wirdHistory);

  void _loadWirdHistory() {
    final raw = _prefs.getString(_kWirdHistory);
    if (raw == null) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _wirdHistory
        ..clear()
        ..addAll(map.map((k, v) => MapEntry(k, (v as num).toInt())));
    } catch (_) {}
  }

  Future<void> _saveWirdHistory() async {
    if (_wirdHistory.length > 60) {
      final keys = _wirdHistory.keys.toList()..sort();
      for (final k in keys.take(_wirdHistory.length - 60)) {
        _wirdHistory.remove(k);
      }
    }
    await _prefs.setString(_kWirdHistory, jsonEncode(_wirdHistory));
  }

  /// آيات يوم معيّن من السجل.
  int wirdAyahsOn(DateTime day) {
    final key = day.toIso8601String().substring(0, 10);
    if (key == _todayKey()) return _todayWirdAyahs;
    return _wirdHistory[key] ?? 0;
  }

  int get wirdTarget => _wirdTarget;
  int get todayWirdAyahs => _todayWirdAyahs;
  int get wirdStreak => _wirdStreak;

  Future<void> setWirdTarget(int target) async {
    _wirdTarget = target < 1 ? 1 : target;
    notifyListeners();
    await _prefs.setInt(_kWirdTarget, _wirdTarget);
  }

  /// يضيف آيات مقروءة لورد اليوم ويحدّث سلسلة الأيام.
  Future<void> addWirdAyahs(int ayahs) async {
    if (ayahs <= 0) return;
    final today = _todayKey();
    if (_prefs.getString(_kWirdDay) != today) {
      _todayWirdAyahs = 0;
      await _prefs.setString(_kWirdDay, today);
    }
    final before = _todayWirdAyahs;
    _todayWirdAyahs = before + ayahs;
    await _prefs.setInt(_kWirdAyahs, _todayWirdAyahs);
    _wirdHistory[today] = _todayWirdAyahs;
    await _saveWirdHistory();
    if (before < _wirdTarget && _todayWirdAyahs >= _wirdTarget) {
      final yesterday = DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10);
      final last = _prefs.getString(_kWirdLastDay);
      _wirdStreak = last == yesterday ? _wirdStreak + 1 : 1;
      await _prefs.setInt(_kWirdStreak, _wirdStreak);
      await _prefs.setString(_kWirdLastDay, today);
    }
    notifyListeners();
  }
}
