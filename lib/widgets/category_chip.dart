import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryChip extends StatelessWidget {
  final TodoCategory category;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showIcon;
  final bool compact;

  const CategoryChip({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
    this.showIcon = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 6 : 10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 12,
            vertical: compact ? 4 : 8,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? category.color.withOpacity(0.15)
                : isDark
                ? Colors.grey.shade800.withOpacity(0.5)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(compact ? 6 : 10),
            border: Border.all(
              color: isSelected ? category.color : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIcon) ...[
                Icon(
                  category.icon,
                  size: compact ? 14 : 16,
                  color: isSelected
                      ? category.color
                      : isDark
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                ),
                SizedBox(width: compact ? 4 : 6),
              ],
              Text(
                category.name,
                style: TextStyle(
                  fontSize: compact ? 11 : 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? category.color
                      : isDark
                      ? Colors.grey.shade300
                      : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PriorityIndicator extends StatelessWidget {
  final Priority priority;
  final bool showLabel;
  final double size;

  const PriorityIndicator({
    super.key,
    required this.priority,
    this.showLabel = false,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: priority.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(priority.icon, size: size * 0.7, color: priority.color),
        ),
        if (showLabel) ...[
          const SizedBox(width: 6),
          Text(
            priority.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: priority.color,
            ),
          ),
        ],
      ],
    );
  }
}
