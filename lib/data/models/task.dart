import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'subtask.dart';

const Object _sentinel = Object();

enum TaskPriority {
  low('کم', Icons.keyboard_arrow_down_rounded),
  medium('متوسط', Icons.remove_rounded),
  high('فوری', Icons.keyboard_arrow_up_rounded);

  final String label;
  final IconData icon;

  const TaskPriority(this.label, this.icon);

  Color color(AppPalette palette) {
    return switch (this) {
      TaskPriority.low => palette.priorityLow,
      TaskPriority.medium => palette.priorityMedium,
      TaskPriority.high => palette.priorityHigh,
    };
  }
}

enum TaskCategory {
  personal('شخصی', Icons.person_outline_rounded),
  work('کاری', Icons.work_outline_rounded),
  education('تحصیلی', Icons.school_outlined),
  shopping('خرید', Icons.shopping_bag_outlined),
  health('سلامت', Icons.favorite_border_rounded),
  other('سایر', Icons.layers_outlined);

  final String label;
  final IconData icon;

  const TaskCategory(this.label, this.icon);

  Color color(AppPalette palette) => palette.categoryColor(index);
}

class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate;
  final TaskPriority priority;
  final TaskCategory category;
  final bool hasReminder;
  final DateTime? reminderTime;
  final List<Subtask> subtasks;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.isPinned = false,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.category = TaskCategory.personal,
    this.hasReminder = false,
    this.reminderTime,
    this.subtasks = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'isPinned': isPinned ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'priority': priority.index,
      'category': category.index,
      'hasReminder': hasReminder ? 1 : 0,
      'reminderTime': reminderTime?.millisecondsSinceEpoch,
    };
  }

  factory Task.fromMap(
    Map<String, dynamic> map, {
    List<Subtask> subtasks = const [],
  }) {
    final priorityIdx = (map['priority'] as int? ?? 1)
        .clamp(0, TaskPriority.values.length - 1);
    final categoryIdx = (map['category'] as int? ?? 0)
        .clamp(0, TaskCategory.values.length - 1);

    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      isCompleted: (map['isCompleted'] as int? ?? 0) == 1,
      isPinned: (map['isPinned'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'] as int)
          : null,
      dueDate: map['dueDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'] as int)
          : null,
      priority: TaskPriority.values[priorityIdx],
      category: TaskCategory.values[categoryIdx],
      hasReminder: (map['hasReminder'] as int? ?? 0) == 1,
      reminderTime: map['reminderTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['reminderTime'] as int)
          : null,
      subtasks: subtasks,
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    bool? isPinned,
    DateTime? createdAt,
    Object? completedAt = _sentinel,
    Object? dueDate = _sentinel,
    TaskPriority? priority,
    TaskCategory? category,
    bool? hasReminder,
    Object? reminderTime = _sentinel,
    List<Subtask>? subtasks,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      completedAt: identical(completedAt, _sentinel)
          ? this.completedAt
          : completedAt as DateTime?,
      dueDate:
          identical(dueDate, _sentinel) ? this.dueDate : dueDate as DateTime?,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderTime: identical(reminderTime, _sentinel)
          ? this.reminderTime
          : reminderTime as DateTime?,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueDay.isBefore(startOfToday);
  }

  int get completedSubtaskCount =>
      subtasks.where((item) => item.isCompleted).length;
}
