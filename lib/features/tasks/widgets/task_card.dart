import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/jalali_date.dart';
import '../../../core/utils/persian_numbers.dart';
import '../../../data/models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onTogglePin;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onTogglePin,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final priorityColor = task.priority.color(palette);
    final categoryColor = task.category.color(palette);

    return Dismissible(
      key: ValueKey('task_${task.id}'),
      background: _SwipeActionBackground(
        color: palette.success,
        icon: task.isCompleted ? Icons.undo_rounded : Icons.check_rounded,
        label: task.isCompleted ? 'فعال سازی' : 'تکمیل',
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeActionBackground(
        color: palette.danger,
        icon: Icons.delete_outline_rounded,
        label: 'حذف',
        alignment: AlignmentDirectional.centerEnd,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          HapticFeedback.lightImpact();
          onToggle();
          return false;
        }
        HapticFeedback.mediumImpact();
        return true;
      },
      onDismissed: (_) => onDelete(),
      child: Material(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: task.isOverdue
                    ? palette.danger.withValues(alpha: 0.45)
                    : task.isPinned && !task.isCompleted
                        ? palette.primary.withValues(alpha: 0.35)
                        : palette.border,
                width: task.isOverdue ? 1.3 : 1,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: task.isCompleted
                          ? palette.border
                          : priorityColor,
                      borderRadius: const BorderRadiusDirectional.only(
                        topStart: Radius.circular(16),
                        bottomStart: Radius.circular(16),
                      ),
                    ),
                  ),
                  _TaskCheckbox(
                    isCompleted: task.isCompleted,
                    activeColor: palette.primary,
                    borderColor: palette.inkMuted,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onToggle();
                    },
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        2,
                        13,
                        8,
                        13,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: task.isCompleted
                                        ? palette.inkMuted
                                        : palette.ink,
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: palette.inkMuted,
                                  ),
                                ),
                              ),
                              if (task.isPinned)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 6,
                                    top: 2,
                                  ),
                                  child: Icon(
                                    Icons.push_pin_rounded,
                                    size: 15,
                                    color: palette.primary,
                                  ),
                                ),
                            ],
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.45,
                                color: task.isCompleted
                                    ? palette.inkMuted
                                    : palette.inkSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _MetaBadge(
                                label: task.category.label,
                                icon: task.category.icon,
                                color: categoryColor,
                              ),
                              if (task.dueDate != null)
                                _MetaBadge(
                                  label: JalaliDate.formatRelative(
                                    task.dueDate!,
                                    isCompleted: task.isCompleted,
                                  ),
                                  icon: task.isOverdue
                                      ? Icons.schedule_rounded
                                      : Icons.event_outlined,
                                  color: task.isOverdue
                                      ? palette.danger
                                      : task.isDueToday
                                          ? palette.accent
                                          : palette.inkSecondary,
                                ),
                              if (task.hasReminder &&
                                  task.reminderTime != null &&
                                  !task.isCompleted)
                                _MetaBadge(
                                  label: formatTimePersian(task.reminderTime!),
                                  icon: Icons.notifications_none_rounded,
                                  color: palette.primary,
                                ),
                              if (task.subtasks.isNotEmpty)
                                _MetaBadge(
                                  label:
                                      '${toPersianDigits(task.completedSubtaskCount)}/${toPersianDigits(task.subtasks.length)}',
                                  icon: Icons.checklist_rounded,
                                  color: task.completedSubtaskCount ==
                                          task.subtasks.length
                                      ? palette.success
                                      : palette.inkSecondary,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 19,
                      color: palette.inkMuted,
                    ),
                    tooltip: 'گزینه ها',
                    onSelected: (action) {
                      switch (action) {
                        case 'edit':
                          onEdit();
                        case 'pin':
                          onTogglePin();
                        case 'toggle':
                          onToggle();
                        case 'delete':
                          onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          task.isCompleted ? 'بازگردانی به فعال' : 'علامت تکمیل',
                        ),
                      ),
                      PopupMenuItem(
                        value: 'pin',
                        child: Text(
                          task.isPinned ? 'برداشتن سنجاق' : 'سنجاق کردن',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('ویرایش'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'حذف',
                          style: TextStyle(color: palette.danger),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCheckbox extends StatelessWidget {
  final bool isCompleted;
  final Color activeColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _TaskCheckbox({
    required this.isCompleted,
    required this.activeColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: isCompleted,
      button: true,
      label: isCompleted ? 'تکمیل شده' : 'علامت گذاری به عنوان تکمیل شده',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isCompleted ? activeColor : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: isCompleted ? activeColor : borderColor,
                  width: 1.8,
                ),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _MetaBadge({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeActionBackground extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final AlignmentDirectional alignment;

  const _SwipeActionBackground({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
