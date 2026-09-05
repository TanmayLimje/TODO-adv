import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/hero_header.dart';
import '../widgets/animated_stat_card.dart';
import '../widgets/streak_counter.dart';
import '../widgets/weekly_heatmap.dart';
import '../widgets/achievement_badge.dart';
import '../widgets/statistics_card.dart';
import '../widgets/animated_list_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      body: Consumer<TodoProvider>(
        builder: (context, provider, _) {
          // Calculate statistics
          final totalCompleted = provider.completedTodos;
          final completionData = _getCompletionData(provider);
          final streak = _calculateStreak(provider);

          return CustomScrollView(
            slivers: [
              // Hero header
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: _StatsHeroHeader(
                    totalTasks: provider.totalTodos,
                    completedTasks: provider.completedTodos,
                    completionRate: provider.completionRate,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                ),
              ),

              // Quick stats grid
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWideScreen ? 4 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: isWideScreen ? 1.3 : 1.1,
                  ),
                  delegate: SliverChildListDelegate([
                    AnimatedStatCard(
                      title: 'Total Tasks',
                      value: provider.totalTodos,
                      icon: Icons.list_alt,
                      color: Theme.of(context).colorScheme.primary,
                      index: 0,
                    ),
                    AnimatedStatCard(
                      title: 'Completed',
                      value: provider.completedTodos,
                      icon: Icons.check_circle_outline,
                      color: AppColors.success,
                      subtitle: '+${_getCompletedToday(provider)} today',
                      index: 1,
                    ),
                    AnimatedStatCard(
                      title: 'Active',
                      value: provider.activeTodos,
                      icon: Icons.pending_actions,
                      color: AppColors.info,
                      index: 2,
                    ),
                    AnimatedStatCard(
                      title: 'Overdue',
                      value: provider.overdueTodos,
                      icon: Icons.warning_amber,
                      color: AppColors.error,
                      index: 3,
                    ),
                  ]),
                ),
              ),

              // Streak counter
              SliverToBoxAdapter(
                child: AnimatedListItem(
                  index: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: StreakCounter(
                      currentStreak: streak['current']!,
                      bestStreak: streak['best']!,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Weekly heatmap
              SliverToBoxAdapter(
                child: AnimatedListItem(
                  index: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: WeeklyHeatmap(
                      completionData: completionData,
                      weeks: 8,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // Section: Completion Rate
              SliverToBoxAdapter(
                child: AnimatedListItem(
                  index: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _AnimatedCompletionCard(
                      completionRate: provider.completionRate,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Charts row
              if (isWideScreen)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AnimatedListItem(
                            index: 3,
                            child: CategoryDistributionCard(
                              todosByCategory: provider.todosByCategory,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AnimatedListItem(
                            index: 4,
                            child: PriorityDistributionCard(
                              todosByPriority: provider.todosByPriority,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      AnimatedListItem(
                        index: 3,
                        child: CategoryDistributionCard(
                          todosByCategory: provider.todosByCategory,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedListItem(
                        index: 4,
                        child: PriorityDistributionCard(
                          todosByPriority: provider.todosByPriority,
                        ),
                      ),
                    ]),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // Achievements section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Achievements',
                    style: AppTypography.headlineMedium(
                      isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: AnimatedListItem(
                    index: 5,
                    child: AchievementsGrid(
                      crossAxisCount: isWideScreen ? 4 : 3,
                      achievements: TodoAchievements.getAchievements(
                        totalCompleted: totalCompleted,
                        currentStreak: streak['current']!,
                        bestStreak: streak['best']!,
                        highPriorityCompleted: _getHighPriorityCompleted(
                          provider,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Due today section
              if (provider.dueTodayTodos > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: AnimatedListItem(
                      index: 6,
                      child: _DueTodayCard(count: provider.dueTodayTodos),
                    ),
                  ),
                ),

              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }

  Map<DateTime, int> _getCompletionData(TodoProvider provider) {
    final data = <DateTime, int>{};
    for (final todo in provider.allTodos) {
      if (todo.isCompleted) {
        final date = DateTime(
          todo.createdAt.year,
          todo.createdAt.month,
          todo.createdAt.day,
        );
        data[date] = (data[date] ?? 0) + 1;
      }
    }
    return data;
  }

  Map<String, int> _calculateStreak(TodoProvider provider) {
    // For demo purposes, calculate based on recent completions
    // In a real app, you'd track this properly
    final completionData = _getCompletionData(provider);
    int currentStreak = 0;
    int bestStreak = 0;
    int tempStreak = 0;

    final today = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final date = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: i));

      if (completionData.containsKey(date) && completionData[date]! > 0) {
        if (i == 0 || (i == 1 && currentStreak == 0)) {
          currentStreak++;
        }
        tempStreak++;
      } else {
        if (tempStreak > bestStreak) bestStreak = tempStreak;
        tempStreak = 0;
      }
    }

    if (tempStreak > bestStreak) bestStreak = tempStreak;
    if (currentStreak > bestStreak) bestStreak = currentStreak;

    return {
      'current': currentStreak,
      'best': bestStreak > 0 ? bestStreak : currentStreak,
    };
  }

  int _getCompletedToday(TodoProvider provider) {
    final today = DateTime.now();
    return provider.allTodos.where((todo) {
      return todo.isCompleted &&
          todo.createdAt.year == today.year &&
          todo.createdAt.month == today.month &&
          todo.createdAt.day == today.day;
    }).length;
  }

  int _getHighPriorityCompleted(TodoProvider provider) {
    return provider.allTodos.where((todo) {
      return todo.isCompleted && todo.priority.name.toLowerCase() == 'high';
    }).length;
  }
}

/// Custom hero header for statistics screen
class _StatsHeroHeader extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final double completionRate;
  final VoidCallback? onBack;

  const _StatsHeroHeader({
    required this.totalTasks,
    required this.completedTasks,
    required this.completionRate,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = [
      Theme.of(context).colorScheme.primary,
      Theme.of(context).colorScheme.secondary,
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          // Back button and title
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: onBack,
              ),
              const SizedBox(width: 8),
              Text(
                'Statistics',
                style: AppTypography.headlineMedium(Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stats summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _HeroStat(
                label: 'Total',
                value: '$totalTasks',
                icon: Icons.list_alt,
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withOpacity(0.3),
              ),
              _HeroStat(
                label: 'Done',
                value: '$completedTasks',
                icon: Icons.check_circle,
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withOpacity(0.3),
              ),
              _HeroStat(
                label: 'Rate',
                value: '${(completionRate * 100).toInt()}%',
                icon: Icons.pie_chart,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HeroStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
        const SizedBox(height: 8),
        Text(value, style: AppTypography.headlineLarge(Colors.white)),
        Text(
          label,
          style: AppTypography.labelSmall(Colors.white.withOpacity(0.8)),
        ),
      ],
    );
  }
}

/// Animated completion rate card
class _AnimatedCompletionCard extends StatelessWidget {
  final double completionRate;

  const _AnimatedCompletionCard({required this.completionRate});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final percentage = (completionRate * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          // Animated progress ring
          AnimatedProgressRing(
            progress: completionRate,
            color: completionRate == 1.0 ? AppColors.success : primaryColor,
            size: 90,
            strokeWidth: 8,
            child: Text(
              '$percentage%',
              style: AppTypography.headlineMedium(
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completion Rate',
                  style: AppTypography.titleLarge(
                    isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                _buildProgressIndicator(percentage),
                const SizedBox(height: 8),
                Text(
                  _getMessage(percentage),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(int percentage) {
    final color = percentage >= 80
        ? AppColors.success
        : percentage >= 50
        ? AppColors.warning
        : AppColors.error;

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          percentage >= 80
              ? 'Excellent!'
              : percentage >= 50
              ? 'Good progress'
              : 'Keep going!',
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }

  String _getMessage(int percentage) {
    if (percentage >= 80) {
      return "Amazing work! You're crushing your goals!";
    } else if (percentage >= 50) {
      return 'Good progress! Keep up the momentum.';
    } else {
      return "Every task completed is a step forward!";
    }
  }
}

/// Due today notification card
class _DueTodayCard extends StatelessWidget {
  final int count;

  const _DueTodayCard({required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withOpacity(0.1),
            AppColors.warning.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.today, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Due Today',
                  style: AppTypography.titleMedium(
                    isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  '$count task${count > 1 ? 's' : ''} remaining',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: AppColors.warning, size: 18),
        ],
      ),
    );
  }
}
