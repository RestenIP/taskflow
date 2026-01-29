import 'package:hive_flutter/hive_flutter.dart';
import '../models/category.dart';
import '../services/database_service.dart';

class CategoryRepository {
  Box<Category> get _box => DatabaseService.categoriesBox;

  // Get all categories
  List<Category> getAllCategories() {
    return _box.values.toList();
  }

  // Get category by ID
  Category? getCategoryById(String id) {
    return _box.get(id);
  }

  // Add new category
  Future<void> addCategory(Category category) async {
    await _box.put(category.id, category);
  }

  // Update existing category
  Future<void> updateCategory(Category category) async {
    await _box.put(category.id, category);
  }

  // Delete category
  Future<void> deleteCategory(String id) async {
    await _box.delete(id);
  }

  // Watch categories for changes
  Stream<List<Category>> watchCategories() {
    return _box.watch().map((_) => getAllCategories());
  }
}
