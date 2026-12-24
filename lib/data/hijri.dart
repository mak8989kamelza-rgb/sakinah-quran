/// تحويل التاريخ الميلادي إلى هجري (تقويم أم القرى التقريبي/الحساب الكويتي).
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static const months = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  String get monthName => months[(month - 1).clamp(0, 11)];

  String format() => '$day $monthName $year هـ';

  /// الخوارزمية الكويتية (دقة ±يوم في بعض الشهور).
  factory HijriDate.fromGregorian(DateTime date) {
    var day = date.day;
    var month = date.month;
    var year = date.year;

    var m = month;
    var y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    var jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524;

    final l0 = jd - 1948440 + 10632;
    final n = ((l0 - 1) / 10631).floor();
    var l = l0 - 10631 * n + 354;
    final j = (((10985 - l) / 5316).floor()) * ((50 * l) / 17719).floor() +
        ((l / 5670).floor()) * ((43 * l) / 15238).floor();
    l = l -
        ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() -
        ((j / 16).floor()) * ((15238 * j) / 43).floor() +
        29;
    final hMonth = ((24 * l) / 709).floor();
    final hDay = l - ((709 * hMonth) / 24).floor();
    final hYear = 30 * n + j - 30;

    return HijriDate(hYear, hMonth, hDay);
  }
}
