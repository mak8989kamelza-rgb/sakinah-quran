import 'dart:math' as math;

import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// حساب مواقيت الصلاة على الجهاز بدون إنترنت
/// (خوارزمية PrayTimes المعتمدة على موقع الشمس، نسخة مبسّطة).
enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerLabel on Prayer {
  String get label => switch (this) {
        Prayer.fajr => 'الفجر',
        Prayer.sunrise => 'الشروق',
        Prayer.dhuhr => 'الظهر',
        Prayer.asr => 'العصر',
        Prayer.maghrib => 'المغرب',
        Prayer.isha => 'العشاء',
      };
}

enum CalcMethod { egyptian, mwl, ummAlQura, karachi }

/// الطريقة الافتراضية حسب بلد المدينة (تلقائي)، والمستخدم يقدر يغيّرها يدوي.
CalcMethod defaultMethodForCity(City city) {
  switch (city.timeZone) {
    case 'Africa/Cairo':
      return CalcMethod.egyptian; // الهيئة المصرية العامة للمساحة
    case 'Asia/Riyadh':
      return CalcMethod.ummAlQura;
    default:
      return CalcMethod.mwl;
  }
}

extension CalcMethodLabel on CalcMethod {
  String get label => switch (this) {
        CalcMethod.egyptian => 'الهيئة المصرية العامة للمساحة',
        CalcMethod.mwl => 'رابطة العالم الإسلامي',
        CalcMethod.ummAlQura => 'أم القرى (مكة)',
        CalcMethod.karachi => 'جامعة العلوم الإسلامية (كراتشي)',
      };

  double get fajrAngle => switch (this) {
        CalcMethod.egyptian => 19.5,
        CalcMethod.mwl => 18.0,
        CalcMethod.ummAlQura => 18.5,
        CalcMethod.karachi => 18.0,
      };

  double get ishaAngle => switch (this) {
        CalcMethod.egyptian => 17.5,
        CalcMethod.mwl => 17.0,
        CalcMethod.ummAlQura => 0, // ٩٠ دقيقة بعد المغرب
        CalcMethod.karachi => 18.0,
      };
}

class City {
  const City({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.timeZone,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;

  /// المنطقة الزمنية IANA للمدينة · بتتعامل مع التوقيت الصيفي تلقائيًا.
  final String timeZone;
}

class Cities {
  static const all = <City>[
    // محافظات مصر — سوهاج هي الافتراضي
    City(id: 'sohag', name: 'سوهاج', lat: 26.5591, lng: 31.6957, timeZone: 'Africa/Cairo'),
    City(id: 'cairo', name: 'القاهرة', lat: 30.0444, lng: 31.2357, timeZone: 'Africa/Cairo'),
    City(id: 'giza', name: 'الجيزة', lat: 30.0131, lng: 31.2089, timeZone: 'Africa/Cairo'),
    City(id: 'alex', name: 'الإسكندرية', lat: 31.2001, lng: 29.9187, timeZone: 'Africa/Cairo'),
    City(id: 'qalyubia', name: 'القليوبية · بنها', lat: 30.4667, lng: 31.1833, timeZone: 'Africa/Cairo'),
    City(id: 'sharqia', name: 'الشرقية · الزقازيق', lat: 30.5877, lng: 31.502, timeZone: 'Africa/Cairo'),
    City(id: 'dakahlia', name: 'الدقهلية · المنصورة', lat: 31.0409, lng: 31.3785, timeZone: 'Africa/Cairo'),
    City(id: 'gharbia', name: 'الغربية · طنطا', lat: 30.7865, lng: 31.0004, timeZone: 'Africa/Cairo'),
    City(id: 'menoufia', name: 'المنوفية · شبين الكوم', lat: 30.5503, lng: 31.009, timeZone: 'Africa/Cairo'),
    City(id: 'kafrelsheikh', name: 'كفر الشيخ', lat: 31.1107, lng: 30.9388, timeZone: 'Africa/Cairo'),
    City(id: 'beheira', name: 'البحيرة · دمنهور', lat: 31.0341, lng: 30.4682, timeZone: 'Africa/Cairo'),
    City(id: 'damietta', name: 'دمياط', lat: 31.4165, lng: 31.8133, timeZone: 'Africa/Cairo'),
    City(id: 'portsaid', name: 'بورسعيد', lat: 31.2653, lng: 32.3019, timeZone: 'Africa/Cairo'),
    City(id: 'ismailia', name: 'الإسماعيلية', lat: 30.5965, lng: 32.2715, timeZone: 'Africa/Cairo'),
    City(id: 'suez', name: 'السويس', lat: 29.9668, lng: 32.5498, timeZone: 'Africa/Cairo'),
    City(id: 'northsinai', name: 'شمال سيناء · العريش', lat: 31.1316, lng: 33.7984, timeZone: 'Africa/Cairo'),
    City(id: 'southsinai', name: 'جنوب سيناء · الطور', lat: 28.241, lng: 33.6222, timeZone: 'Africa/Cairo'),
    City(id: 'benisuef', name: 'بني سويف', lat: 29.0661, lng: 31.0994, timeZone: 'Africa/Cairo'),
    City(id: 'fayoum', name: 'الفيوم', lat: 29.3084, lng: 30.8428, timeZone: 'Africa/Cairo'),
    City(id: 'minya', name: 'المنيا', lat: 28.1099, lng: 30.7503, timeZone: 'Africa/Cairo'),
    City(id: 'asyut', name: 'أسيوط', lat: 27.1809, lng: 31.1837, timeZone: 'Africa/Cairo'),
    City(id: 'qena', name: 'قنا', lat: 26.1551, lng: 32.716, timeZone: 'Africa/Cairo'),
    City(id: 'luxor', name: 'الأقصر', lat: 25.6872, lng: 32.6396, timeZone: 'Africa/Cairo'),
    City(id: 'aswan', name: 'أسوان', lat: 24.0889, lng: 32.8998, timeZone: 'Africa/Cairo'),
    City(id: 'redsea', name: 'البحر الأحمر · الغردقة', lat: 27.2579, lng: 33.8116, timeZone: 'Africa/Cairo'),
    City(id: 'newvalley', name: 'الوادي الجديد · الخارجة', lat: 25.4514, lng: 30.5464, timeZone: 'Africa/Cairo'),
    City(id: 'matrouh', name: 'مطروح · مرسى مطروح', lat: 31.3543, lng: 27.2373, timeZone: 'Africa/Cairo'),
    // مدن كبيرة
    City(id: 'sharm', name: 'شرم الشيخ', lat: 27.9158, lng: 34.33, timeZone: 'Africa/Cairo'),
    City(id: 'october', name: '٦ أكتوبر', lat: 29.9285, lng: 30.9188, timeZone: 'Africa/Cairo'),
    City(id: 'sheikhzayed', name: 'الشيخ زايد', lat: 30.0125, lng: 30.9737, timeZone: 'Africa/Cairo'),
    City(id: 'mahalla', name: 'المحلة الكبرى', lat: 30.9706, lng: 31.1667, timeZone: 'Africa/Cairo'),
    City(id: '10thramadan', name: 'العاشر من رمضان', lat: 30.296, lng: 31.746, timeZone: 'Africa/Cairo'),
    City(id: 'newcairo', name: 'القاهرة الجديدة', lat: 30.0086, lng: 31.4913, timeZone: 'Africa/Cairo'),
    City(id: 'makkah', name: 'مكة المكرمة', lat: 21.3891, lng: 39.8579, timeZone: 'Asia/Riyadh'),
    City(id: 'madinah', name: 'المدينة المنورة', lat: 24.5247, lng: 39.5692, timeZone: 'Asia/Riyadh'),
    City(id: 'riyadh', name: 'الرياض', lat: 24.7136, lng: 46.6753, timeZone: 'Asia/Riyadh'),
    City(id: 'jeddah', name: 'جدة', lat: 21.4858, lng: 39.1925, timeZone: 'Asia/Riyadh'),
    City(id: 'dubai', name: 'دبي', lat: 25.2048, lng: 55.2708, timeZone: 'Asia/Dubai'),
    City(id: 'doha', name: 'الدوحة', lat: 25.2854, lng: 51.531, timeZone: 'Asia/Qatar'),
    City(id: 'kuwait', name: 'الكويت', lat: 29.3759, lng: 47.9774, timeZone: 'Asia/Kuwait'),
    City(id: 'amman', name: 'عمّان', lat: 31.9539, lng: 35.9106, timeZone: 'Asia/Amman'),
    City(id: 'beirut', name: 'بيروت', lat: 33.8938, lng: 35.5018, timeZone: 'Asia/Beirut'),
    City(id: 'baghdad', name: 'بغداد', lat: 33.3152, lng: 44.3661, timeZone: 'Asia/Baghdad'),
    City(id: 'khartoum', name: 'الخرطوم', lat: 15.5007, lng: 32.5599, timeZone: 'Africa/Khartoum'),
    City(id: 'tunis', name: 'تونس', lat: 36.8065, lng: 10.1815, timeZone: 'Africa/Tunis'),
    City(id: 'algiers', name: 'الجزائر', lat: 36.7538, lng: 3.0588, timeZone: 'Africa/Algiers'),
    City(id: 'rabat', name: 'الرباط', lat: 34.0209, lng: -6.8416, timeZone: 'Africa/Casablanca'),
    City(id: 'istanbul', name: 'إستانبول', lat: 41.0082, lng: 28.9784, timeZone: 'Europe/Istanbul'),
    City(id: 'london', name: 'لندن', lat: 51.5074, lng: -0.1278, timeZone: 'Europe/London'),
    City(id: 'paris', name: 'باريس', lat: 48.8566, lng: 2.3522, timeZone: 'Europe/Paris'),
    City(id: 'berlin', name: 'برلين', lat: 52.52, lng: 13.405, timeZone: 'Europe/Berlin'),
    City(id: 'newyork', name: 'نيويورك', lat: 40.7128, lng: -74.006, timeZone: 'America/New_York'),
    City(id: 'toronto', name: 'تورونتو', lat: 43.6532, lng: -79.3832, timeZone: 'America/Toronto'),
  ];

  static City byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => all.first);

  static String _normalize(String input) {
    var t = input.trim();
    t = t.replaceAll(RegExp('[\u064B-\u0652\u0670]'), '');
    t = t.replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا');
    t = t.replaceAll('ى', 'ي').replaceAll('ة', 'ه');
    t = t.replaceAll('ـ', '');
    return t;
  }

  static List<City> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return all;
    return all
        .where((c) => _normalize(c.name).contains(q))
        .toList();
  }

  /// المدينة الافتراضية أول ما التطبيق يفتح.
  static const defaultCityId = 'sohag';
}

class PrayerTimes {
  PrayerTimes._(this.times, [this.offsets = const {}]);

  /// المواقيت كـ UTC؛ للعرض أضف توقيت المدينة.
  final Map<Prayer, DateTime> times;

  /// تصحيحات بالدقائق مطابقة لمصدر خارجي (موضع → عدد الدقائق).
  final Map<Prayer, int> offsets;

  static const _deg = math.pi / 180.0;

  static double _sin(double d) => math.sin(d * _deg);
  static double _cos(double d) => math.cos(d * _deg);
  static double _tan(double d) => math.tan(d * _deg);
  static double _arcsin(double x) => math.asin(x) / _deg;
  static double _arccos(double x) => math.acos(x) / _deg;
  static double _arctan2(double y, double x) => math.atan2(y, x) / _deg;
  static double _arccot(double x) => math.atan(1 / x) / _deg;
  static double _fixAngle(double a) => _fix(a, 360);
  static double _fixHour(double a) => _fix(a, 24);

  static double _fix(double a, double b) {
    final r = a - b * (a / b).floorToDouble();
    return r < 0 ? r + b : r;
  }

  static double _julian(int year, int month, int day) {
    var y = year, m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floorToDouble();
    final b = 2 - a + (a / 4).floorToDouble();
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  static double _sunDeclination(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g));
    final e = 23.439 - 0.00000036 * d;
    return _arcsin(_sin(e) * _sin(l));
  }

  static double _equationOfTime(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g));
    final e = 23.439 - 0.00000036 * d;
    var ra = _arctan2(_cos(e) * _sin(l), _cos(l)) / 15;
    ra = _fixHour(ra);
    return q / 15 - ra;
  }

  /// يحسب مواقيت يوم كامل لمدينة وطريقة حساب.
  factory PrayerTimes.compute({
    required DateTime date,
    required City city,
    required CalcMethod method,
    Map<Prayer, int> offsets = const {},
  }) {
    final jd = _julian(date.year, date.month, date.day) - city.lng / (15 * 24);

    double midDay(double guess) {
      final eqt = _equationOfTime(jd + guess / 24);
      return _fixHour(12 - eqt);
    }

    double sunAngleTime(double angle, double guess, {required bool ccw}) {
      final decl = _sunDeclination(jd + guess / 24);
      final noon = midDay(guess);
      final numerator = -_sin(angle) - _sin(decl) * _sin(city.lat);
      final denominator = _cos(decl) * _cos(city.lat);
      final ratio = (numerator / denominator).clamp(-1.0, 1.0);
      final t = _arccos(ratio) / 15;
      return noon + (ccw ? -t : t);
    }

    double asrTime(double guess) {
      final decl = _sunDeclination(jd + guess / 24);
      final angle = -_arccot(1 + _tan((city.lat - decl).abs()));
      return sunAngleTime(angle, guess, ccw: false);
    }

    // تخمين ابتدائي ثم تكرار مرتين لدقة أعلى.
    var fajr = sunAngleTime(method.fajrAngle, 5, ccw: true);
    var sunrise = sunAngleTime(0.833, 6, ccw: true);
    var dhuhr = midDay(12);
    var asr = asrTime(13);
    var maghrib = sunAngleTime(0.833, 18, ccw: false);
    var isha = method == CalcMethod.ummAlQura
        ? maghrib + 1.5
        : sunAngleTime(method.ishaAngle, 18, ccw: false);

    for (var i = 0; i < 2; i++) {
      fajr = sunAngleTime(method.fajrAngle, fajr, ccw: true);
      sunrise = sunAngleTime(0.833, sunrise, ccw: true);
      dhuhr = midDay(dhuhr);
      asr = asrTime(asr);
      maghrib = sunAngleTime(0.833, maghrib, ccw: false);
      isha = method == CalcMethod.ummAlQura
          ? maghrib + 1.5
          : sunAngleTime(method.ishaAngle, isha, ccw: false);
    }

    // تحويل الساعات المحلية الوسطية إلى لحظات UTC.
    final base = DateTime.utc(date.year, date.month, date.day);
    DateTime toUtc(double hours) {
      final utcHours = hours - city.lng / 15;
      return base.add(Duration(seconds: (utcHours * 3600).round()));
    }

    DateTime shift(Prayer p, DateTime at) {
      final extra = offsets[p] ?? 0;
      return extra == 0 ? at : at.add(Duration(minutes: extra));
    }

    return PrayerTimes._({
      Prayer.fajr: shift(Prayer.fajr, toUtc(fajr)),
      Prayer.sunrise: shift(Prayer.sunrise, toUtc(sunrise)),
      Prayer.dhuhr: shift(Prayer.dhuhr, toUtc(dhuhr)),
      Prayer.asr: shift(Prayer.asr, toUtc(asr)),
      Prayer.maghrib: shift(Prayer.maghrib, toUtc(maghrib)),
      Prayer.isha: shift(Prayer.isha, toUtc(isha)),
    }, offsets);
  }

  /// وقت الصلاة بتوقيت المدينة (ساعة الحائط) مع مراعاة التوقيت الصيفي.
  DateTime local(Prayer p, City city) => inCity(times[p]!, city);

  /// تحويل لحظة UTC إلى ساعة الحائط في المدينة.
  static DateTime inCity(DateTime instant, City city) {
    _ensureTz();
    final location = tz.getLocation(city.timeZone);
    return tz.TZDateTime.from(instant, location);
  }

  static bool _tzReady = false;

  static void _ensureTz() {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    _tzReady = true;
  }

  /// الصلاة القادمة بالنسبة للحظة [now]، مع اسم اليوم إن كانت غدًا.
  ({Prayer prayer, DateTime at}) nextPrayer(DateTime now, City city) {
    final ordered = [Prayer.fajr, Prayer.dhuhr, Prayer.asr, Prayer.maghrib, Prayer.isha];
    for (final p in ordered) {
      final at = times[p]!;
      if (at.isAfter(now)) return (prayer: p, at: at);
    }
    // لا شيء متبقٍ اليوم: فجر الغد.
    final tomorrow = PrayerTimes.compute(
      date: DateTime.utc(now.year, now.month, now.day).add(const Duration(days: 1)),
      city: city,
      method: CalcMethod.egyptian,
      offsets: offsets,
    );
    return (prayer: Prayer.fajr, at: tomorrow.times[Prayer.fajr]!);
  }

  static String formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour < 12 ? 'ص' : 'م';
    return '$h:$m $suffix';
  }
}
