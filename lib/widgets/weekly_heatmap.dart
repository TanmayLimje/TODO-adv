import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// GitHub-style contribution heatmap showing task completion
class WeeklyHeatmap extends StatefulWidget {
  /// Map of date to completion count
  final Map<DateTime, int> completionData;

  /// Number of weeks to show
  final int weeks;

  /// Maximum value for color scaling (auto-calculated if null)
  final int? maxValue;

  /// Color for completed cells
  final Color? activeColor;

  /// Whether to show day labels
  final bool showDayLabels;

  /// Whether to show month labels
  final bool showMonthLabels;

  /// Cell size
  final double cellSize;

  /// Cell spacing
  final double cellSpacing;

  const WeeklyHeatmap({
    super.key,
    required this.completionData,
    this.weeks = 12,
    this.maxValue,
    this.activeColor,
    this.showDayLabels = true,
    this.showMonthLabels = true,
    this.cellSize = 14,
    this.cellSpacing = 3,
  });

  @override
  State<WeeklyHeatmap> createState() => _WeeklyHeatmapState();
}

class _WeeklyHeatmapState extends State<WeeklyHeatmap>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        widget.activeColor ?? Theme.of(context).colorScheme.primary;
    final emptyColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    // Calculate the max value for color intensity
    final maxVal =
        widget.maxValue ??
        (widget.completionData.values.isEmpty
            ? 1
            : widget.completionData.values.reduce((a, b) => a > b ? a : b));

    // Generate grid data
    final today = DateTime.now();
    final startDate = today.subtract(Duration(days: widget.weeks * 7 - 1));

    // Build weeks
    List<List<DateTime>> weeks = [];
    DateTime current = startDate;

    // Align to start of week (Sunday)
    while (current.weekday != DateTime.sunday) {
      current = current.subtract(const Duration(days: 1));
    }

    while (current.isBefore(today) || current.isAtSameMomentAs(today)) {
      List<DateTime> week = [];
      for (int i = 0; i < 7; i++) {
        week.add(current);
        current = current.add(const Duration(days: 1));
      }
      weeks.add(week);
      if (weeks.length >= widget.weeks) break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.calendar_today, color: baseColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const Spacer(),
              // Legend
              ..._buildLegend(emptyColor, baseColor),
            ],
          ),
          const SizedBox(height: 16),

          // Heatmap grid
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Day labels
              if (widget.showDayLabels)
                Column(
                  children: [
                    SizedBox(height: widget.cellSize + widget.cellSpacing),
                    _dayLabel('Mon'),
                    SizedBox(height: widget.cellSize + widget.cellSpacing),
                    _dayLabel('Wed'),
                    SizedBox(height: widget.cellSize + widget.cellSpacing),
                    _dayLabel('Fri'),
                  ],
                ),
              if (widget.showDayLabels) const SizedBox(width: 8),

              // Grid
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: weeks.asMap().entries.map((weekEntry) {
                      final weekIndex = weekEntry.key;
                      final week = weekEntry.value;

                      return Padding(
                        padding: EdgeInsets.only(right: widget.cellSpacing),
                        child: Column(
                          children: week.asMap().entries.map((dayEntry) {
                            final dayIndex = dayEntry.key;
                            final date = dayEntry.value;
                            final normalizedDate = DateTime(
                              date.year,
                              date.month,
                              date.day,
                            );
                            final count =
                                widget.completionData[normalizedDate] ?? 0;
                            final intensity = maxVal > 0 ? count / maxVal : 0.0;
                            final isFuture = date.isAfter(today);

                            // Calculate animation delay
                            final totalCells = widget.weeks * 7;
                            final cellIndex = weekIndex * 7 + dayIndex;
                            final delay = cellIndex / totalCells;

                            return _AnimatedCell(
                              controller: _controller,
                              delay: delay,
                              size: widget.cellSize,
                              margin: widget.cellSpacing / 2,
                              color: isFuture
                                  ? emptyColor.withOpacity(0.3)
                                  : _getColorForIntensity(
                                      intensity,
                                      emptyColor,
                                      baseColor,
                                    ),
                              tooltip: _getTooltip(date, count),
                            );
                          }).toList(),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayLabel(String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: widget.cellSize,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
      ),
    );
  }

  List<Widget> _buildLegend(Color emptyColor, Color activeColor) {
    return [
      Text(
        'Less',
        style: TextStyle(
          fontSize: 10,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
      ),
      const SizedBox(width: 4),
      ...[0.0, 0.25, 0.5, 0.75, 1.0].map((intensity) {
        return Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: _getColorForIntensity(intensity, emptyColor, activeColor),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
      const SizedBox(width: 4),
      Text(
        'More',
        style: TextStyle(
          fontSize: 10,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
      ),
    ];
  }

  Color _getColorForIntensity(
    double intensity,
    Color emptyColor,
    Color baseColor,
  ) {
    if (intensity <= 0) return emptyColor;
    if (intensity <= 0.25) return baseColor.withOpacity(0.3);
    if (intensity <= 0.5) return baseColor.withOpacity(0.5);
    if (intensity <= 0.75) return baseColor.withOpacity(0.75);
    return baseColor;
  }

  String _getTooltip(DateTime date, int count) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '$count tasks on ${months[date.month - 1]} ${date.day}';
  }
}

class _AnimatedCell extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final double size;
  final double margin;
  final Color color;
  final String tooltip;

  const _AnimatedCell({
    required this.controller,
    required this.delay,
    required this.size,
    required this.margin,
    required this.color,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay * 0.7,
        delay * 0.7 + 0.3,
        curve: Curves.easeOutCubic,
      ),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.scale(
          scale: animation.value,
          child: Opacity(opacity: animation.value, child: child),
        );
      },
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: size,
          height: size,
          margin: EdgeInsets.all(margin),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

/// Compact 7-day activity view
class WeeklyActivityBar extends StatelessWidget {
  final Map<DateTime, int> completionData;
  final Color? activeColor;
  final double height;

  const WeeklyActivityBar({
    super.key,
    required this.completionData,
    this.activeColor,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = activeColor ?? Theme.of(context).colorScheme.primary;
    final today = DateTime.now();
    final days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    // Get last 7 days
    final weekData = List.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      return completionData[normalizedDate] ?? 0;
    });

    final maxVal = weekData.reduce((a, b) => a > b ? a : b);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(7, (index) {
        final count = weekData[index];
        final intensity = maxVal > 0 ? count / maxVal : 0.0;
        final dayOfWeek = (today.weekday - 6 + index) % 7;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: height,
              decoration: BoxDecoration(
                color: intensity > 0
                    ? baseColor.withOpacity(0.2 + intensity * 0.8)
                    : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: count > 0
                    ? Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: intensity > 0.5
                              ? Colors.white
                              : (isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              days[dayOfWeek],
              style: TextStyle(
                fontSize: 10,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
            ),
          ],
        );
      }),
    );
  }
}
