import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/task_repository.dart';
import 'data/services/notification_service.dart';
import 'data/services/preferences_service.dart';
import 'features/shell/main_shell.dart';
import 'state/task_controller.dart';
import 'state/theme_controller.dart';

class TaskFlowApp extends StatelessWidget {
  final TaskRepository repository;
  final ReminderScheduler scheduler;
  final PreferencesStore prefs;
  final bool loadOnStart;

  const TaskFlowApp({
    super.key,
    required this.repository,
    required this.scheduler,
    required this.prefs,
    this.loadOnStart = true,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeController(prefs),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final controller = TaskController(
              repository: repository,
              scheduler: scheduler,
              prefs: prefs,
            );
            if (loadOnStart) {
              controller.loadTasks();
            }
            return controller;
          },
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            title: 'TaskFlow Pro',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeController.themeMode,
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [
              Locale('fa', 'IR'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final overlay = SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
                systemNavigationBarColor: isDark
                    ? const Color(0xFF161B22)
                    : const Color(0xFFFFFFFF),
                systemNavigationBarIconBrightness:
                    isDark ? Brightness.light : Brightness.dark,
              );

              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlay,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              );
            },
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
