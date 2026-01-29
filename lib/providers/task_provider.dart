import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../models/priority.dart';
import '../repositories/task_repository.dart';
import '../services/database_service.dart';
import 'filter_provider.dart';

// Repository provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

// All tasks provider
final allTasksProvider = StateNotifierProvider<TaskListNotifier, List<Task>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return TaskListNotifier(repository);
});

// Filtered and sorted tasks provider
final filteredTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(allTasksProvider);
  final filter = ref.watch(taskFilterProvider);
  final searchQuery = ref.watch(searchQueryProvider);
  final sortOption = ref.watch(sortOptionProvider);
  final selectedCategoryId = ref.watch(selectedCategoryProvider);

  var filteredTasks = tasks.toList();

  // Apply completion filter
  switch (filter) {
    case TaskFilter.all:
      break;
    case TaskFilter.active:
      filteredTasks = filteredTasks.where((t) => !t.isCompleted).toList();
      break;
    case TaskFilter.completed:
      filteredTasks = filteredTasks.where((t) => t.isCompleted).toList();
      break;
  }

  // Apply category filter
  if (selectedCategoryId != null) {
    filteredTasks = filteredTasks
        .where((t) => t.categoryId == selectedCategoryId)
        .toList();
  }

  // Apply search query
  if (searchQuery.isNotEmpty) {
    final query = searchQuery.toLowerCase();
    filteredTasks = filteredTasks.where((t) {
      return t.title.toLowerCase().contains(query) ||
          (t.description?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  // Apply sorting
  switch (sortOption) {
    case SortOption.dueDate:
      filteredTasks.sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
      break;
    case SortOption.priority:
      filteredTasks.sort((a, b) => a.priority.sortOrder.compareTo(b.priority.sortOrder));
      break;
    case SortOption.createdAt:
      filteredTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      break;
    case SortOption.alphabetical:
      filteredTasks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      break;
  }

  return filteredTasks;
});

// Incomplete tasks count
final incompleteTaskCountProvider = Provider<int>((ref) {
  final tasks = ref.watch(allTasksProvider);
  return tasks.where((t) => !t.isCompleted).length;
});

// Overdue tasks count
final overdueTaskCountProvider = Provider<int>((ref) {
  final tasks = ref.watch(allTasksProvider);
  return tasks.where((t) => t.isOverdue).length;
});

// Tasks due today
final tasksDueTodayProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(allTasksProvider);
  return tasks.where((t) => t.isDueToday && !t.isCompleted).toList();
});

// Task list notifier
class TaskListNotifier extends StateNotifier<List<Task>> {
  final TaskRepository _repository;

  TaskListNotifier(this._repository) : super([]) {
    loadTasks();
  }

  void loadTasks() {
    state = _repository.getAllTasks();
  }

  Future<void> addTask({
    required String title,
    String? description,
    String? categoryId,
    Priority priority = Priority.medium,
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: DatabaseService.generateId(),
      title: title,
      description: description,
      categoryId: categoryId,
      priority: priority,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    await _repository.addTask(task);
    loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _repository.updateTask(task);
    loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _repository.deleteTask(id);
    loadTasks();
  }

  Future<void> toggleCompletion(String id) async {
    await _repository.toggleTaskCompletion(id);
    loadTasks();
  }

  Future<void> deleteCompletedTasks() async {
    await _repository.deleteCompletedTasks();
    loadTasks();
  }
}
