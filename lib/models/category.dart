import 'package:flutter/material.dart';

enum TodoCategory {
  personal(
    name: 'Personal',
    color: Color(0xFF6366F1),
    icon: Icons.person_outline,
  ),
  work(name: 'Work', color: Color(0xFFEC4899), icon: Icons.work_outline),
  shopping(
    name: 'Shopping',
    color: Color(0xFF10B981),
    icon: Icons.shopping_cart_outlined,
  ),
  health(
    name: 'Health',
    color: Color(0xFFF59E0B),
    icon: Icons.favorite_outline,
  ),
  education(
    name: 'Education',
    color: Color(0xFF3B82F6),
    icon: Icons.school_outlined,
  ),
  finance(
    name: 'Finance',
    color: Color(0xFF8B5CF6),
    icon: Icons.account_balance_wallet_outlined,
  ),
  other(name: 'Other', color: Color(0xFF6B7280), icon: Icons.more_horiz);

  final String name;
  final Color color;
  final IconData icon;

  const TodoCategory({
    required this.name,
    required this.color,
    required this.icon,
  });

  static TodoCategory fromString(String value) {
    return TodoCategory.values.firstWhere(
      (category) => category.name.toLowerCase() == value.toLowerCase(),
      orElse: () => TodoCategory.other,
    );
  }
}

enum Priority {
  high(
    name: 'High',
    color: Color(0xFFEF4444),
    icon: Icons.keyboard_double_arrow_up,
  ),
  medium(name: 'Medium', color: Color(0xFFF59E0B), icon: Icons.drag_handle),
  low(
    name: 'Low',
    color: Color(0xFF10B981),
    icon: Icons.keyboard_double_arrow_down,
  );

  final String name;
  final Color color;
  final IconData icon;

  const Priority({required this.name, required this.color, required this.icon});

  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (priority) => priority.name.toLowerCase() == value.toLowerCase(),
      orElse: () => Priority.medium,
    );
  }
}
