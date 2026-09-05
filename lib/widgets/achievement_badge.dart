import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Achievement badge widget with unlock animation
class AchievementBadge extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final bool showAnimation;

  const AchievementBadge({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isUnlocked = false,
    this.unlockedAt,
    this.showAnimation = false,
  });

  @override
  State<AchievementBadge> createState() => _AchievementBadgeState();
}

class _AchievementBadgeState extends State<AchievementBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    if (widget.showAnimation) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _controller.forward();
      });
    } else if (widget.isUnlocked) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!widget.isUnlocked) {
      return _buildLockedBadge(isDark);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value * 3.14159,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color.withOpacity(0.1),
                    widget.color.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.color.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(_glowAnimation.value * 0.3),
                    blurRadius: 20,
                    spreadRadius: _glowAnimation.value * 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Badge icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [widget.color, widget.color.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    widget.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLockedBadge(bool isDark) {
    return Opacity(
      opacity: 0.5,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_outline,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              widget.description,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade400,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Common achievements for the todo app
class TodoAchievements {
  static List<Achievement> getAchievements({
    required int totalCompleted,
    required int currentStreak,
    required int bestStreak,
    required int highPriorityCompleted,
  }) {
    return [
      Achievement(
        id: 'first_task',
        title: 'Getting Started',
        description: 'Complete your first task',
        icon: Icons.star_outline,
        color: Colors.amber,
        isUnlocked: totalCompleted >= 1,
      ),
      Achievement(
        id: '10_tasks',
        title: 'On a Roll',
        description: 'Complete 10 tasks',
        icon: Icons.trending_up,
        color: AppColors.success,
        isUnlocked: totalCompleted >= 10,
      ),
      Achievement(
        id: '50_tasks',
        title: 'Productivity Pro',
        description: 'Complete 50 tasks',
        icon: Icons.emoji_events,
        color: Colors.purple,
        isUnlocked: totalCompleted >= 50,
      ),
      Achievement(
        id: '100_tasks',
        title: 'Century Club',
        description: 'Complete 100 tasks',
        icon: Icons.workspace_premium,
        color: Colors.deepOrange,
        isUnlocked: totalCompleted >= 100,
      ),
      Achievement(
        id: '3_day_streak',
        title: 'Consistent',
        description: '3-day completion streak',
        icon: Icons.local_fire_department,
        color: Colors.orange,
        isUnlocked: bestStreak >= 3,
      ),
      Achievement(
        id: '7_day_streak',
        title: 'Week Warrior',
        description: '7-day completion streak',
        icon: Icons.whatshot,
        color: Colors.red,
        isUnlocked: bestStreak >= 7,
      ),
      Achievement(
        id: 'priority_master',
        title: 'Priority Master',
        description: 'Complete 10 high priority tasks',
        icon: Icons.priority_high,
        color: AppColors.error,
        isUnlocked: highPriorityCompleted >= 10,
      ),
    ];
  }
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isUnlocked;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.isUnlocked = false,
  });
}

/// Grid display of achievements
class AchievementsGrid extends StatelessWidget {
  final List<Achievement> achievements;
  final int crossAxisCount;

  const AchievementsGrid({
    super.key,
    required this.achievements,
    this.crossAxisCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final achievement = achievements[index];
        return AchievementBadge(
          title: achievement.title,
          description: achievement.description,
          icon: achievement.icon,
          color: achievement.color,
          isUnlocked: achievement.isUnlocked,
        );
      },
    );
  }
}
