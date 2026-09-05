import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../models/category.dart';
import '../models/subtask.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

enum TodoFilter { all, active, completed }

enum TodoSort { dateCreated, dueDate, priority, alphabetical }

class TodoProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<Todo> _todos = [];
  TodoFilter _filter = TodoFilter.all;
  TodoSort _sort = TodoSort.dateCreated;
  TodoCategory? _categoryFilter;
  String _searchQuery = '';
  bool _shouldShowConfetti = false;

  TodoProvider(this._storageService) {
    _loadTodos();
  }

  // Getters
  List<Todo> get todos => _filteredAndSortedTodos;
  List<Todo> get allTodos => List.unmodifiable(_todos);
  TodoFilter get filter => _filter;
  TodoSort get sort => _sort;
  TodoCategory? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;
  bool get shouldShowConfetti => _shouldShowConfetti;

  void clearConfetti() {
    _shouldShowConfetti = false;
    notifyListeners();
  }

  List<Todo> get _filteredAndSortedTodos {
    var filtered = List<Todo>.from(_todos);

    // Apply search
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((todo) {
        return todo.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            todo.description.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply filter
    switch (_filter) {
      case TodoFilter.active:
        filtered = filtered.where((todo) => !todo.isCompleted).toList();
        break;
      case TodoFilter.completed:
        filtered = filtered.where((todo) => todo.isCompleted).toList();
        break;
      case TodoFilter.all:
        break;
    }

    // Apply category filter
    if (_categoryFilter != null) {
      filtered = filtered
          .where((todo) => todo.category == _categoryFilter)
          .toList();
    }

    // Apply sort
    switch (_sort) {
      case TodoSort.dateCreated:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case TodoSort.dueDate:
        filtered.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case TodoSort.priority:
        filtered.sort((a, b) => a.priority.index.compareTo(b.priority.index));
        break;
      case TodoSort.alphabetical:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
    }

    return filtered;
  }

  // Statistics
  int get totalTodos => _todos.length;
  int get completedTodos => _todos.where((t) => t.isCompleted).length;
  int get activeTodos => _todos.where((t) => !t.isCompleted).length;
  int get overdueTodos => _todos.where((t) => t.isOverdue).length;
  int get dueTodayTodos =>
      _todos.where((t) => t.isDueToday && !t.isCompleted).length;

  double get completionRate {
    if (_todos.isEmpty) return 0.0;
    return completedTodos / _todos.length;
  }

  Map<TodoCategory, int> get todosByCategory {
    final map = <TodoCategory, int>{};
    for (final category in TodoCategory.values) {
      map[category] = _todos.where((t) => t.category == category).length;
    }
    return map;
  }

  Map<Priority, int> get todosByPriority {
    final map = <Priority, int>{};
    for (final priority in Priority.values) {
      map[priority] = _todos
          .where((t) => t.priority == priority && !t.isCompleted)
          .length;
    }
    return map;
  }

  // Load todos
  Future<void> _loadTodos() async {
    _todos = await _storageService.loadTodos();
    notifyListeners();
  }

  // Save todos
  Future<void> _saveTodos() async {
    await _storageService.saveTodos(_todos);
  }

  // CRUD Operations
  Future<void> addTodo(Todo todo) async {
    todo.order = _todos.length;
    _todos.add(todo);
    notifyListeners();
    await _saveTodos();
    await NotificationService().scheduleReminder(todo);
  }

  Future<void> updateTodo(Todo todo) async {
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = todo;
      notifyListeners();
      await _saveTodos();

      // Reschedule or cancel based on new state
      await NotificationService().cancelReminder(todo.id);
      await NotificationService().scheduleReminder(todo);
    }
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
    await _saveTodos();
    await NotificationService().cancelReminder(id);
  }

  Future<void> toggleTodoCompletion(String id) async {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final todo = _todos[index];
      final wasCompleted = todo.isCompleted;

      _todos[index].isCompleted = !wasCompleted;

      // Check for celebration condition:
      // 1. Task was just completed (not uncompleted)
      // 2. Task is due today
      // 3. All tasks due today are now completed
      if (!wasCompleted && todo.isDueToday) {
        final remainingDueToday = _todos
            .where((t) => t.isDueToday && !t.isCompleted)
            .isEmpty;

        if (remainingDueToday) {
          _shouldShowConfetti = true;
        }
      }

      notifyListeners();
      await _saveTodos();

      // Update notification
      if (!wasCompleted) {
        // Just completed, cancel reminder
        await NotificationService().cancelReminder(id);
      } else {
        // Uncompleted, try to reschedule
        await NotificationService().scheduleReminder(_todos[index]);
      }
    }
  }

  // Subtask operations
  Future<void> addSubtask(String todoId, Subtask subtask) async {
    final index = _todos.indexWhere((t) => t.id == todoId);
    if (index != -1) {
      _todos[index].subtasks.add(subtask);
      notifyListeners();
      await _saveTodos();
    }
  }

  Future<void> toggleSubtask(String todoId, String subtaskId) async {
    final todoIndex = _todos.indexWhere((t) => t.id == todoId);
    if (todoIndex != -1) {
      final subtaskIndex = _todos[todoIndex].subtasks.indexWhere(
        (s) => s.id == subtaskId,
      );
      if (subtaskIndex != -1) {
        _todos[todoIndex].subtasks[subtaskIndex].isCompleted =
            !_todos[todoIndex].subtasks[subtaskIndex].isCompleted;
        notifyListeners();
        await _saveTodos();
      }
    }
  }

  Future<void> deleteSubtask(String todoId, String subtaskId) async {
    final todoIndex = _todos.indexWhere((t) => t.id == todoId);
    if (todoIndex != -1) {
      _todos[todoIndex].subtasks.removeWhere((s) => s.id == subtaskId);
      notifyListeners();
      await _saveTodos();
    }
  }

  // Reordering
  Future<void> reorderTodos(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final item = _todos.removeAt(oldIndex);
    _todos.insert(newIndex, item);

    // Update order values
    for (var i = 0; i < _todos.length; i++) {
      _todos[i].order = i;
    }

    notifyListeners();
    await _saveTodos();
  }

  // Filtering
  void setFilter(TodoFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setCategoryFilter(TodoCategory? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setSort(TodoSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _filter = TodoFilter.all;
    _categoryFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  // Bulk operations
  Future<void> clearCompleted() async {
    final completedTodos = _todos.where((t) => t.isCompleted).toList();
    for (var todo in completedTodos) {
      await NotificationService().cancelReminder(todo.id);
    }
    _todos.removeWhere((t) => t.isCompleted);
    notifyListeners();
    await _saveTodos();
  }

  Future<void> markAllAsCompleted() async {
    for (var todo in _todos) {
      todo.isCompleted = true;
      await NotificationService().cancelReminder(todo.id);
    }
    notifyListeners();
    await _saveTodos();
  }
}
