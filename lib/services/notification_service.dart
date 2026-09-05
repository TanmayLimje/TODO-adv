import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/todo.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    // Note: We are using UTC for all scheduling to avoid needing to resolve
    // the local timezone location string, which can vary across devices and cause crashes.
    // Ensure all times passed to scheduling are converted to UTC.

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestSoundPermission: false,
          requestBadgePermission: false,
          requestAlertPermission: false,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) async {
        debugPrint(
          'NotificationService: Notification tapped with payload: ${details.payload}',
        );
      },
    );
  }

  Future<void> requestPermissions() async {
    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      final granted = await androidImplementation
          .requestNotificationsPermission();
      debugPrint('NotificationService: Android permission granted: $granted');
    }

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleReminder(Todo todo) async {
    if (todo.dueDate == null || todo.isCompleted) {
      debugPrint(
        'NotificationService: Skipping schedule (no date or already completed)',
      );
      return;
    }

    // Calculate schedule time (5 minutes before due date)
    final scheduledDate = todo.dueDate!.subtract(const Duration(minutes: 5));
    final now = DateTime.now();

    debugPrint('NotificationService: Scheduling logic for "${todo.title}"');
    debugPrint('  Due Date: ${todo.dueDate}');
    debugPrint('  Scheduled Date: $scheduledDate');
    debugPrint('  Now: $now');

    if (scheduledDate.isBefore(now)) {
      debugPrint(
        'NotificationService: Scheduled time is in the past. Skipping.',
      );
      return;
    }

    try {
      // Convert to UTC for reliable scheduling without needing local location
      // timezone package defaults to UTC if no location is set.
      // passing tz.UTC ensures we mean UTC.
      final scheduledDateUtc = tz.TZDateTime.from(scheduledDate, tz.UTC);

      await flutterLocalNotificationsPlugin.zonedSchedule(
        _getUniqueId(todo.id),
        'Task Reminder',
        '${todo.title} is due in 5 minutes!',
        scheduledDateUtc,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'todo_reminders',
            'Task Reminders',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint(
        'NotificationService: Successfully scheduled notification id=${_getUniqueId(todo.id)} at UTC: $scheduledDateUtc',
      );
    } catch (e) {
      debugPrint('NotificationService: Error scheduling notification: $e');
    }
  }

  Future<void> cancelReminder(String todoId) async {
    await flutterLocalNotificationsPlugin.cancel(_getUniqueId(todoId));
  }

  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  int _getUniqueId(String id) {
    return id.hashCode;
  }
}
