import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/statistics_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<TodoProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick stats row
                if (isWideScreen)
                  Row(
                    children: [
                      Expanded(
                        child: StatisticsCard(
                          title: 'Total Tasks',
                          value: provider.totalTodos.toString(),
                          icon: Icons.list_alt,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatisticsCard(
                          title: 'Completed',
                          value: provider.completedTodos.toString(),
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                          subtitle: '+${_getCompletedToday(provider)} today',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatisticsCard(
                          title: 'Active',
                          value: provider.activeTodos.toString(),
                          icon: Icons.pending_actions,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatisticsCard(
                          title: 'Overdue',
                          value: provider.overdueTodos.toString(),
                          icon: Icons.warning_amber,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: StatisticsCard(
                              title: 'Total Tasks',
                              value: provider.totalTodos.toString(),
                              icon: Icons.list_alt,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatisticsCard(
                              title: 'Completed',
                              value: provider.completedTodos.toString(),
                              icon: Icons.check_circle_outline,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: StatisticsCard(
                              title: 'Active',
                              value: provider.activeTodos.toString(),
                              icon: Icons.pending_actions,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatisticsCard(
                              title: 'Overdue',
                              value: provider.overdueTodos.toString(),
                              icon: Icons.warning_amber,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 24),

                // Completion rate
                CompletionRateCard(completionRate: provider.completionRate),
                const SizedBox(height: 16),

                // Charts row
                if (isWideScreen)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CategoryDistributionCard(
                          todosByCategory: provider.todosByCategory,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: PriorityDistributionCard(
                          todosByPriority: provider.todosByPriority,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      CategoryDistributionCard(
                        todosByCategory: provider.todosByCategory,
                      ),
                      const SizedBox(height: 16),
                      PriorityDistributionCard(
                        todosByPriority: provider.todosByPriority,
                      ),
                    ],
                  ),
                const SizedBox(height: 24),

                // Due today section
                if (provider.dueTodayTodos > 0) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.today,
                                  color: Colors.orange,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Due Today',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${provider.dueTodayTodos} task${provider.dueTodayTodos > 1 ? 's' : ''} remaining',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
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
}
