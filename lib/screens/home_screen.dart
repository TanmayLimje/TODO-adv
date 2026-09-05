import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../providers/theme_provider.dart';
import '../models/todo.dart';
import '../widgets/todo_tile.dart';
import '../widgets/filter_bar.dart';
import '../widgets/add_todo_dialog.dart';
import '../widgets/hero_header.dart';
import '../widgets/animated_list_item.dart';
import '../widgets/confetti_overlay.dart';
import '../theme/app_colors.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSearching = false;
  bool _hasShownInitialNotification = false;
  bool _showCompactHeader = false;

  // Animation key for refreshing list animations
  Key _listAnimationKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    // Show notification after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showNotificationIfNeeded();
    });

    // Listen to scroll for compact header
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final shouldShowCompact = _scrollController.offset > 150;
    if (shouldShowCompact != _showCompactHeader) {
      setState(() {
        _showCompactHeader = shouldShowCompact;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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
        backgroundColor: AppColors.error,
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
        backgroundColor: AppColors.warning,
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
            // Refresh list animation
            setState(() {
              _listAnimationKey = UniqueKey();
            });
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
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      ),
    );
  }

  void _navigateToStatistics() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const StatisticsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      body: Consumer<TodoProvider>(
        builder: (context, provider, _) {
          // Check for celebration
          if (provider.shouldShowConfetti) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.clearConfetti();
            });
          }

          return CelebrationEffect(
            trigger: provider.shouldShowConfetti,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Hero Header
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: _isSearching
                        ? _buildSearchHeader(context, isDark)
                        : HeroHeader(
                            activeTasks: provider.activeTodos,
                            completedToday: _getCompletedToday(provider),
                            onStatsTap: _navigateToStatistics,
                          ),
                  ),
                ),

                // Action bar (search, filter, etc.)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        // Search button
                        _ActionButton(
                          icon: Icons.search,
                          onTap: () => setState(() => _isSearching = true),
                          tooltip: 'Search tasks',
                        ),
                        const SizedBox(width: 8),
                        // Statistics button
                        _ActionButton(
                          icon: Icons.bar_chart,
                          onTap: _navigateToStatistics,
                          tooltip: 'Statistics',
                        ),
                        const Spacer(),
                        // Theme toggle and menu
                        Consumer<ThemeProvider>(
                          builder: (context, themeProvider, _) {
                            return Row(
                              children: [
                                _ActionButton(
                                  icon: themeProvider.isDarkMode
                                      ? Icons.light_mode
                                      : Icons.dark_mode,
                                  onTap: () => themeProvider.toggleTheme(),
                                  tooltip: themeProvider.isDarkMode
                                      ? 'Light mode'
                                      : 'Dark mode',
                                ),
                                const SizedBox(width: 8),
                                PopupMenuButton<String>(
                                  icon: Icon(
                                    Icons.more_vert,
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                  ),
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
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // Filter bar
                const SliverToBoxAdapter(child: FilterBar()),

                // Task count and sort
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Text(
                          '${provider.todos.length} tasks',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                        const Spacer(),
                        const SortDropdown(),
                      ],
                    ),
                  ),
                ),

                // Todo list
                if (provider.todos.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context, provider),
                  )
                else if (isWideScreen)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 400,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 140,
                          ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final todo = provider.todos[index];
                        return AnimatedListItem(
                          key: ValueKey('${todo.id}-$_listAnimationKey'),
                          index: index,
                          child: TodoTile(
                            todo: todo,
                            onEdit: () => _showAddTodoDialog(todo: todo),
                          ),
                        );
                      }, childCount: provider.todos.length),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final todo = provider.todos[index];
                        return AnimatedListItem(
                          key: ValueKey('${todo.id}-$_listAnimationKey'),
                          index: index,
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
                                      context.read<TodoProvider>().addTodo(
                                        todo,
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                            background: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.error,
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
                            child: TodoTile(
                              todo: todo,
                              onEdit: () => _showAddTodoDialog(todo: todo),
                            ),
                          ),
                        );
                      }, childCount: provider.todos.length),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildSearchHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _showAddTodoDialog(),
      icon: const Icon(Icons.add),
      label: const Text('New Task'),
      elevation: 4,
    );
  }

  Widget _buildEmptyState(BuildContext context, TodoProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasFilters =
        provider.filter != TodoFilter.all ||
        provider.categoryFilter != null ||
        provider.searchQuery.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated icon container
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.scale(scale: value, child: child);
              },
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: hasFilters
                        ? [
                            AppColors.warning.withOpacity(0.1),
                            AppColors.warning.withOpacity(0.2),
                          ]
                        : AppColors.getTimeOfDayGradient()
                              .map((c) => c.withOpacity(0.15))
                              .toList(),
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasFilters ? Icons.filter_list_off : Icons.task_alt,
                  size: 64,
                  color: hasFilters
                      ? AppColors.warning
                      : Theme.of(context).colorScheme.primary,
                ),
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
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => provider.clearFilters(),
                icon: const Icon(Icons.clear_all),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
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
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

/// Action button widget for toolbar
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _ActionButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(
              icon,
              size: 20,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }
}
