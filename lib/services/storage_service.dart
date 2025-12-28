import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class StorageService {
  static const String _todosKey = 'todos';
  static const String _themeKey = 'isDarkMode';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // Todos
  Future<List<Todo>> loadTodos() async {
    final String? todosJson = _prefs.getString(_todosKey);
    if (todosJson == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(todosJson) as List<dynamic>;
      return decoded
          .map((item) => Todo.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveTodos(List<Todo> todos) async {
    final String encoded = jsonEncode(todos.map((t) => t.toJson()).toList());
    await _prefs.setString(_todosKey, encoded);
  }

  // Theme
  bool loadIsDarkMode() {
    return _prefs.getBool(_themeKey) ?? false;
  }

  Future<void> saveIsDarkMode(bool isDarkMode) async {
    await _prefs.setBool(_themeKey, isDarkMode);
  }
}
