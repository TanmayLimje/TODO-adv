import 'package:uuid/uuid.dart';
import 'category.dart';
import 'subtask.dart';

class Todo {
  final String id;
  String title;
  String description;
  TodoCategory category;
  Priority priority;
  DateTime? dueDate;
  bool isCompleted;
  List<Subtask> subtasks;
  DateTime createdAt;
  int order;

  Todo({
    String? id,
    required this.title,
    this.description = '',
    this.category = TodoCategory.personal,
    this.priority = Priority.medium,
    this.dueDate,
    this.isCompleted = false,
    List<Subtask>? subtasks,
    DateTime? createdAt,
    this.order = 0,
  }) : id = id ?? const Uuid().v4(),
       subtasks = subtasks ?? [],
       createdAt = createdAt ?? DateTime.now();

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  bool get isDueTomorrow {
    if (dueDate == null) return false;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return dueDate!.year == tomorrow.year &&
        dueDate!.month == tomorrow.month &&
        dueDate!.day == tomorrow.day;
  }

  double get subtaskProgress {
    if (subtasks.isEmpty) return isCompleted ? 1.0 : 0.0;
    final completed = subtasks.where((s) => s.isCompleted).length;
    return completed / subtasks.length;
  }

  Todo copyWith({
    String? title,
    String? description,
    TodoCategory? category,
    Priority? priority,
    DateTime? dueDate,
    bool? isCompleted,
    List<Subtask>? subtasks,
    int? order,
    bool clearDueDate = false,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
      subtasks: subtasks ?? List.from(this.subtasks),
      createdAt: createdAt,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'order': order,
    };
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: TodoCategory.fromString(
        json['category'] as String? ?? 'personal',
      ),
      priority: Priority.fromString(json['priority'] as String? ?? 'medium'),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      subtasks:
          (json['subtasks'] as List<dynamic>?)
              ?.map((s) => Subtask.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      order: json['order'] as int? ?? 0,
    );
  }
}
