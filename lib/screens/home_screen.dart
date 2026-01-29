import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../providers/filter_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/task_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_bar.dart';
import '../widgets/category_chip.dart';
import 'add_task_screen.dart';
import 'task_detail_screen.dart';
import 'categories_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fabAnimationController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasks = ref.watch(filteredTasksProvider);
    final categories = ref.watch(allCategoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final taskFilter = ref.watch(taskFilterProvider);
    final incompleteCount = ref.watch(incompleteTaskCountProvider);
    final overdueCount = ref.watch(overdueTaskCountProvider);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor:
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'TaskFlow',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CategoriesScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.category_rounded),
                tooltip: 'Categories',
              ),
              IconButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.settings_rounded),
                tooltip: 'Settings',
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Stats Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Tasks',
                      incompleteCount.toString(),
                      Icons.task_alt_rounded,
                      AppColors.primaryStart,
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Overdue',
                      overdueCount.toString(),
                      Icons.warning_amber_rounded,
                      overdueCount > 0 ? AppColors.error : AppColors.success,
                      isDark,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CustomSearchBar(
                controller: _searchController,
                onChanged: (value) {
                  ref.read(searchQueryProvider.notifier).state = value;
                },
                onFilterTap: () => _showFilterSheet(context, ref),
              ),
            ),
          ),

          // Category Filter
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  CategoryChip(
                    name: 'All',
                    color: AppColors.primaryStart,
                    isSelected: selectedCategory == null,
                    showIcon: false,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      ref.read(selectedCategoryProvider.notifier).state = null;
                    },
                  ),
                  const SizedBox(width: 8),
                  ...categories.map((category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CategoryChip(
                          name: category.name,
                          color: Color(category.colorValue),
                          isSelected: selectedCategory == category.id,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            ref.read(selectedCategoryProvider.notifier).state =
                                selectedCategory == category.id
                                    ? null
                                    : category.id;
                          },
                        ),
                      )),
                ],
              ),
            ),
          ),

          // Filter Tabs
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterTab(
                    'Active',
                    TaskFilter.active,
                    taskFilter == TaskFilter.active,
                    isDark,
                    ref,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterTab(
                    'Completed',
                    TaskFilter.completed,
                    taskFilter == TaskFilter.completed,
                    isDark,
                    ref,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterTab(
                    'All',
                    TaskFilter.all,
                    taskFilter == TaskFilter.all,
                    isDark,
                    ref,
                  ),
                ],
              ),
            ),
          ),

          // Task List
          if (tasks.isEmpty)
            SliverFillRemaining(
              child: EmptyState(
                title: _getEmptyStateTitle(taskFilter),
                subtitle: _getEmptyStateSubtitle(taskFilter),
                icon: taskFilter == TaskFilter.completed
                    ? Icons.task_alt_rounded
                    : Icons.inbox_rounded,
                action: taskFilter != TaskFilter.completed
                    ? ElevatedButton.icon(
                        onPressed: () => _showAddTaskSheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Task'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryStart,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      )
                    : null,
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = tasks[index];
                  return TaskCard(
                    task: task,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(taskId: task.id),
                        ),
                      );
                    },
                  );
                },
                childCount: tasks.length,
              ),
            ),

          // Bottom padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimationController,
        child: FloatingActionButton.extended(
          onPressed: () => _showAddTaskSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Task'),
          backgroundColor: AppColors.primaryStart,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(isDark ? 0.2 : 0.1),
            color.withOpacity(isDark ? 0.1 : 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: color.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(
    String label,
    TaskFilter filter,
    bool isSelected,
    bool isDark,
    WidgetRef ref,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        ref.read(taskFilterProvider.notifier).state = filter;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryStart
              : (isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  String _getEmptyStateTitle(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.active:
        return 'All caught up!';
      case TaskFilter.completed:
        return 'No completed tasks';
      case TaskFilter.all:
        return 'No tasks yet';
    }
  }

  String _getEmptyStateSubtitle(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.active:
        return 'You have no active tasks. Tap below to add one.';
      case TaskFilter.completed:
        return 'Complete some tasks and they will appear here.';
      case TaskFilter.all:
        return 'Start by adding your first task.';
    }
  }

  void _showAddTaskSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 50,
        ),
        child: const AddTaskScreen(),
      ),
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sortOption = ref.read(sortOptionProvider);

    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.2)
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Sort By',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 16),
                ...SortOption.values.map((option) {
                  final isSelected = sortOption == option;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      _getSortIcon(option),
                      color: isSelected
                          ? AppColors.primaryStart
                          : (isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight),
                    ),
                    title: Text(_getSortLabel(option)),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryStart,
                          )
                        : null,
                    onTap: () {
                      ref.read(sortOptionProvider.notifier).state = option;
                      Navigator.of(context).pop();
                    },
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _getSortIcon(SortOption option) {
    switch (option) {
      case SortOption.dueDate:
        return Icons.calendar_today_rounded;
      case SortOption.priority:
        return Icons.flag_rounded;
      case SortOption.createdAt:
        return Icons.access_time_rounded;
      case SortOption.alphabetical:
        return Icons.sort_by_alpha_rounded;
    }
  }

  String _getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.dueDate:
        return 'Due Date';
      case SortOption.priority:
        return 'Priority';
      case SortOption.createdAt:
        return 'Date Created';
      case SortOption.alphabetical:
        return 'Alphabetical';
    }
  }
}
