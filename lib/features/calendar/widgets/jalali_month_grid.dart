import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/jalali_date.dart';
import '../../../core/utils/persian_numbers.dart';

class JalaliMonthGrid extends StatelessWidget {
  final JalaliDate displayedMonth;
  final JalaliDate selectedDate;
  final Map<JalaliDate, ({int pending, int completed})> indicators;
  final ValueChanged<JalaliDate> onSelectDate;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onTodayTap;

  const JalaliMonthGrid({
    super.key,
    required this.displayedMonth,
    required this.selectedDate,
    required this.indicators,
    required this.onSelectDate,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onTodayTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final today = JalaliDate.today();
    final firstOfMonth = JalaliDate(displayedMonth.year, displayedMonth.month, 1);
    final daysInMonth =
        JalaliDate.monthLength(displayedMonth.year, displayedMonth.month);
    final firstWeekday = firstOfMonth.weekdayIndex;
    final totalCells = ((firstWeekday + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'ماه قبل',
              ),
              Expanded(
                child: Text(
                  displayedMonth.formatMonthYear(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ),
              TextButton(
                onPressed: onTodayTap,
                child: const Text('امروز'),
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'ماه بعد',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: JalaliDate.weekdayShortNames
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.inkMuted,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              final day = index - firstWeekday + 1;
              if (day < 1 || day > daysInMonth) {
                return const SizedBox.shrink();
              }

              final date =
                  JalaliDate(displayedMonth.year, displayedMonth.month, day);
              final isSelected = date.isSameDay(selectedDate);
              final isToday = date.isSameDay(today);
              final dayStats = indicators[date];

              return Material(
                color: isSelected
                    ? palette.primary
                    : isToday
                        ? palette.primaryContainer
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => onSelectDate(date),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        toPersianDigits(day),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? Theme.of(context).colorScheme.onPrimary
                              : isToday
                                  ? palette.onPrimaryContainer
                                  : palette.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      SizedBox(
                        height: 5,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if ((dayStats?.pending ?? 0) > 0)
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.onPrimary
                                      : palette.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if ((dayStats?.pending ?? 0) > 0 &&
                                (dayStats?.completed ?? 0) > 0)
                              const SizedBox(width: 2),
                            if ((dayStats?.completed ?? 0) > 0)
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context)
                                          .colorScheme
                                          .onPrimary
                                          .withValues(alpha: 0.75)
                                      : palette.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
