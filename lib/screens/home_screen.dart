import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../providers/theme_provider.dart';
import '../models/todo.dart';
import '../widgets/todo_tile.dart';
import '../widgets/filter_bar.dart';
import '../widgets/add_todo_dialog.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _hasShownInitialNotification = false;

  @override
  void initState() {
    super.initState();
    // Show notification after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showNotificationIfNeeded();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showNotificationIfNeeded() {
    if (_hasShownInitialNotification) return;
    _hasShownInitialNotification = true;

    final provider = context.read<TodoProvider>();
    final overdueCount = provider.overdueTodos;
    final dueTodayCount = provider.dueTodayTodos;

    if (overdueCount > 0) {
      _showOverdueSnackBar(overdueCount);
    } else if (dueTodayCount > 0) {
      _showDueTodaySnackBar(dueTodayCount);
    }
  }

  void _showOverdueSnackBar(int count) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count Overdue Task${count > 1 ? 's' : ''}!',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Complete them as soon as possible',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      ),
    );
  }

  void _showDueTodaySnackBar(int count) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.today, color: Colors.orange.shade100, size: 20),
            const SizedBox(width: 10),
            Text(
              '$count task${count > 1 ? 's' : ''} due today',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange.shade700,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      ),
    );
  }

  void _showAddTodoDialog({Todo? todo}) {
    showDialog(
      context: context,
      builder: (dialogContext) => AddTodoDialog(
        todo: todo,
        onSave: (newTodo) {
          if (todo != null) {
            dialogContext.read<TodoProvider>().updateTodo(newTodo);
          } else {
            dialogContext.read<TodoProvider>().addTodo(newTodo);
            _showTaskAddedSnackBar(newTodo.title);
          }
        },
      ),
    );
  }

  void _showTaskAddedSnackBar(String taskTitle) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Task Added!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    taskTitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  if (!_isSearching) ...[
                    // Logo & Title
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TODO Advance',
                            style: Theme.of(context).textTheme.headlineMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Consumer<TodoProvider>(
                            builder: (context, provider, _) {
                              return Text(
                                '${provider.activeTodos} active tasks',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Search
                  if (_isSearching)
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Search tasks...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _isSearching = false;
                                _searchController.clear();
                              });
                              context.read<TodoProvider>().setSearchQuery('');
                            },
                          ),
                        ),
                        onChanged: (value) {
                          context.read<TodoProvider>().setSearchQuery(value);
                        },
                      ),
                    )
                  else ...[
                    // Search button
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        setState(() => _isSearching = true);
                      },
                    ),

                    // Statistics button
                    IconButton(
                      icon: const Icon(Icons.bar_chart),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const StatisticsScreen(),
                          ),
                        );
                      },
                    ),

                    // More options
                    Consumer<ThemeProvider>(
                      builder: (context, themeProvider, _) {
                        return PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (value) {
                            switch (value) {
                              case 'clear_completed':
                                _showClearCompletedDialog();
                                break;
                              case 'mark_all':
                                context
                                    .read<TodoProvider>()
                                    .markAllAsCompleted();
                                break;
                              case 'toggle_theme':
                                themeProvider.toggleTheme();
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'clear_completed',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_sweep, size: 20),
                                  SizedBox(width: 8),
                                  Text('Clear completed'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'mark_all',
                              child: Row(
                                children: [
                                  Icon(Icons.done_all, size: 20),
                                  SizedBox(width: 8),
                                  Text('Mark all as done'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'toggle_theme',
                              child: Row(
                                children: [
                                  Icon(
                                    themeProvider.isDarkMode
                                        ? Icons.light_mode
                                        : Icons.dark_mode,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    themeProvider.isDarkMode
                                        ? 'Light mode'
                                        : 'Dark mode',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Filter bar
            const FilterBar(),
            const SizedBox(height: 8),

            // Sort dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Consumer<TodoProvider>(
                    builder: (context, provider, _) {
                      return Text(
                        '${provider.todos.length} tasks',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      );
                    },
                  ),
                  const Spacer(),
                  const SortDropdown(),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Todo list
            Expanded(
              child: Consumer<TodoProvider>(
                builder: (context, provider, _) {
                  final todos = provider.todos;

                  if (todos.isEmpty) {
                    return _buildEmptyState(context, provider);
                  }

                  return isWideScreen
                      ? _buildWideLayout(context, todos)
                      : _buildMobileLayout(context, todos);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTodoDialog(),
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TodoProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasFilters =
        provider.filter != TodoFilter.all ||
        provider.categoryFilter != null ||
        provider.searchQuery.isNotEmpty;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.grey.shade800.withOpacity(0.5)
                  : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasFilters ? Icons.filter_list_off : Icons.task_alt,
              size: 64,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            hasFilters ? 'No matching tasks' : 'No tasks yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try adjusting your filters'
                : 'Tap the button below to add your first task',
            style: TextStyle(
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
          if (hasFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => provider.clearFilters(),
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, List<Todo> todos) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: todos.length,
      onReorder: (oldIndex, newIndex) {
        context.read<TodoProvider>().reorderTodos(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final todo = todos[index];
        return TodoTile(
          key: Key(todo.id),
          todo: todo,
          onEdit: () => _showAddTodoDialog(todo: todo),
        );
      },
    );
  }

  Widget _buildWideLayout(BuildContext context, List<Todo> todos) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: todos.map((todo) {
          return SizedBox(
            width: 380,
            child: TodoTile(
              todo: todo,
              onEdit: () => _showAddTodoDialog(todo: todo),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showClearCompletedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear completed tasks?'),
        content: const Text(
          'This will permanently delete all completed tasks. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<TodoProvider>().clearCompleted();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Completed tasks cleared')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
