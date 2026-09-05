import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'floating_particles.dart';

/// Immersive hero header with time-of-day gradients and animated elements
/// Inspired by Wonderous app's visual storytelling approach
class HeroHeader extends StatelessWidget {
  /// Number of active tasks to display
  final int activeTasks;

  /// Number of completed tasks today
  final int completedToday;

  /// User's name (optional, for personalized greeting)
  final String? userName;

  /// Callback when user taps on the statistics area
  final VoidCallback? onStatsTap;

  /// Whether to show particles animation
  final bool showParticles;

  /// Custom height (defaults to 200)
  final double height;

  const HeroHeader({
    super.key,
    required this.activeTasks,
    this.completedToday = 0,
    this.userName,
    this.onStatsTap,
    this.showParticles = true,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = AppColors.getTimeOfDayGradient(vibrant: true);
    final greeting = AppColors.getTimeOfDayGreeting();

    // Determine text color based on gradient brightness
    final textColor = _isLightGradient(gradientColors)
        ? AppColors.textPrimaryLight
        : Colors.white;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark ? AppColors.nightGradientVibrant : gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? gradientColors.last : gradientColors.first)
                .withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Animated particles background
          if (showParticles)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                child: FloatingParticles(
                  particleCount: 20,
                  colors: [
                    Colors.white.withOpacity(0.8),
                    gradientColors.first.withOpacity(0.6),
                    gradientColors.last.withOpacity(0.6),
                  ],
                  maxOpacity: 0.5,
                  minSize: 3,
                  maxSize: 8,
                ),
              ),
            ),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(),

                // Greeting text
                Text(
                  greeting,
                  style: AppTypography.bodyMedium(textColor.withOpacity(0.9)),
                ),
                const SizedBox(height: 4),

                // Main title
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        userName != null
                            ? 'Hello, $userName!'
                            : _getMotivationalMessage(),
                        style: AppTypography.headlineLarge(textColor),
                      ),
                    ),
                    // App logo
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: textColor,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stats row
                GestureDetector(
                  onTap: onStatsTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(isDark ? 0.1 : 0.25),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StatItem(
                          icon: Icons.pending_actions,
                          value: activeTasks.toString(),
                          label: 'Active',
                          textColor: textColor,
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          color: textColor.withOpacity(0.3),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        _StatItem(
                          icon: Icons.check_circle,
                          value: completedToday.toString(),
                          label: 'Done today',
                          textColor: textColor,
                        ),
                        if (onStatsTap != null) ...[
                          const SizedBox(width: 12),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: textColor.withOpacity(0.7),
                            size: 14,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isLightGradient(List<Color> colors) {
    // Check if first color is light (morning/afternoon gradients)
    final luminance = colors.first.computeLuminance();
    return luminance > 0.5;
  }

  String _getMotivationalMessage() {
    final hour = DateTime.now().hour;
    final messages = {
      'morning': [
        'Ready to be productive?',
        'Start your day strong!',
        'Make today count!',
      ],
      'afternoon': [
        'Keep up the momentum!',
        'Stay focused!',
        "You're doing great!",
      ],
      'evening': ['Wrapping up the day?', 'Almost there!', 'Finish strong!'],
      'night': [
        'Planning for tomorrow?',
        'Time to wind down.',
        'Get some rest soon!',
      ],
    };

    String period;
    if (hour >= 5 && hour < 12) {
      period = 'morning';
    } else if (hour >= 12 && hour < 17) {
      period = 'afternoon';
    } else if (hour >= 17 && hour < 21) {
      period = 'evening';
    } else {
      period = 'night';
    }

    final periodMessages = messages[period]!;
    return periodMessages[DateTime.now().day % periodMessages.length];
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color textColor;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: textColor.withOpacity(0.9), size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AppTypography.titleLarge(
                textColor,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: AppTypography.labelSmall(textColor.withOpacity(0.8)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Compact version of the hero header for scrolled state
class CompactHeroHeader extends StatelessWidget {
  final String title;
  final int activeTasks;
  final VoidCallback? onMenuTap;

  const CompactHeroHeader({
    super.key,
    required this.title,
    required this.activeTasks,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradientColors = AppColors.getTimeOfDayGradient(vibrant: true);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.titleMedium(Colors.white)),
                  Text(
                    '$activeTasks active tasks',
                    style: AppTypography.labelSmall(
                      Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (onMenuTap != null)
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onPressed: onMenuTap,
              ),
          ],
        ),
      ),
    );
  }
}

/// Daily motivational quote widget
class MotivationalQuote extends StatelessWidget {
  final Color? textColor;

  const MotivationalQuote({super.key, this.textColor});

  static const List<String> _quotes = [
    "The secret of getting ahead is getting started.",
    "Focus on being productive instead of busy.",
    "Small progress is still progress.",
    "Done is better than perfect.",
    "Your future is created by what you do today.",
    "Start where you are. Use what you have. Do what you can.",
    "The only way to do great work is to love what you do.",
  ];

  @override
  Widget build(BuildContext context) {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year))
        .inDays;
    final quote = _quotes[dayOfYear % _quotes.length];
    final color = textColor ?? Theme.of(context).textTheme.bodyMedium?.color;

    return Text(
      '"$quote"',
      style: AppTypography.quote(color ?? Colors.grey).copyWith(fontSize: 14),
      textAlign: TextAlign.center,
    );
  }
}
