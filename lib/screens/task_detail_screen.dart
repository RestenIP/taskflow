import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../models/priority.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../theme/app_colors.dart';
import 'add_task_screen.dart';

class TaskDetailScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasks = ref.watch(allTasksProvider);
    final task = tasks.where((t) => t.id == taskId).firstOrNull;

    if (task == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Task'),
        ),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    final category = task.categoryId != null
        ? ref.watch(categoryByIdProvider(task.categoryId!))
        : null;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            onPressed: () => _editTask(context, task),
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            onPressed: () => _deleteTask(context, ref, task),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status card
            _buildStatusCard(context, ref, task, isDark),
            const SizedBox(height: 20),

            // Title section
            _buildSection(
              context,
              isDark,
              icon: Icons.title_rounded,
              title: 'Title',
              child: Text(
                task.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                  decoration:
                      task.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
            ),

            if (task.description?.isNotEmpty == true) ...[
              const SizedBox(height: 16),
              _buildSection(
                context,
                isDark,
                icon: Icons.notes_rounded,
                title: 'Description',
                child: Text(
                  task.description!,
                  style: TextStyle(
                    fontSize: 15,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),
            _buildSection(
              context,
              isDark,
              icon: Icons.flag_rounded,
              title: 'Priority',
              child: _buildPriorityChip(task, isDark),
            ),

            if (category != null) ...[
              const SizedBox(height: 16),
              _buildSection(
                context,
                isDark,
                icon: Icons.category_rounded,
                title: 'Category',
                child: _buildCategoryChip(category, isDark),
              ),
            ],

            if (task.dueDate != null) ...[
              const SizedBox(height: 16),
              _buildSection(
                context,
                isDark,
                icon: Icons.calendar_today_rounded,
                title: 'Due Date',
                child: _buildDueDate(task, isDark),
              ),
            ],

            const SizedBox(height: 16),
            _buildSection(
              context,
              isDark,
              icon: Icons.access_time_rounded,
              title: 'Created',
              child: Text(
                DateFormat('EEEE, MMMM d, yyyy • h:mm a')
                    .format(task.createdAt),
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ),

            if (task.completedAt != null) ...[
              const SizedBox(height: 16),
              _buildSection(
                context,
                isDark,
                icon: Icons.check_circle_rounded,
                title: 'Completed',
                child: Text(
                  DateFormat('EEEE, MMMM d, yyyy • h:mm a')
                      .format(task.completedAt!),
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              ref.read(allTasksProvider.notifier).toggleCompletion(task.id);
            },
            icon: Icon(
              task.isCompleted
                  ? Icons.replay_rounded
                  : Icons.check_circle_rounded,
            ),
            label: Text(task.isCompleted ? 'Mark as Incomplete' : 'Complete Task'),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  task.isCompleted ? AppColors.warning : AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    WidgetRef ref,
    Task task,
    bool isDark,
  ) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (task.isCompleted) {
      statusColor = AppColors.success;
      statusText = 'Completed';
      statusIcon = Icons.check_circle_rounded;
    } else if (task.isOverdue) {
      statusColor = AppColors.error;
      statusText = 'Overdue';
      statusIcon = Icons.warning_rounded;
    } else if (task.isDueToday) {
      statusColor = AppColors.warning;
      statusText = 'Due Today';
      statusIcon = Icons.today_rounded;
    } else {
      statusColor = AppColors.info;
      statusText = 'In Progress';
      statusIcon = Icons.pending_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withOpacity(0.15),
            statusColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              statusIcon,
              color: statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  task.isCompleted
                      ? 'Great work!'
                      : (task.isOverdue
                          ? 'This task needs attention'
                          : 'Keep going!'),
                  style: TextStyle(
                    fontSize: 13,
                    color: statusColor.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildPriorityChip(Task task, bool isDark) {
    Color color;
    String label;
    IconData icon;

    switch (task.priority) {
      case Priority.high:
        color = AppColors.priorityHigh;
        label = 'High Priority';
        icon = Icons.keyboard_double_arrow_up_rounded;
        break;
      case Priority.medium:
        color = AppColors.priorityMedium;
        label = 'Medium Priority';
        icon = Icons.remove_rounded;
        break;
      case Priority.low:
        color = AppColors.priorityLow;
        label = 'Low Priority';
        icon = Icons.keyboard_double_arrow_down_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(Category category, bool isDark) {
    final color = Color(category.colorValue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            category.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDueDate(Task task, bool isDark) {
    Color color;
    if (task.isOverdue) {
      color = AppColors.error;
    } else if (task.isDueToday) {
      color = AppColors.warning;
    } else {
      color = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    }

    return Text(
      DateFormat('EEEE, MMMM d, yyyy').format(task.dueDate!),
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
  }

  void _editTask(BuildContext context, Task task) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 50,
        ),
        child: AddTaskScreen(task: task),
      ),
    );
  }

  void _deleteTask(BuildContext context, WidgetRef ref, Task task) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(allTasksProvider.notifier).deleteTask(task.id);
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
