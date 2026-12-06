import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/task.dart';
import '../../../state/task_controller.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Consumer<TaskController>(
      builder: (context, controller, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: TaskFilter.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filter = TaskFilter.values[index];
                  final selected = controller.currentFilter == filter;
                  final isOverdue = filter == TaskFilter.overdue;
                  final activeColor =
                      isOverdue ? palette.danger : palette.primary;

                  return ChoiceChip(
                    label: Text(filter.label),
                    selected: selected,
                    onSelected: (_) => controller.setFilter(filter),
                    showCheckmark: false,
                    selectedColor: activeColor.withValues(alpha: 0.14),
                    backgroundColor: palette.surface,
                    side: BorderSide(
                      color: selected ? activeColor : palette.border,
                    ),
                    labelStyle: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? activeColor : palette.inkSecondary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: TaskCategory.values.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final allSelected = controller.selectedCategory == null;
                    return _CategoryPill(
                      label: 'همه دسته ها',
                      icon: Icons.apps_rounded,
                      color: palette.inkSecondary,
                      selected: allSelected,
                      onTap: controller.clearCategory,
                    );
                  }
                  final cat = TaskCategory.values[index - 1];
                  final selected = controller.selectedCategory == cat;
                  return _CategoryPill(
                    label: cat.label,
                    icon: cat.icon,
                    color: cat.color(palette),
                    selected: selected,
                    onTap: () => controller.setCategory(cat),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: selected
          ? color.withValues(alpha: 0.14)
          : palette.surfaceMuted.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? color : palette.inkSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? color : palette.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
