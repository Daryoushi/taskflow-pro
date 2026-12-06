import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/jalali_date.dart';
import '../../../core/utils/persian_numbers.dart';

class JalaliDatePickerSheet extends StatefulWidget {
  final JalaliDate initialDate;

  const JalaliDatePickerSheet({
    super.key,
    required this.initialDate,
  });

  static Future<DateTime?> show(
    BuildContext context, {
    DateTime? initialDate,
  }) async {
    final seed = initialDate != null
        ? JalaliDate.fromDateTime(initialDate)
        : JalaliDate.today();

    final picked = await showModalBottomSheet<JalaliDate>(
      context: context,
      isScrollControlled: true,
      builder: (_) => JalaliDatePickerSheet(initialDate: seed),
    );
    return picked?.toDateTime();
  }

  @override
  State<JalaliDatePickerSheet> createState() => _JalaliDatePickerSheetState();
}

class _JalaliDatePickerSheetState extends State<JalaliDatePickerSheet> {
  late JalaliDate _displayedMonth;
  late JalaliDate _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _displayedMonth = JalaliDate(widget.initialDate.year, widget.initialDate.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final today = JalaliDate.today();
    final daysInMonth =
        JalaliDate.monthLength(_displayedMonth.year, _displayedMonth.month);
    final firstWeekday = _displayedMonth.weekdayIndex;
    final totalCells = ((firstWeekday + daysInMonth + 6) ~/ 7) * 7;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _displayedMonth = _displayedMonth.addMonths(-1);
                    });
                  },
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: 'ماه قبل',
                ),
                Expanded(
                  child: Text(
                    _displayedMonth.formatMonthYear(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _displayedMonth = _displayedMonth.addMonths(1);
                    });
                  },
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: 'ماه بعد',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: JalaliDate.weekdayShortNames
                  .map(
                    (name) => Expanded(
                      child: Center(
                        child: Text(
                          name,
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
                childAspectRatio: 1.08,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - firstWeekday + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final cellDate = JalaliDate(
                  _displayedMonth.year,
                  _displayedMonth.month,
                  dayNumber,
                );
                final isSelected = cellDate.isSameDay(_selectedDate);
                final isToday = cellDate.isSameDay(today);

                return Material(
                  color: isSelected
                      ? palette.primary
                      : isToday
                          ? palette.primaryContainer
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: () => setState(() => _selectedDate = cellDate),
                    borderRadius: BorderRadius.circular(10),
                    child: Center(
                      child: Text(
                        toPersianDigits(dayNumber),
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
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedDate = today;
                      _displayedMonth = JalaliDate(today.year, today.month, 1);
                    });
                  },
                  child: const Text('امروز'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('انصراف'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _selectedDate),
                  child: const Text('تایید تاریخ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
