import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';

// Theme mode provider
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system;
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance section
          _buildSectionHeader('Appearance', isDark),
          const SizedBox(height: 12),
          _buildCard(
            isDark,
            child: Column(
              children: [
                _buildThemeOption(
                  context,
                  ref,
                  'System',
                  'Follow system theme',
                  Icons.brightness_auto_rounded,
                  ThemeMode.system,
                  themeMode == ThemeMode.system,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildThemeOption(
                  context,
                  ref,
                  'Light',
                  'Always use light theme',
                  Icons.light_mode_rounded,
                  ThemeMode.light,
                  themeMode == ThemeMode.light,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildThemeOption(
                  context,
                  ref,
                  'Dark',
                  'Always use dark theme',
                  Icons.dark_mode_rounded,
                  ThemeMode.dark,
                  themeMode == ThemeMode.dark,
                  isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // About section
          _buildSectionHeader('About', isDark),
          const SizedBox(height: 12),
          _buildCard(
            isDark,
            child: Column(
              children: [
                _buildInfoRow(
                  'Version',
                  '1.0.0',
                  Icons.info_outline_rounded,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildInfoRow(
                  'Developer',
                  'TaskFlow Team',
                  Icons.code_rounded,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildInfoRow(
                  'Built with',
                  'Flutter & Dart',
                  Icons.favorite_rounded,
                  isDark,
                  valueColor: AppColors.error,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Actions section
          _buildSectionHeader('Data', isDark),
          const SizedBox(height: 12),
          _buildCard(
            isDark,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.delete_sweep_rounded,
                  color: AppColors.warning,
                  size: 22,
                ),
              ),
              title: Text(
                'Clear Completed Tasks',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              subtitle: Text(
                'Remove all completed tasks',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
              onTap: () => _showClearConfirmation(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color:
              isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildCard(bool isDark, {required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200,
        ),
      ),
      child: child,
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      indent: 60,
      color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade200,
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    WidgetRef ref,
    String title,
    String subtitle,
    IconData icon,
    ThemeMode mode,
    bool isSelected,
    bool isDark,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryStart.withOpacity(0.15)
              : (isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isSelected
              ? AppColors.primaryStart
              : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
          size: 22,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 13,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check_circle_rounded,
              color: AppColors.primaryStart,
            )
          : null,
      onTap: () {
        ref.read(themeModeProvider.notifier).state = mode;
      },
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon,
    bool isDark, {
    Color? valueColor,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: valueColor ??
              (isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight),
          size: 22,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
        ),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 14,
          color: valueColor ??
              (isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight),
        ),
      ),
    );
  }

  void _showClearConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Completed Tasks'),
        content: const Text(
          'Are you sure you want to remove all completed tasks? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement clear completed tasks
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Completed tasks cleared'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
