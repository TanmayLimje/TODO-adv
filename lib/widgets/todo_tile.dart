import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../models/category.dart';
import '../models/subtask.dart';
import '../providers/todo_provider.dart';
import 'category_chip.dart';

class TodoTile extends StatefulWidget {
  final Todo todo;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const TodoTile({super.key, required this.todo, this.onTap, this.onEdit});

  @override
  State<TodoTile> createState() => _TodoTileState();
}

class _TodoTileState extends State<TodoTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todo = widget.todo;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) => _controller.reverse(),
        onTapCancel: () => _controller.reverse(),
        child: Dismissible(
          key: Key(todo.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) {
            context.read<TodoProvider>().deleteTodo(todo.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Todo deleted'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    context.read<TodoProvider>().addTodo(todo);
                  },
                ),
              ),
            );
          },
          background: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(
              Icons.delete_outline,
              color: Colors.white,
              size: 28,
            ),
          ),
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: InkWell(
              onTap: () {
                if (todo.subtasks.isNotEmpty || todo.description.isNotEmpty) {
                  setState(() => _isExpanded = !_isExpanded);
                }
                widget.onTap?.call();
              },
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: todo.isOverdue
                      ? Border.all(color: Colors.red.shade300, width: 1.5)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Checkbox
                        _AnimatedCheckbox(
                          isCompleted: todo.isCompleted,
                          color: todo.category.color,
                          onTap: () {
                            context.read<TodoProvider>().toggleTodoCompletion(
                              todo.id,
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      todo.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        decoration: todo.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: todo.isCompleted
                                            ? (isDark
                                                  ? Colors.grey.shade600
                                                  : Colors.grey.shade400)
                                            : null,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                    ),
                                    onPressed: widget.onEdit,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade400,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Chips row
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  CategoryChip(
                                    category: todo.category,
                                    compact: true,
                                    showIcon: true,
                                  ),
                                  PriorityIndicator(
                                    priority: todo.priority,
                                    size: 18,
                                  ),
                                  if (todo.dueDate != null)
                                    _DueDateChip(
                                      dueDate: todo.dueDate!,
                                      isOverdue: todo.isOverdue,
                                      isDueToday: todo.isDueToday,
                                    ),
                                  if (todo.subtasks.isNotEmpty)
                                    _SubtaskProgress(
                                      completed: todo.subtasks
                                          .where((s) => s.isCompleted)
                                          .length,
                                      total: todo.subtasks.length,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Expanded content
                    if (_isExpanded) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 200),
                          child: ScrollConfiguration(
                            behavior: ScrollConfiguration.of(
                              context,
                            ).copyWith(scrollbars: false),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (todo.description.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      todo.description,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isDark
                                            ? Colors.grey.shade400
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                  if (todo.subtasks.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    ...todo.subtasks.map(
                                      (subtask) => _SubtaskTile(
                                        todoId: todo.id,
                                        subtask: subtask,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedCheckbox extends StatelessWidget {
  final bool isCompleted;
  final Color color;
  final VoidCallback onTap;

  const _AnimatedCheckbox({
    required this.isCompleted,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: isCompleted ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCompleted ? color : Colors.grey.shade400,
            width: 2,
          ),
        ),
        child: isCompleted
            ? const Icon(Icons.check, size: 18, color: Colors.white)
            : null,
      ),
    );
  }
}

class _DueDateChip extends StatelessWidget {
  final DateTime dueDate;
  final bool isOverdue;
  final bool isDueToday;

  const _DueDateChip({
    required this.dueDate,
    required this.isOverdue,
    required this.isDueToday,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color backgroundColor;
    Color textColor;

    if (isOverdue) {
      backgroundColor = Colors.red.shade100;
      textColor = Colors.red.shade700;
    } else if (isDueToday) {
      backgroundColor = Colors.orange.shade100;
      textColor = Colors.orange.shade700;
    } else {
      backgroundColor = isDark ? Colors.grey.shade800 : Colors.grey.shade100;
      textColor = isDark ? Colors.grey.shade300 : Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_outlined, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            _formatDate(dueDate),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);

    if (targetDate == today) {
      return 'Today';
    } else if (targetDate == tomorrow) {
      return 'Tomorrow';
    } else {
      return DateFormat('MMM d').format(date);
    }
  }
}

class _SubtaskProgress extends StatelessWidget {
  final int completed;
  final int total;

  const _SubtaskProgress({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2,
              backgroundColor: isDark
                  ? Colors.grey.shade700
                  : Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress == 1.0
                    ? Colors.green
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$completed/$total',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtaskTile extends StatelessWidget {
  final String todoId;
  final Subtask subtask;

  const _SubtaskTile({required this.todoId, required this.subtask});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              context.read<TodoProvider>().toggleSubtask(todoId, subtask.id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: subtask.isCompleted
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: subtask.isCompleted
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,
                  width: 1.5,
                ),
              ),
              child: subtask.isCompleted
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              subtask.title,
              style: TextStyle(
                fontSize: 14,
                decoration: subtask.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
                color: subtask.isCompleted
                    ? (isDark ? Colors.grey.shade600 : Colors.grey.shade400)
                    : null,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: 16,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
            onPressed: () {
              context.read<TodoProvider>().deleteSubtask(todoId, subtask.id);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
