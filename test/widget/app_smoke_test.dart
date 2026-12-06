import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/app.dart';
import 'package:taskflow_pro/data/services/notification_service.dart';
import 'package:taskflow_pro/features/insights/screens/insights_screen.dart';
import '../state/task_controller_test.dart';

void main() {
  testWidgets('TaskFlowApp renders RTL, adds task, and switches tabs & theme',
      (tester) async {
    final repo = FakeTaskRepository();
    final prefs = FakePreferencesStore();

    await tester.pumpWidget(
      TaskFlowApp(
        repository: repo,
        scheduler: NoopReminderScheduler(),
        prefs: prefs,
      ),
    );
    await tester.pumpAndSettle();

    // Starter tasks are seeded on first run
    expect(find.text('TaskFlow Pro'), findsOneWidget);
    expect(find.text('آماده سازی ارائه پروژه نرم افزار'), findsOneWidget);

    // Navigate to Add Task screen via FAB
    await tester.tap(find.text('وظیفه جدید'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'بازبینی نهایی قبل از تحویل',
    );
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();

    // Scroll to verify the new task is present in the list
    await tester.scrollUntilVisible(
      find.text('بازبینی نهایی قبل از تحویل'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('بازبینی نهایی قبل از تحویل'), findsOneWidget);

    // Switch to Calendar tab
    await tester.tap(find.text('تقویم'));
    await tester.pumpAndSettle();
    expect(find.text('تقویم شمسی'), findsOneWidget);

    // Switch to Insights & Settings tab
    await tester.tap(find.text('گزارش'));
    await tester.pumpAndSettle();
    expect(find.text('گزارش و تنظیمات'), findsOneWidget);
    expect(find.text('بهره وری کلی'), findsOneWidget);

    // Switch theme to dark mode
    await tester.drag(
      find.descendant(
        of: find.byType(InsightsScreen),
        matching: find.byType(Scrollable),
      ),
      const Offset(0, -320),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تیره'));
    await tester.pumpAndSettle();
    final insightsContext = tester.element(find.byType(InsightsScreen));
    expect(Theme.of(insightsContext).brightness, Brightness.dark);
  });
}
