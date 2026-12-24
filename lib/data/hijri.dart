import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';

/// تحويل التاريخ الميلادي إلى هجري بتقويم أم القرى (جدول معتمد، دقة يوم بيوم).
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  /// يُستدعى مرة واحدة عند بدء التطبيق.
  static void init() {
    HijriCalendar.language = 'ar';
  }

  factory HijriDate.fromGregorian(DateTime date) {
    final h = HijriCalendar.fromDate(date);
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  static const _months = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى',
    'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];

  static String monthNameOf(int month) =>
      _months[(month - 1).clamp(0, 11)];

  String get monthName => monthNameOf(month);

  /// «١٤ رجب ١٤٤٨ هـ» بأرقام عربية.
  String format({bool withSuffix = true}) {
    const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String ar(int n) => n
        .toString()
        .split('')
        .map((c) => eastern[int.tryParse(c) ?? 0])
        .join();
    return '${ar(day)} $monthName ${ar(year)}${withSuffix ? ' هـ' : ''}';
  }
}
