import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/jalali_date.dart';
import '../../../core/utils/persian_numbers.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../data/models/task.dart';
import '../../../state/task_controller.dart';
import '../../tasks/screens/task_form_screen.dart';
import '../../tasks/widgets/task_card.dart';
import '../widgets/jalali_month_grid.dart';

class CalendarScreen extends StatefulWidget {
  final JalaliDate selectedDate;
  final ValueChanged<JalaliDate> onDateChanged;

  const CalendarScreen({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late JalaliDate _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth =
        JalaliDate(widget.selectedDate.year, widget.selectedDate.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقویم شمسی'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Consumer<TaskController>(
              builder: (context, controller, _) {
                final dayTasks = controller.tasksForDate(widget.selectedDate);

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: JalaliMonthGrid(
                          displayedMonth: _displayedMonth,
                          selectedDate: widget.selectedDate,
                          indicators: controller.monthTaskIndicators,
                          onSelectDate: widget.onDateChanged,
                          onPreviousMonth: () {
                            setState(() {
                              _displayedMonth = _displayedMonth.addMonths(-1);
                            });
                          },
                          onNextMonth: () {
                            setState(() {
                              _displayedMonth = _displayedMonth.addMonths(1);
                            });
                          },
                          onTodayTap: () {
                            final today = JalaliDate.today();
                            setState(() {
                              _displayedMonth =
                                  JalaliDate(today.year, today.month, 1);
                            });
                            widget.onDateChanged(today);
                          },
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.selectedDate.formatFull(),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: palette.ink,
                                ),
                              ),
                            ),
                            Text(
                              '${toPersianDigits(dayTasks.length)} وظیفه',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: palette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (dayTasks.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyStateView(
                          icon: Icons.event_available_rounded,
                          title: 'برنامه ای برای این روز ثبت نشده',
                          subtitle:
                              'با زدن دکمه زیر یک وظیفه برای این تاریخ اضافه کنید.',
                          actionLabel: 'ثبت وظیفه برای این روز',
                          onAction: () => _openFormForDate(context),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                        sliver: SliverList.separated(
                          itemCount: dayTasks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final task = dayTasks[index];
                            return TaskCard(
                              task: task,
                              onToggle: () => controller.toggleTask(task.id),
                              onTogglePin: () => controller.togglePin(task.id),
                              onEdit: () => _openEdit(context, task),
                              onDelete: () =>
                                  _deleteWithUndo(context, controller, task),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openFormForDate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          initialDueDate: widget.selectedDate.toDateTime(),
        ),
      ),
    );
  }

  void _openEdit(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(task: task),
      ),
    );
  }

  Future<void> _deleteWithUndo(
    BuildContext context,
    TaskController controller,
    Task task,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final removed = await controller.deleteTask(task.id);
    if (removed == null || !context.mounted) return;

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('«${removed.title}» حذف شد'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'بازگردانی',
          onPressed: () => controller.restoreTask(removed),
        ),
      ),
    );
  }
}
