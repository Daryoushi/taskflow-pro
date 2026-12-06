import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

abstract class ReminderScheduler {
  Future<void> init();
  Future<void> scheduleTaskReminder(Task task);
  Future<void> cancelTaskReminder(String taskId);
  Future<void> cancelAll();
}

class NoopReminderScheduler implements ReminderScheduler {
  @override
  Future<void> init() async {}

  @override
  Future<void> scheduleTaskReminder(Task task) async {}

  @override
  Future<void> cancelTaskReminder(String taskId) async {}

  @override
  Future<void> cancelAll() async {}
}

class NotificationService implements ReminderScheduler {
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  NotificationService._();

  static const _channelId = 'taskflow_reminders';
  static const _channelName = 'یادآور وظایف';
  static const _channelDesc = 'یادآوری زمان انجام وظایف در TaskFlow Pro';

  int _notificationId(String taskId) {
    var hash = 0;
    for (final unit in taskId.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash == 0 ? 1 : hash;
  }

  @override
  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      tz_data.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Tehran'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);

      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  @override
  Future<void> scheduleTaskReminder(Task task) async {
    await cancelTaskReminder(task.id);

    if (!_initialized ||
        task.isCompleted ||
        !task.hasReminder ||
        task.reminderTime == null) {
      return;
    }

    final scheduledAt = task.reminderTime!;
    if (!scheduledAt.isAfter(DateTime.now())) {
      return;
    }

    try {
      final tzTime = tz.TZDateTime.from(scheduledAt, tz.local);
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      );

      await _plugin.zonedSchedule(
        _notificationId(task.id),
        task.title,
        task.description.isNotEmpty
            ? task.description
            : 'زمان انجام این وظیفه فرا رسیده است.',
        tzTime,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Failed to schedule reminder for ${task.id}: $e');
    }
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(_notificationId(taskId));
    } catch (e) {
      debugPrint('Failed to cancel reminder for $taskId: $e');
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Failed to cancel all reminders: $e');
    }
  }
}
