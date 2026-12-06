import 'persian_numbers.dart';

class JalaliDate implements Comparable<JalaliDate> {
  final int year;
  final int month;
  final int day;

  const JalaliDate(this.year, this.month, this.day);

  static const List<String> monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  // Index 0 = Saturday ... 6 = Friday
  static const List<String> weekdayNames = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];

  static const List<String> weekdayShortNames = [
    'ش',
    'ی',
    'د',
    'س',
    'چ',
    'پ',
    'ج',
  ];

  factory JalaliDate.today() => JalaliDate.fromDateTime(DateTime.now());

  factory JalaliDate.fromDateTime(DateTime dt) {
    return _gregorianToJalali(dt.year, dt.month, dt.day);
  }

  DateTime toDateTime([int hour = 0, int minute = 0]) {
    final g = _jalaliToGregorian(year, month, day);
    return DateTime(g.$1, g.$2, g.$3, hour, minute);
  }

  /// Returns 0 for Saturday through 6 for Friday.
  int get weekdayIndex {
    final dt = toDateTime();
    // Dart DateTime.weekday: Monday=1..Friday=5, Saturday=6, Sunday=7
    return (dt.weekday + 1) % 7;
  }

  String get monthName => monthNames[month - 1];
  String get weekdayName => weekdayNames[weekdayIndex];

  static bool isLeapYear(int jy) {
    final mod = _jalaliCal(jy).$1;
    return mod == 0;
  }

  static int monthLength(int jy, int jm) {
    if (jm <= 6) return 31;
    if (jm <= 11) return 30;
    return isLeapYear(jy) ? 30 : 29;
  }

  JalaliDate addDays(int days) {
    final dt = toDateTime().add(Duration(days: days));
    return JalaliDate.fromDateTime(dt);
  }

  JalaliDate addMonths(int delta) {
    final totalMonths = (year * 12 + (month - 1)) + delta;
    final newYear = totalMonths ~/ 12;
    final newMonth = (totalMonths % 12) + 1;
    final maxDay = monthLength(newYear, newMonth);
    return JalaliDate(newYear, newMonth, day > maxDay ? maxDay : day);
  }

  bool isSameDay(JalaliDate other) =>
      year == other.year && month == other.month && day == other.day;

  String formatShort() => '${toPersianDigits(day)} $monthName';

  String formatMonthYear() => '$monthName ${toPersianDigits(year)}';

  String formatFull() =>
      '$weekdayName، ${toPersianDigits(day)} $monthName ${toPersianDigits(year)}';

  String formatNumeric() {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return toPersianDigits('$year/$m/$d');
  }

  static String formatRelative(DateTime dueDate, {bool isCompleted = false}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'امروز';
    if (diff == 1) return 'فردا';
    if (diff == -1) return isCompleted ? 'دیروز' : 'دیروز (تاخیر)';
    if (diff < -1 && !isCompleted) {
      return '${toPersianDigits(-diff)} روز تاخیر';
    }
    return JalaliDate.fromDateTime(dueDate).formatShort();
  }

  @override
  int compareTo(JalaliDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is JalaliDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  // --- Astronomical / Borkowski-Jalaali conversion ---
  static const List<int> _breaks = [
    -61,
    9,
    38,
    199,
    426,
    686,
    756,
    818,
    1111,
    1181,
    1210,
    1635,
    2060,
    2097,
    2192,
    2262,
    2324,
    2394,
    2456,
    3178,
  ];

  /// Returns (leap, gy, march)
  static (int, int, int) _jalaliCal(int jy) {
    final bl = _breaks.length;
    final gy = jy + 621;
    var leapJ = -14;
    var jp = _breaks[0];
    var jm = 0;
    var jump = 0;

    if (jy < jp || jy >= _breaks[bl - 1]) {
      throw RangeError('Invalid Jalali year: $jy');
    }

    for (var i = 1; i < bl; i++) {
      jm = _breaks[i];
      jump = jm - jp;
      if (jy < jm) break;
      leapJ = leapJ + (jump ~/ 33) * 8 + ((jump % 33) ~/ 4);
      jp = jm;
    }
    var n = jy - jp;
    leapJ = leapJ + (n ~/ 33) * 8 + (((n % 33) + 3) ~/ 4);
    if ((jump % 33) == 4 && (jump - n) == 4) {
      leapJ += 1;
    }

    final leapG = (gy ~/ 4) - ((((gy ~/ 100) + 1) * 3) ~/ 4) - 150;
    final march = 20 + leapJ - leapG;

    if (jump - n < 6) {
      n = n - jump + ((jump + 4) ~/ 33) * 33;
    }
    var leap = (((n + 1) % 33) - 1) % 4;
    if (leap == -1) leap = 4;

    return (leap, gy, march);
  }

  static int _g2d(int gy, int gm, int gd) {
    var d = ((gy + ((gm - 8) ~/ 6) + 100100) * 1461) ~/ 4 +
        (153 * ((gm + 9) % 12) + 2) ~/ 5 +
        gd -
        34840408;
    d = d - ((((gy + 100100 + ((gm - 8) ~/ 6)) ~/ 100) * 3) ~/ 4) + 752;
    return d;
  }

  static (int, int, int) _d2g(int jdn) {
    var j = 4 * jdn + 139361631;
    j = j + ((((4 * jdn + 183187720) ~/ 146097) * 3) ~/ 4) * 4 - 3908;
    final i = ((j % 1461) ~/ 4) * 5 + 308;
    final gd = ((i % 153) ~/ 5) + 1;
    final gm = ((i ~/ 153) % 12) + 1;
    final gy = (j ~/ 1461) - 100100 + ((8 - gm) ~/ 6);
    return (gy, gm, gd);
  }

  static int _j2d(int jy, int jm, int jd) {
    final r = _jalaliCal(jy);
    return _g2d(r.$2, 3, r.$3) +
        (jm - 1) * 31 -
        ((jm ~/ 7) * (jm - 7)) +
        jd -
        1;
  }

  static JalaliDate _d2j(int jdn) {
    final gy = _d2g(jdn).$1;
    var jy = gy - 621;
    final r = _jalaliCal(jy);
    final jdn1f = _g2d(gy, 3, r.$3);
    var k = jdn - jdn1f;
    if (k >= 0) {
      if (k <= 185) {
        final jm = 1 + (k ~/ 31);
        final jd = (k % 31) + 1;
        return JalaliDate(jy, jm, jd);
      } else {
        k -= 186;
      }
    } else {
      jy -= 1;
      k += 179;
      if (r.$1 == 1) k += 1;
    }
    final jm = 7 + (k ~/ 30);
    final jd = (k % 30) + 1;
    return JalaliDate(jy, jm, jd);
  }

  static JalaliDate _gregorianToJalali(int gy, int gm, int gd) {
    return _d2j(_g2d(gy, gm, gd));
  }

  static (int, int, int) _jalaliToGregorian(int jy, int jm, int jd) {
    return _d2g(_j2d(jy, jm, jd));
  }
}
