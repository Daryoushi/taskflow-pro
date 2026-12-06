import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/utils/jalali_date.dart';
import '../data/models/subtask.dart';
import '../data/models/task.dart';
import '../data/repositories/task_repository.dart';
import '../data/services/notification_service.dart';
import '../data/services/preferences_service.dart';

enum TaskFilter {
  all('همه'),
  today('امروز'),
  active('فعال'),
  overdue('معوق'),
  completed('تکمیل شده');

  final String label;
  const TaskFilter(this.label);
}

enum TaskSort {
  smart('هوشمند (پیشنهادی)'),
  dueDate('نزدیک ترین سررسید'),
  priority('بالاترین اولویت'),
  createdAt('جدیدترین'),
  alphabetical('حروف الفبا');

  final String label;
  const TaskSort(this.label);
}

class DayCompletionStat {
  final JalaliDate date;
  final int completedCount;

  const DayCompletionStat({
    required this.date,
    required this.completedCount,
  });
}

class TaskController extends ChangeNotifier {
  final TaskRepository _repository;
  final ReminderScheduler _scheduler;
  final PreferencesStore? _prefs;
  final Uuid _uuid = const Uuid();

  List<Task> _tasks = [];
  TaskFilter _currentFilter = TaskFilter.all;
  TaskCategory? _selectedCategory;
  TaskSort _currentSort = TaskSort.smart;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  TaskController({
    required TaskRepository repository,
    ReminderScheduler? scheduler,
    PreferencesStore? prefs,
  })  : _repository = repository,
        _scheduler = scheduler ?? NoopReminderScheduler(),
        _prefs = prefs;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  TaskFilter get currentFilter => _currentFilter;
  TaskCategory? get selectedCategory => _selectedCategory;
  TaskSort get currentSort => _currentSort;
  String get searchQuery => _searchQuery;
  List<Task> get allTasks => List.unmodifiable(_tasks);

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get activeCount => _tasks.where((t) => !t.isCompleted).length;
  int get todayCount =>
      _tasks.where((t) => !t.isCompleted && t.isDueToday).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;
  double get completionRate =>
      totalCount > 0 ? completedCount / totalCount : 0.0;

  List<Task> get filteredTasks {
    var result = _applySearchAndCategory(_tasks);

    result = switch (_currentFilter) {
      TaskFilter.all => result,
      TaskFilter.today => result.where((t) => t.isDueToday).toList(),
      TaskFilter.active => result.where((t) => !t.isCompleted).toList(),
      TaskFilter.overdue => result.where((t) => t.isOverdue).toList(),
      TaskFilter.completed => result.where((t) => t.isCompleted).toList(),
    };

    _sortList(result);
    return result;
  }

  List<Task> tasksForDate(JalaliDate date) {
    final result = _tasks.where((t) {
      if (t.dueDate == null) return false;
      return JalaliDate.fromDateTime(t.dueDate!).isSameDay(date);
    }).toList();
    _sortList(result);
    return result;
  }

  Map<JalaliDate, ({int pending, int completed})> get monthTaskIndicators {
    final map = <JalaliDate, ({int pending, int completed})>{};
    for (final task in _tasks) {
      if (task.dueDate == null) continue;
      final key = JalaliDate.fromDateTime(task.dueDate!);
      final prev = map[key] ?? (pending: 0, completed: 0);
      map[key] = task.isCompleted
          ? (pending: prev.pending, completed: prev.completed + 1)
          : (pending: prev.pending + 1, completed: prev.completed);
    }
    return map;
  }

  List<DayCompletionStat> completedLast7Days([DateTime? referenceNow]) {
    final now = referenceNow ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final stats = <DayCompletionStat>[];

    for (var offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final count = _tasks.where((task) {
        final completedAt = task.completedAt;
        if (!task.isCompleted || completedAt == null) return false;
        return completedAt.year == day.year &&
            completedAt.month == day.month &&
            completedAt.day == day.day;
      }).length;
      stats.add(
        DayCompletionStat(
          date: JalaliDate.fromDateTime(day),
          completedCount: count,
        ),
      );
    }
    return stats;
  }

  Map<TaskCategory, ({int total, int completed})> categoryBreakdown() {
    final result = <TaskCategory, ({int total, int completed})>{};
    for (final cat in TaskCategory.values) {
      final items = _tasks.where((t) => t.category == cat);
      if (items.isNotEmpty) {
        result[cat] = (
          total: items.length,
          completed: items.where((t) => t.isCompleted).length,
        );
      }
    }
    return result;
  }

  List<Task> _applySearchAndCategory(List<Task> source) {
    final q = _searchQuery.trim().toLowerCase();
    return source.where((task) {
      if (_selectedCategory != null && task.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      final inTitle = task.title.toLowerCase().contains(q);
      final inDesc = task.description.toLowerCase().contains(q);
      final inSubtasks =
          task.subtasks.any((s) => s.title.toLowerCase().contains(q));
      return inTitle || inDesc || inSubtasks;
    }).toList();
  }

  void _sortList(List<Task> list) {
    list.sort((a, b) {
      // Completed tasks always stay below active tasks unless specifically filtering completed
      if (_currentFilter != TaskFilter.completed &&
          a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      switch (_currentSort) {
        case TaskSort.smart:
          if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
          if (a.isOverdue != b.isOverdue) return a.isOverdue ? -1 : 1;
          final dueCmp = _compareNullableDateAsc(a.dueDate, b.dueDate);
          if (dueCmp != 0) return dueCmp;
          final prioCmp = b.priority.index.compareTo(a.priority.index);
          if (prioCmp != 0) return prioCmp;
          return b.createdAt.compareTo(a.createdAt);

        case TaskSort.dueDate:
          final dueCmp = _compareNullableDateAsc(a.dueDate, b.dueDate);
          if (dueCmp != 0) return dueCmp;
          return b.priority.index.compareTo(a.priority.index);

        case TaskSort.priority:
          final prioCmp = b.priority.index.compareTo(a.priority.index);
          if (prioCmp != 0) return prioCmp;
          return b.createdAt.compareTo(a.createdAt);

        case TaskSort.createdAt:
          return b.createdAt.compareTo(a.createdAt);

        case TaskSort.alphabetical:
          return a.title.compareTo(b.title);
      }
    });
  }

  int _compareNullableDateAsc(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  Future<void> loadTasks({bool seedIfFirstRun = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getAllTasks();
      if (seedIfFirstRun &&
          _tasks.isEmpty &&
          _prefs != null &&
          !_prefs.hasSeededStarterTasks) {
        await addSampleTasks();
        await _prefs.setHasSeededStarterTasks(true);
      }
    } catch (e) {
      _errorMessage = 'خطا در بارگذاری وظایف';
      debugPrint('Error loading tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Task> addTask({
    required String title,
    String description = '',
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
    TaskCategory category = TaskCategory.personal,
    bool isPinned = false,
    bool hasReminder = false,
    DateTime? reminderTime,
    List<String> subtaskTitles = const [],
  }) async {
    final taskId = _uuid.v4();
    final subtasks = <Subtask>[
      for (var i = 0; i < subtaskTitles.length; i++)
        if (subtaskTitles[i].trim().isNotEmpty)
          Subtask(
            id: _uuid.v4(),
            taskId: taskId,
            title: subtaskTitles[i].trim(),
            sortOrder: i,
          ),
    ];

    final task = Task(
      id: taskId,
      title: title.trim(),
      description: description.trim(),
      createdAt: DateTime.now(),
      dueDate: dueDate,
      priority: priority,
      category: category,
      isPinned: isPinned,
      hasReminder: hasReminder && reminderTime != null,
      reminderTime: hasReminder ? reminderTime : null,
      subtasks: subtasks,
    );

    await _repository.insertTask(task);
    _tasks.insert(0, task);
    await _scheduler.scheduleTaskReminder(task);
    notifyListeners();
    return task;
  }

  Future<void> updateTask(Task updated) async {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index == -1) return;

    final normalizedSubtasks = <Subtask>[
      for (var i = 0; i < updated.subtasks.length; i++)
        updated.subtasks[i].copyWith(taskId: updated.id, sortOrder: i),
    ];
    final cleanTask = updated.copyWith(
      title: updated.title.trim(),
      description: updated.description.trim(),
      hasReminder: updated.hasReminder && updated.reminderTime != null,
      reminderTime: updated.hasReminder ? updated.reminderTime : null,
      subtasks: normalizedSubtasks,
    );

    _tasks[index] = cleanTask;
    await _repository.updateTask(cleanTask);
    await _scheduler.scheduleTaskReminder(cleanTask);
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final current = _tasks[index];
    final nowCompleted = !current.isCompleted;
    final updated = current.copyWith(
      isCompleted: nowCompleted,
      completedAt: nowCompleted ? DateTime.now() : null,
    );

    _tasks[index] = updated;
    await _repository.updateTask(updated);
    if (nowCompleted) {
      await _scheduler.cancelTaskReminder(id);
    } else {
      await _scheduler.scheduleTaskReminder(updated);
    }
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final updated = _tasks[index].copyWith(isPinned: !_tasks[index].isPinned);
    _tasks[index] = updated;
    await _repository.updateTask(updated);
    notifyListeners();
  }

  Future<void> toggleSubtask(String taskId, String subtaskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    final updatedSubtasks = task.subtasks.map((s) {
      if (s.id == subtaskId) {
        return s.copyWith(isCompleted: !s.isCompleted);
      }
      return s;
    }).toList();

    final updated = task.copyWith(subtasks: updatedSubtasks);
    _tasks[index] = updated;
    await _repository.updateTask(updated);
    notifyListeners();
  }

  Future<Task?> deleteTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return null;

    final removed = _tasks.removeAt(index);
    await _repository.deleteTask(id);
    await _scheduler.cancelTaskReminder(id);
    notifyListeners();
    return removed;
  }

  Future<void> restoreTask(Task task) async {
    if (_tasks.any((t) => t.id == task.id)) return;
    await _repository.insertTask(task);
    _tasks.insert(0, task);
    await _scheduler.scheduleTaskReminder(task);
    notifyListeners();
  }

  Future<int> deleteCompletedTasks() async {
    final completedIds =
        _tasks.where((t) => t.isCompleted).map((t) => t.id).toList();
    if (completedIds.isEmpty) return 0;

    _tasks.removeWhere((t) => t.isCompleted);
    await _repository.deleteCompletedTasks();
    for (final id in completedIds) {
      await _scheduler.cancelTaskReminder(id);
    }
    notifyListeners();
    return completedIds.length;
  }

  Future<void> addSampleTasks() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await addTask(
      title: 'آماده سازی ارائه پروژه نرم افزار',
      description: 'بررسی اسلایدها و تست نهایی نسخه دمو قبل از جلسه',
      dueDate: today,
      priority: TaskPriority.high,
      category: TaskCategory.education,
      isPinned: true,
      subtaskTitles: const [
        'بازبینی معماری و ساختار کد',
        'گرفتن خروجی APK نسخه نهایی',
        'تمرین زمان بندی ارائه',
      ],
    );

    await addTask(
      title: 'مطالعه مستندات معماری فلاتر',
      description: 'مرور الگوی Repository و مدیریت وضعیت در پروژه های مقیاس پذیر',
      dueDate: today.add(const Duration(days: 1)),
      priority: TaskPriority.medium,
      category: TaskCategory.work,
    );

    await addTask(
      title: 'پیاده روی عصرانه ۳۰ دقیقه ای',
      dueDate: today,
      priority: TaskPriority.low,
      category: TaskCategory.health,
    );
  }

  void setFilter(TaskFilter filter) {
    if (_currentFilter == filter) return;
    _currentFilter = filter;
    notifyListeners();
  }

  void setCategory(TaskCategory? category) {
    if (_selectedCategory == category) {
      _selectedCategory = null;
    } else {
      _selectedCategory = category;
    }
    notifyListeners();
  }

  void clearCategory() {
    if (_selectedCategory == null) return;
    _selectedCategory = null;
    notifyListeners();
  }

  void setSort(TaskSort sort) {
    if (_currentSort == sort) return;
    _currentSort = sort;
    notifyListeners();
  }

  void setSearch(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }
}
