// Basic Flutter widget test for TaskFlow app

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todo_advance/main.dart';
import 'package:todo_advance/services/storage_service.dart';

void main() {
  testWidgets('App starts and shows TaskFlow title', (
    WidgetTester tester,
  ) async {
    // Initialize SharedPreferences mock
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storageService = StorageService(prefs);

    // Build our app and trigger a frame.
    await tester.pumpWidget(TodoApp(storageService: storageService));
    await tester.pumpAndSettle();

    // Verify that the app title is shown
    expect(find.text('TaskFlow'), findsOneWidget);
  });
}
