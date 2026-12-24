import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/prayer_times.dart';

/// نافذة صمت: الموبايل يسكت من [start] لحد [end].
class SilentWindow {
  const SilentWindow(this.start, this.end);

  final DateTime start;
  final DateTime end;

  @override
  String toString() => '${start.toIso8601String()} → ${end.toIso8601String()}';
}

/// الصامت التلقائي وقت الصلاة (أندرويد فقط).
///
/// التطبيق بيحسب نوافذ الصمت من مواقيت الصلاة ويسلّمها للنظام، والنظام بيسكّت
/// الموبايل في معادها ويفكّه لوحده. محتاج إذن «الوصول إلى وضع عدم الإزعاج»
/// (Do Not Disturb access) اللي المستخدم بيديه مرة واحدة من إعدادات الموبايل.
class SilentMode {
  static const _channel = MethodChannel('com.sakinah.quran/silent');

  static bool get supported => !kIsWeb && Platform.isAndroid;

  /// هل إذن عدم الإزعاج ممنوح؟
  static Future<bool> hasAccess() async {
    if (!supported) return false;
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('status');
      return res?['granted'] == true;
    } catch (e) {
      debugPrint('silent status failed: $e');
      return false;
    }
  }

  /// عدد النوافذ المجدولة حاليًا.
  static Future<int> scheduledWindows() async {
    if (!supported) return 0;
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('status');
      final n = res?['windows'];
      return n is int ? n : 0;
    } catch (e) {
      debugPrint('silent status failed: $e');
      return 0;
    }
  }

  /// يفتح شاشة إذن عدم الإزعاج في إعدادات النظام.
  static Future<void> openAccessSettings() async {
    if (!supported) return;
    try {
      await _channel.invokeMethod('requestAccess');
    } catch (e) {
      debugPrint('silent requestAccess failed: $e');
    }
  }

  /// يجدول النوافذ ويرجّع عدد المنبهات اللي اتظبطت.
  static Future<int> schedule(List<SilentWindow> windows) async {
    if (!supported) return 0;
    try {
      final n = await _channel.invokeMethod<int>('schedule', {
        'windows': [
          for (final w in windows)
            [w.start.millisecondsSinceEpoch, w.end.millisecondsSinceEpoch],
        ],
      });
      return n ?? 0;
    } catch (e) {
      debugPrint('silent schedule failed: $e');
      return 0;
    }
  }

  static Future<void> cancel() async {
    if (!supported) return;
    try {
      await _channel.invokeMethod('cancel');
    } catch (e) {
      debugPrint('silent cancel failed: $e');
    }
  }

  /// يسكّت دلوقتي ويفك لوحده بعد [minutes] دقيقة (للتجربة).
  static Future<void> silenceNow(int minutes) async {
    if (!supported) return;
    try {
      await _channel.invokeMethod('silenceNow', {'minutes': minutes});
    } catch (e) {
      debugPrint('silent silenceNow failed: $e');
    }
  }

  /// نوافذ الصمت للـ[days] يوم القادمة.
  ///
  /// كل نافذة بتبدأ بعد [delayMinutes] من الأذان (عشان الأذان نفسه يرن) وتفضل
  /// [durationMinutes].
  static List<SilentWindow> windowsFor({
    required City city,
    required CalcMethod method,
    required int delayMinutes,
    required int durationMinutes,
    required DateTime now,
    Map<Prayer, int> offsets = const {},
    int days = 10,
    Set<Prayer> prayers = const {
      Prayer.fajr,
      Prayer.dhuhr,
      Prayer.asr,
      Prayer.maghrib,
      Prayer.isha,
    },
  }) {
    final windows = <SilentWindow>[];
    for (var day = 0; day < days; day++) {
      final date = now.add(Duration(days: day));
      final times = PrayerTimes.compute(
        date: date,
        city: city,
        method: method,
        offsets: offsets,
      );
      for (final prayer in prayers) {
        final at = times.times[prayer];
        if (at == null) continue;
        final start = at.add(Duration(minutes: delayMinutes));
        final end = start.add(Duration(minutes: durationMinutes));
        if (end.isBefore(now)) continue;
        windows.add(SilentWindow(start, end));
      }
    }
    return windows;
  }
}
