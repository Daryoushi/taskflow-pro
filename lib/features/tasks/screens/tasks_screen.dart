import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/jalali_date.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../data/models/task.dart';
import '../../../state/task_controller.dart';
import '../../../state/theme_controller.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/filter_bar.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final todayText = JalaliDate.today().formatFull();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  toolbarHeight: 68,
                  title: _isSearching
                      ? TextField(
                          controller: _searchController,
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'جستجو در عنوان، توضیحات یا زیرکارها...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (value) {
                            context.read<TaskController>().setSearch(value);
                          },
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('TaskFlow Pro'),
                            Text(
                              todayText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: palette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                  actions: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _isSearching = !_isSearching;
                          if (!_isSearching) {
                            _searchController.clear();
                            context.read<TaskController>().setSearch('');
                          }
                        });
                      },
                      icon: Icon(
                        _isSearching ? Icons.close_rounded : Icons.search_rounded,
                      ),
                      tooltip: _isSearching ? 'بستن جستجو' : 'جستجو',
                    ),
                    IconButton(
                      onPressed: _showSortSheet,
                      icon: const Icon(Icons.swap_vert_rounded),
                      tooltip: 'مرتب سازی',
                    ),
                    IconButton(
                      onPressed: () =>
                          context.read<ThemeController>().cycleTheme(context),
                      icon: Icon(
                        Theme.of(context).brightness == Brightness.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                      tooltip: 'تغییر پوسته',
                    ),
                  ],
                ),
                if (!_isSearching)
                  SliverToBoxAdapter(
                    child: Consumer<TaskController>(
                      builder: (context, controller, _) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                          child: DailySummaryCard(
                            total: controller.totalCount,
                            completed: controller.completedCount,
                            active: controller.activeCount,
                            today: controller.todayCount,
                            overdue: controller.overdueCount,
                            completionRate: controller.completionRate,
                            activeFilter: controller.currentFilter,
                            onFilterTap: controller.setFilter,
                          ),
                        );
                      },
                    ),
                  ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: FilterBar(),
                  ),
                ),
                _buildTaskList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    return Consumer<TaskController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final tasks = controller.filteredTasks;
        if (tasks.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _emptyStateFor(controller),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          sliver: SliverList.separated(
            itemCount: tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final task = tasks[index];
              return TaskCard(
                task: task,
                onToggle: () => controller.toggleTask(task.id),
                onTogglePin: () => controller.togglePin(task.id),
                onEdit: () => _openForm(task: task),
                onDelete: () => _deleteWithUndo(task),
              );
            },
          ),
        );
      },
    );
  }

  Widget _emptyStateFor(TaskController controller) {
    if (controller.searchQuery.trim().isNotEmpty ||
        controller.selectedCategory != null) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'نتیجه ای پیدا نشد',
        subtitle: 'عبارت جستجو یا فیلتر دسته بندی را تغییر دهید.',
        actionLabel: 'پاک کردن فیلترها',
        onAction: () {
          _searchController.clear();
          controller.setSearch('');
          controller.clearCategory();
          controller.setFilter(TaskFilter.all);
        },
      );
    }

    return switch (controller.currentFilter) {
      TaskFilter.all => EmptyStateView(
          icon: Icons.task_alt_rounded,
          title: 'هنوز وظیفه ای ثبت نشده',
          subtitle: 'اولین وظیفه خود را بسازید و برنامه روزتان را منظم کنید.',
          actionLabel: 'ایجاد وظیفه',
          onAction: () => _openForm(),
        ),
      TaskFilter.today => EmptyStateView(
          icon: Icons.wb_sunny_outlined,
          title: 'برای امروز کاری ثبت نشده',
          subtitle: 'وظایفی که سررسید امروز دارند اینجا نمایش داده می شوند.',
          actionLabel: 'وظیفه برای امروز',
          onAction: () => _openForm(
            initialDueDate: JalaliDate.today().toDateTime(),
          ),
        ),
      TaskFilter.active => const EmptyStateView(
          icon: Icons.done_all_rounded,
          title: 'همه کارها انجام شده اند',
          subtitle: 'هیچ وظیفه فعالی در فهرست باقی نمانده است.',
        ),
      TaskFilter.overdue => const EmptyStateView(
          icon: Icons.verified_outlined,
          title: 'کار معوقی ندارید',
          subtitle: 'تمام کارها طبق زمان بندی پیش رفته اند.',
        ),
      TaskFilter.completed => const EmptyStateView(
          icon: Icons.inventory_2_outlined,
          title: 'هنوز کاری تکمیل نشده',
          subtitle: 'کارهای انجام شده در این بخش جمع آوری می شوند.',
        ),
    };
  }

  Future<void> _deleteWithUndo(Task task) async {
    final controller = context.read<TaskController>();
    final messenger = ScaffoldMessenger.of(context);
    final removed = await controller.deleteTask(task.id);
    if (removed == null || !mounted) return;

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

  void _openForm({Task? task, DateTime? initialDueDate}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          task: task,
          initialDueDate: initialDueDate,
        ),
      ),
    );
  }

  void _showSortSheet() {
    final controller = context.read<TaskController>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'مرتب سازی وظایف',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              for (final sort in TaskSort.values)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    sort.label,
                    style: TextStyle(
                      fontWeight: controller.currentSort == sort
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: controller.currentSort == sort
                          ? context.palette.primary
                          : null,
                    ),
                  ),
                  trailing: controller.currentSort == sort
                      ? Icon(
                          Icons.check_rounded,
                          color: context.palette.primary,
                        )
                      : null,
                  onTap: () {
                    controller.setSort(sort);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
