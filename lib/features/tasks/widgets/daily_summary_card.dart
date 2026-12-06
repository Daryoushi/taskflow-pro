import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/persian_numbers.dart';
import '../../../state/task_controller.dart';

class DailySummaryCard extends StatelessWidget {
  final int total;
  final int completed;
  final int active;
  final int today;
  final int overdue;
  final double completionRate;
  final TaskFilter activeFilter;
  final ValueChanged<TaskFilter> onFilterTap;

  const DailySummaryCard({
    super.key,
    required this.total,
    required this.completed,
    required this.active,
    required this.today,
    required this.overdue,
    required this.completionRate,
    required this.activeFilter,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final percent = (completionRate * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: completionRate,
                      strokeWidth: 6,
                      backgroundColor: palette.surfaceMuted,
                      valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                      strokeCap: StrokeCap.round,
                    ),
                    Text(
                      '${toPersianDigits(percent)}٪',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      total == 0
                          ? 'فهرست شما خالی است'
                          : completed == total
                              ? 'تمام وظایف انجام شدند'
                              : 'خلاصه وضعیت کارها',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      total == 0
                          ? 'برای شروع یک وظیفه جدید ثبت کنید'
                          : '${toPersianDigits(completed)} از ${toPersianDigits(total)} وظیفه تکمیل شده',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatPill(
                label: 'امروز',
                value: today,
                color: palette.accent,
                selected: activeFilter == TaskFilter.today,
                onTap: () => onFilterTap(
                  activeFilter == TaskFilter.today
                      ? TaskFilter.all
                      : TaskFilter.today,
                ),
              ),
              const SizedBox(width: 8),
              _StatPill(
                label: 'فعال',
                value: active,
                color: palette.primary,
                selected: activeFilter == TaskFilter.active,
                onTap: () => onFilterTap(
                  activeFilter == TaskFilter.active
                      ? TaskFilter.all
                      : TaskFilter.active,
                ),
              ),
              const SizedBox(width: 8),
              _StatPill(
                label: 'معوق',
                value: overdue,
                color: palette.danger,
                selected: activeFilter == TaskFilter.overdue,
                onTap: () => onFilterTap(
                  activeFilter == TaskFilter.overdue
                      ? TaskFilter.all
                      : TaskFilter.overdue,
                ),
              ),
              const SizedBox(width: 8),
              _StatPill(
                label: 'انجام شده',
                value: completed,
                color: palette.success,
                selected: activeFilter == TaskFilter.completed,
                onTap: () => onFilterTap(
                  activeFilter == TaskFilter.completed
                      ? TaskFilter.all
                      : TaskFilter.completed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Expanded(
      child: Material(
        color: selected
            ? color.withValues(alpha: 0.14)
            : palette.surfaceMuted.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : Colors.transparent,
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Text(
                  toPersianDigits(value),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: value > 0 || selected ? color : palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? color : palette.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
