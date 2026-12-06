import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/core/utils/jalali_date.dart';
import 'package:taskflow_pro/core/utils/persian_numbers.dart';

void main() {
  group('JalaliDate conversions', () {
    test('converts Nowruz 1403 (leap year) and 1404 accurately', () {
      final nowruz1403 = JalaliDate.fromDateTime(DateTime(2024, 3, 20));
      expect(nowruz1403, const JalaliDate(1403, 1, 1));
      expect(nowruz1403.toDateTime(), DateTime(2024, 3, 20));

      expect(JalaliDate.isLeapYear(1403), isTrue);
      expect(JalaliDate.monthLength(1403, 12), 30);

      final esfand30 = const JalaliDate(1403, 12, 30);
      expect(esfand30.toDateTime(), DateTime(2025, 3, 20));

      final nowruz1404 = JalaliDate.fromDateTime(DateTime(2025, 3, 21));
      expect(nowruz1404, const JalaliDate(1404, 1, 1));
      expect(JalaliDate.isLeapYear(1404), isFalse);
      expect(JalaliDate.monthLength(1404, 12), 29);
    });

    test('converts known 2026-12-06 date to 1405-09-15 (Yekshanbeh)', () {
      final date = JalaliDate.fromDateTime(DateTime(2026, 12, 6));
      expect(date, const JalaliDate(1405, 9, 15));
      expect(date.monthName, 'آذر');
      expect(date.weekdayName, 'یکشنبه');
      expect(date.weekdayIndex, 1);
      expect(date.formatShort(), '۱۵ آذر');
      expect(date.formatFull(), 'یکشنبه، ۱۵ آذر ۱۴۰۵');
    });

    test('addMonths clamps day on shorter months', () {
      const farvardin31 = JalaliDate(1405, 1, 31);
      final mehr = farvardin31.addMonths(6);
      expect(mehr, const JalaliDate(1405, 7, 30));

      final esfand = farvardin31.addMonths(11);
      expect(esfand, const JalaliDate(1405, 12, 29));
    });

    test('relative formatting distinguishes today, tomorrow, and overdue', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      expect(JalaliDate.formatRelative(today), 'امروز');
      expect(
        JalaliDate.formatRelative(today.add(const Duration(days: 1))),
        'فردا',
      );
      expect(
        JalaliDate.formatRelative(today.subtract(const Duration(days: 2))),
        '۲ روز تاخیر',
      );
      expect(
        JalaliDate.formatRelative(
          today.subtract(const Duration(days: 1)),
          isCompleted: true,
        ),
        'دیروز',
      );
    });
  });

  group('Persian number formatting', () {
    test('converts ASCII digits and formats time', () {
      expect(toPersianDigits('2026/12/06 - 45%'), '۲۰۲۶/۱۲/۰۶ - ۴۵%');
      expect(
        formatTimePersian(DateTime(2026, 12, 6, 9, 5)),
        '۰۹:۰۵',
      );
    });
  });
}
