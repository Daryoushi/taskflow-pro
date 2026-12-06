import 'package:flutter/material.dart';
import 'app.dart';
import 'data/repositories/sqlite_task_repository.dart';
import 'data/services/notification_service.dart';
import 'data/services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await PreferencesService.create();
  await NotificationService.instance.init();

  runApp(
    TaskFlowApp(
      repository: SqliteTaskRepository(),
      scheduler: NotificationService.instance,
      prefs: prefs,
    ),
  );
}
