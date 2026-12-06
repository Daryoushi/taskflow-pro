import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/jalali_date.dart';
import '../calendar/screens/calendar_screen.dart';
import '../insights/screens/insights_screen.dart';
import '../tasks/screens/task_form_screen.dart';
import '../tasks/screens/tasks_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  JalaliDate _calendarSelectedDate = JalaliDate.today();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const TasksScreen(),
          CalendarScreen(
            selectedDate: _calendarSelectedDate,
            onDateChanged: (date) {
              setState(() => _calendarSelectedDate = date);
            },
          ),
          const InsightsScreen(),
        ],
      ),
      floatingActionButton: _currentIndex < 2
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TaskFormScreen(
                      initialDueDate: _currentIndex == 1
                          ? _calendarSelectedDate.toDateTime()
                          : null,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'وظیفه جدید',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.check_circle_outline_rounded),
              selectedIcon: Icon(Icons.check_circle_rounded),
              label: 'وظایف',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'تقویم',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'گزارش',
            ),
          ],
        ),
      ),
    );
  }
}
