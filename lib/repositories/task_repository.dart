import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../services/database_service.dart';

class TaskRepository {
  Box<Task> get _box => DatabaseService.tasksBox;

  // Get all tasks
  List<Task> getAllTasks() {
    return _box.values.toList();
  }

  // Get task by ID
  Task? getTaskById(String id) {
    return _box.get(id);
  }

  // Get incomplete tasks
  List<Task> getIncompleteTasks() {
    return _box.values.where((task) => !task.isCompleted).toList();
  }

  // Get completed tasks
  List<Task> getCompletedTasks() {
    return _box.values.where((task) => task.isCompleted).toList();
  }

  // Get tasks by category
  List<Task> getTasksByCategory(String categoryId) {
    return _box.values.where((task) => task.categoryId == categoryId).toList();
  }

  // Get overdue tasks
  List<Task> getOverdueTasks() {
    return _box.values.where((task) => task.isOverdue).toList();
  }

  // Get tasks due today
  List<Task> getTasksDueToday() {
    return _box.values.where((task) => task.isDueToday).toList();
  }

  // Add new task
  Future<void> addTask(Task task) async {
    await _box.put(task.id, task);
  }

  // Update existing task
  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task);
  }

  // Delete task
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  // Toggle task completion
  Future<Task?> toggleTaskCompletion(String id) async {
    final task = _box.get(id);
    if (task != null) {
      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
        completedAt: !task.isCompleted ? DateTime.now() : null,
      );
      await _box.put(id, updatedTask);
      return updatedTask;
    }
    return null;
  }

  // Delete all completed tasks
  Future<void> deleteCompletedTasks() async {
    final completedIds = _box.values
        .where((task) => task.isCompleted)
        .map((task) => task.id)
        .toList();
    await _box.deleteAll(completedIds);
  }

  // Watch tasks for changes
  Stream<List<Task>> watchTasks() {
    return _box.watch().map((_) => getAllTasks());
  }
}
