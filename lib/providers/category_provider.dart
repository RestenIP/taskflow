import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../repositories/category_repository.dart';
import '../services/database_service.dart';

// Repository provider
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

// All categories provider
final allCategoriesProvider =
    StateNotifierProvider<CategoryListNotifier, List<Category>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return CategoryListNotifier(repository);
});

// Get category by ID
final categoryByIdProvider = Provider.family<Category?, String>((ref, id) {
  final categories = ref.watch(allCategoriesProvider);
  try {
    return categories.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
});

// Category list notifier
class CategoryListNotifier extends StateNotifier<List<Category>> {
  final CategoryRepository _repository;

  CategoryListNotifier(this._repository) : super([]) {
    loadCategories();
  }

  void loadCategories() {
    state = _repository.getAllCategories();
  }

  Future<void> addCategory({
    required String name,
    required int colorValue,
    required int iconCodePoint,
  }) async {
    final category = Category(
      id: DatabaseService.generateId(),
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
    );
    await _repository.addCategory(category);
    loadCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _repository.updateCategory(category);
    loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    loadCategories();
  }
}
