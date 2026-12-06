import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/subtask.dart';
import '../models/task.dart';
import 'task_repository.dart';

class SqliteTaskRepository implements TaskRepository {
  final AppDatabase _db;

  SqliteTaskRepository({AppDatabase? database})
      : _db = database ?? AppDatabase.instance;

  @override
  Future<List<Task>> getAllTasks() async {
    final db = await _db.database;
    final taskMaps = await db.query('tasks', orderBy: 'createdAt DESC');
    final subtaskMaps = await db.query('subtasks', orderBy: 'sortOrder ASC');

    final subtasksByTask = <String, List<Subtask>>{};
    for (final row in subtaskMaps) {
      final subtask = Subtask.fromMap(row);
      subtasksByTask.putIfAbsent(subtask.taskId, () => []).add(subtask);
    }

    return taskMaps
        .map(
          (row) => Task.fromMap(
            row,
            subtasks: subtasksByTask[row['id'] as String] ?? const [],
          ),
        )
        .toList();
  }

  @override
  Future<void> insertTask(Task task) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.insert(
        'tasks',
        task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _replaceSubtasks(txn, task);
    });
  }

  @override
  Future<void> updateTask(Task task) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.update(
        'tasks',
        task.toMap(),
        where: 'id = ?',
        whereArgs: [task.id],
      );
      await _replaceSubtasks(txn, task);
    });
  }

  Future<void> _replaceSubtasks(Transaction txn, Task task) async {
    await txn.delete('subtasks', where: 'taskId = ?', whereArgs: [task.id]);
    for (var i = 0; i < task.subtasks.length; i++) {
      final item = task.subtasks[i].copyWith(taskId: task.id, sortOrder: i);
      await txn.insert('subtasks', item.toMap());
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    final db = await _db.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> deleteCompletedTasks() async {
    final db = await _db.database;
    await db.delete('tasks', where: 'isCompleted = ?', whereArgs: [1]);
  }
}
