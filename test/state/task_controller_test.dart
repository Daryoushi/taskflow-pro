import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/data/models/task.dart';
import 'package:taskflow_pro/data/repositories/task_repository.dart';
import 'package:taskflow_pro/data/services/notification_service.dart';
import 'package:taskflow_pro/data/services/preferences_service.dart';
import 'package:taskflow_pro/state/task_controller.dart';

class FakeTaskRepository implements TaskRepository {
  final List<Task> storage = [];

  @override
  Future<void> deleteCompletedTasks() async {
    storage.removeWhere((t) => t.isCompleted);
  }

  @override
  Future<void> deleteTask(String id) async {
    storage.removeWhere((t) => t.id == id);
  }

  @override
  Future<List<Task>> getAllTasks() async => List<Task>.from(storage);

  @override
  Future<void> insertTask(Task task) async {
    storage.removeWhere((t) => t.id == task.id);
    storage.add(task);
  }

  @override
  Future<void> updateTask(Task task) async {
    final idx = storage.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      storage[idx] = task;
    }
  }
}

class FakePreferencesStore implements PreferencesStore {
  ThemeMode _mode = ThemeMode.system;
  bool _seeded = false;

  @override
  ThemeMode getThemeMode() => _mode;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    _mode = mode;
  }

  @override
  bool get hasSeededStarterTasks => _seeded;

  @override
  Future<void> setHasSeededStarterTasks(bool value) async {
    _seeded = value;
  }
}

class SpyReminderScheduler implements ReminderScheduler {
  final List<String> scheduledIds = [];
  final List<String> cancelledIds = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> scheduleTaskReminder(Task task) async {
    await cancelTaskReminder(task.id);
    if (!task.isCompleted && task.hasReminder && task.reminderTime != null) {
      scheduledIds.add(task.id);
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    cancelledIds.add(taskId);
  }

  @override
  Future<void> cancelAll() async {
    scheduledIds.clear();
  }
}

void main() {
  late FakeTaskRepository repo;
  late FakePreferencesStore prefs;
  late SpyReminderScheduler scheduler;
  late TaskController controller;

  setUp(() {
    repo = FakeTaskRepository();
    prefs = FakePreferencesStore();
    scheduler = SpyReminderScheduler();
    controller = TaskController(
      repository: repo,
      scheduler: scheduler,
      prefs: prefs,
    );
  });

  test('Task.copyWith clears nullable fields when explicitly passed null', () {
    final original = Task(
      id: '1',
      title: 'نمونه',
      createdAt: DateTime(2026, 12, 6),
      dueDate: DateTime(2026, 12, 7),
      reminderTime: DateTime(2026, 12, 7, 10, 0),
      completedAt: DateTime(2026, 12, 6, 12, 0),
    );

    final cleared = original.copyWith(
      dueDate: null,
      reminderTime: null,
      completedAt: null,
    );

    expect(cleared.dueDate, isNull);
    expect(cleared.reminderTime, isNull);
    expect(cleared.completedAt, isNull);
  });

  test('Task due today is not marked overdue', () {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    final yesterday = todayMidnight.subtract(const Duration(days: 1));

    final todayTask = Task(
      id: '1',
      title: 'امروز',
      createdAt: now,
      dueDate: todayMidnight,
    );
    final yesterdayTask = Task(
      id: '2',
      title: 'دیروز',
      createdAt: now,
      dueDate: yesterday,
    );

    expect(todayTask.isDueToday, isTrue);
    expect(todayTask.isOverdue, isFalse);
    expect(yesterdayTask.isOverdue, isTrue);
  });

  test('CRUD, subtasks, pin, undo delete, and reminder scheduling work',
      () async {
    final futureTime = DateTime.now().add(const Duration(hours: 2));
    final task = await controller.addTask(
      title: 'نوشتن تست ها',
      description: 'پوشش منطق اصلی پروژه',
      dueDate: futureTime,
      priority: TaskPriority.high,
      category: TaskCategory.work,
      hasReminder: true,
      reminderTime: futureTime,
      subtaskTitles: const ['تست مدل', 'تست کنترلر'],
    );

    expect(controller.totalCount, 1);
    expect(task.subtasks.length, 2);
    expect(scheduler.scheduledIds, contains(task.id));

    await controller.toggleSubtask(task.id, task.subtasks.first.id);
    expect(controller.allTasks.first.completedSubtaskCount, 1);

    await controller.togglePin(task.id);
    expect(controller.allTasks.first.isPinned, isTrue);

    await controller.toggleTask(task.id);
    expect(controller.completedCount, 1);
    expect(controller.allTasks.first.completedAt, isNotNull);

    final removed = await controller.deleteTask(task.id);
    expect(removed, isNotNull);
    expect(controller.totalCount, 0);

    await controller.restoreTask(removed!);
    expect(controller.totalCount, 1);
  });

  test('filtering by status, category, and search query works accurately',
      () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await controller.addTask(
      title: 'خرید کتاب',
      dueDate: today,
      category: TaskCategory.shopping,
      priority: TaskPriority.low,
    );
    await controller.addTask(
      title: 'تحویل پروژه فلاتر',
      dueDate: today.subtract(const Duration(days: 2)),
      category: TaskCategory.education,
      priority: TaskPriority.high,
      subtaskTitles: const ['بررسی ویجت ها'],
    );

    controller.setFilter(TaskFilter.overdue);
    expect(controller.filteredTasks.length, 1);
    expect(controller.filteredTasks.first.title, 'تحویل پروژه فلاتر');

    controller.setFilter(TaskFilter.all);
    controller.setCategory(TaskCategory.shopping);
    expect(controller.filteredTasks.length, 1);
    expect(controller.filteredTasks.first.title, 'خرید کتاب');

    controller.clearCategory();
    controller.setSearch('ویجت');
    expect(controller.filteredTasks.length, 1);
    expect(controller.filteredTasks.first.title, 'تحویل پروژه فلاتر');
  });

  test('completedLast7Days aggregates completions per day', () async {
    final task = await controller.addTask(title: 'انجام شده امروز');
    await controller.toggleTask(task.id);

    final stats = controller.completedLast7Days();
    expect(stats.length, 7);
    expect(stats.last.completedCount, 1);
  });
}
