import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/category.dart';
import 'category_chip.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    count: provider.totalTodos,
                    isSelected: provider.filter == TodoFilter.all,
                    onTap: () => provider.setFilter(TodoFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Active',
                    count: provider.activeTodos,
                    isSelected: provider.filter == TodoFilter.active,
                    onTap: () => provider.setFilter(TodoFilter.active),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Completed',
                    count: provider.completedTodos,
                    isSelected: provider.filter == TodoFilter.completed,
                    onTap: () => provider.setFilter(TodoFilter.completed),
                  ),
                  if (provider.overdueTodos > 0) ...[
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Overdue',
                      count: provider.overdueTodos,
                      isSelected: false,
                      isWarning: true,
                      onTap: () {},
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Category filter
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  CategoryChip(
                    category: TodoCategory.other,
                    isSelected: provider.categoryFilter == null,
                    onTap: () => provider.setCategoryFilter(null),
                    showIcon: false,
                    compact: true,
                  ),
                  const SizedBox(width: 8),
                  ...TodoCategory.values
                      .where((c) => c != TodoCategory.other)
                      .map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            category: category,
                            isSelected: provider.categoryFilter == category,
                            onTap: () => provider.setCategoryFilter(
                              provider.categoryFilter == category
                                  ? null
                                  : category,
                            ),
                            compact: true,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final bool isWarning;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    this.isWarning = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final warningColor = const Color(0xFFEF4444);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryColor.withOpacity(0.15)
                : isWarning
                ? warningColor.withOpacity(0.1)
                : isDark
                ? Colors.grey.shade800.withOpacity(0.5)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? primaryColor
                  : isWarning
                  ? warningColor
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? primaryColor
                      : isWarning
                      ? warningColor
                      : isDark
                      ? Colors.grey.shade300
                      : Colors.grey.shade700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? primaryColor.withOpacity(0.2)
                      : isWarning
                      ? warningColor.withOpacity(0.2)
                      : isDark
                      ? Colors.grey.shade700
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? primaryColor
                        : isWarning
                        ? warningColor
                        : isDark
                        ? Colors.grey.shade300
                        : Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SortDropdown extends StatelessWidget {
  const SortDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<TodoProvider>(
      builder: (context, provider, _) {
        return PopupMenuButton<TodoSort>(
          initialValue: provider.sort,
          onSelected: (sort) => provider.setSort(sort),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sort,
                  size: 18,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  _getSortLabel(provider.sort),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ],
            ),
          ),
          itemBuilder: (context) => [
            _buildSortItem(
              TodoSort.dateCreated,
              'Date Created',
              Icons.schedule,
            ),
            _buildSortItem(TodoSort.dueDate, 'Due Date', Icons.event),
            _buildSortItem(TodoSort.priority, 'Priority', Icons.flag),
            _buildSortItem(
              TodoSort.alphabetical,
              'Alphabetical',
              Icons.sort_by_alpha,
            ),
          ],
        );
      },
    );
  }

  PopupMenuItem<TodoSort> _buildSortItem(
    TodoSort sort,
    String label,
    IconData icon,
  ) {
    return PopupMenuItem(
      value: sort,
      child: Row(
        children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)],
      ),
    );
  }

  String _getSortLabel(TodoSort sort) {
    switch (sort) {
      case TodoSort.dateCreated:
        return 'Created';
      case TodoSort.dueDate:
        return 'Due Date';
      case TodoSort.priority:
        return 'Priority';
      case TodoSort.alphabetical:
        return 'A-Z';
    }
  }
}
