import 'package:flutter_riverpod/flutter_riverpod.dart';

// Task completion filter
enum TaskFilter { all, active, completed }

// Sort options
enum SortOption { dueDate, priority, createdAt, alphabetical }

// Task filter provider
final taskFilterProvider = StateProvider<TaskFilter>((ref) {
  return TaskFilter.active;
});

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) {
  return '';
});

// Sort option provider
final sortOptionProvider = StateProvider<SortOption>((ref) {
  return SortOption.dueDate;
});

// Selected category filter
final selectedCategoryProvider = StateProvider<String?>((ref) {
  return null;
});

// Show completed tasks toggle
final showCompletedProvider = StateProvider<bool>((ref) {
  return false;
});
