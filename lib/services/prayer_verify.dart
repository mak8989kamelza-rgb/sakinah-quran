import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/prayer_times.dart';

/// نتيجة التحقق من مصدر خارجي للمواقيت.
class PrayerVerification {
  const PrayerVerification({
    required this.offsets,
    required this.maxDiff,
    required this.at,
    required this.cityId,
    required this.method,
  });

  /// تصحيحات بالدقائق لكل صلاة (فارغة يعني المواقيت مطابقة).
  final Map<Prayer, int> offsets;

  /// أكبر فرق بالدقائق قبل التصحيح.
  final int maxDiff;

  final DateTime at;
  final String cityId;
  final CalcMethod method;

  bool get isMatched => offsets.isEmpty;

  Map<String, dynamic> toJson() => {
        'offsets': {for (final e in offsets.entries) e.key.name: e.value},
        'maxDiff': maxDiff,
        'at': at.toIso8601String(),
        'cityId': cityId,
        'method': method.name,
      };

  static PrayerVerification? fromJson(Map<String, dynamic> json) {
    try {
      final raw = (json['offsets'] as Map?) ?? const {};
      final offsets = <Prayer, int>{};
      for (final e in raw.entries) {
        final prayer = Prayer.values.firstWhere((p) => p.name == e.key);
        offsets[prayer] = (e.value as num).toInt();
      }
      return PrayerVerification(
        offsets: offsets,
        maxDiff: (json['maxDiff'] as num?)?.toInt() ?? 0,
        at: DateTime.tryParse(json['at'] as String? ?? '') ?? DateTime.now(),
        cityId: json['cityId'] as String? ?? '',
        method: CalcMethod.values.firstWhere(
          (m) => m.name == json['method'],
          orElse: () => CalcMethod.egyptian,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}

/// التحقق من المواقيت مقابل خدمة مواقيت تحسب بطريقة الهيئة المصرية العامة للمساحة.
///
/// الهيئة نفسها مفيهاش واجهة برمجية عامة، فالتحقق بيتم مقابل حساب مستقل
/// بنفس طريقة الهيئة (زوايا ١٩.٥° للفجر و١٧.٥° للعشاء).
/// الفرق أقل من دقيقتين بيتعامل كاختلاف تقريب ومش بيتصحح.
class PrayerVerifyService {
  static const sourceLabel = 'حساب بطريقة الهيئة المصرية العامة للمساحة';
  static const _minMeaningfulDiff = 2;

  static int _methodId(CalcMethod method) => switch (method) {
        CalcMethod.egyptian => 5,
        CalcMethod.mwl => 3,
        CalcMethod.ummAlQura => 4,
        CalcMethod.karachi => 1,
      };

  static Future<PrayerVerification?> check({
    required City city,
    required CalcMethod method,
    required DateTime date,
    http.Client? client,
  }) async {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final uri = Uri.parse(
      'https://api.aladhan.com/v1/timings/$day-$month-${date.year}'
      '?latitude=${city.lat}&longitude=${city.lng}'
      '&method=${_methodId(method)}&timezonestring=${city.timeZone}',
    );

    try {
      final http.Response res;
      if (client != null) {
        res = await client.get(uri).timeout(const Duration(seconds: 8));
      } else {
        res = await http.get(uri).timeout(const Duration(seconds: 8));
      }
      if (res.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      final timings = body['data']?['timings'] as Map<String, dynamic>?;
      if (timings == null) return null;

      final ours = PrayerTimes.compute(date: date, city: city, method: method);
      const keys = {
        'Fajr': Prayer.fajr,
        'Dhuhr': Prayer.dhuhr,
        'Asr': Prayer.asr,
        'Maghrib': Prayer.maghrib,
        'Isha': Prayer.isha,
      };

      final offsets = <Prayer, int>{};
      var maxDiff = 0;
      for (final entry in keys.entries) {
        final raw = timings[entry.key];
        if (raw is! String) continue;
        final parts = raw.split(':');
        if (parts.length < 2) continue;
        final reference = int.parse(parts[0]) * 60 + int.parse(parts[1]);
        final local = ours.local(entry.value, city);
        final mine = local.hour * 60 + local.minute;
        final diff = reference - mine;
        if (diff.abs() > maxDiff) maxDiff = diff.abs();
        if (diff.abs() >= _minMeaningfulDiff) offsets[entry.value] = diff;
      }

      return PrayerVerification(
        offsets: offsets,
        maxDiff: maxDiff,
        at: DateTime.now(),
        cityId: city.id,
        method: method,
      );
    } catch (_) {
      return null;
    }
  }
}
