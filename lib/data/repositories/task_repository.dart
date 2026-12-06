import '../models/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getAllTasks();
  Future<void> insertTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<void> deleteCompletedTasks();
}
