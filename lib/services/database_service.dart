import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../models/priority.dart';
import 'package:uuid/uuid.dart';

class DatabaseService {
  static const String _tasksBoxName = 'tasks';
  static const String _categoriesBoxName = 'categories';

  static late Box<Task> _tasksBox;
  static late Box<Category> _categoriesBox;

  static const _uuid = Uuid();

  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(PriorityAdapter());

    // Open boxes
    _tasksBox = await Hive.openBox<Task>(_tasksBoxName);
    _categoriesBox = await Hive.openBox<Category>(_categoriesBoxName);

    // Initialize default categories if empty
    if (_categoriesBox.isEmpty) {
      await _initializeDefaultCategories();
    }
  }

  static Future<void> _initializeDefaultCategories() async {
    final defaultCategories = [
      Category(
        id: _uuid.v4(),
        name: 'Personal',
        colorValue: Colors.blue.value,
        iconCodePoint: Icons.person.codePoint,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Work',
        colorValue: Colors.orange.value,
        iconCodePoint: Icons.work.codePoint,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Shopping',
        colorValue: Colors.green.value,
        iconCodePoint: Icons.shopping_cart.codePoint,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Health',
        colorValue: Colors.red.value,
        iconCodePoint: Icons.favorite.codePoint,
      ),
      Category(
        id: _uuid.v4(),
        name: 'Education',
        colorValue: Colors.purple.value,
        iconCodePoint: Icons.school.codePoint,
      ),
    ];

    for (final category in defaultCategories) {
      await _categoriesBox.put(category.id, category);
    }
  }

  // Tasks Box
  static Box<Task> get tasksBox => _tasksBox;

  // Categories Box
  static Box<Category> get categoriesBox => _categoriesBox;

  // Generate unique ID
  static String generateId() => _uuid.v4();

  // Close all boxes
  static Future<void> close() async {
    await _tasksBox.close();
    await _categoriesBox.close();
  }
}
