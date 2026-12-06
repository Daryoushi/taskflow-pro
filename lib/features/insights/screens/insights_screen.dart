import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/persian_numbers.dart';
import '../../../state/task_controller.dart';
import '../../../state/theme_controller.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('گزارش و تنظیمات'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Consumer2<TaskController, ThemeController>(
              builder: (context, tasks, theme, _) {
                final weekly = tasks.completedLast7Days();
                final breakdown = tasks.categoryBreakdown();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    _OverviewCard(
                      total: tasks.totalCount,
                      completed: tasks.completedCount,
                      active: tasks.activeCount,
                      overdue: tasks.overdueCount,
                      rate: tasks.completionRate,
                    ),
                    const SizedBox(height: 14),
                    _WeeklyActivityCard(stats: weekly),
                    if (breakdown.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _CategoryBreakdownCard(breakdown: breakdown),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ظاهر و تنظیمات',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text('سیستم'),
                                  icon: Icon(Icons.brightness_auto_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text('روشن'),
                                  icon: Icon(Icons.light_mode_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text('تیره'),
                                  icon: Icon(Icons.dark_mode_outlined),
                                ),
                              ],
                              selected: {theme.themeMode},
                              onSelectionChanged: (selection) {
                                theme.setThemeMode(selection.first);
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.cleaning_services_outlined,
                              color: palette.danger,
                            ),
                            title: const Text('پاکسازی وظایف تکمیل شده'),
                            subtitle: Text(
                              '${toPersianDigits(tasks.completedCount)} وظیفه انجام شده قابل حذف',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.inkSecondary,
                              ),
                            ),
                            enabled: tasks.completedCount > 0,
                            onTap: () => _confirmClearCompleted(context, tasks),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.auto_awesome_outlined,
                              color: palette.primary,
                            ),
                            title: const Text('افزودن وظایف نمونه'),
                            subtitle: Text(
                              'درج چند وظیفه نمونه برای آشنایی با امکانات برنامه',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.inkSecondary,
                              ),
                            ),
                            onTap: () async {
                              await tasks.addSampleTasks();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('وظایف نمونه اضافه شدند'),
                                ),
                              );
                            },
                          ),
                        ],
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

  Future<void> _confirmClearCompleted(
    BuildContext context,
    TaskController controller,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('پاکسازی وظایف تکمیل شده'),
        content: const Text(
          'تمامی وظایف انجام شده به صورت دائمی حذف می شوند. ادامه می دهید؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.danger,
            ),
            child: const Text('حذف همه'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;
    final deletedCount = await controller.deleteCompletedTasks();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${toPersianDigits(deletedCount)} وظیفه تکمیل شده حذف شد'),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final int total;
  final int completed;
  final int active;
  final int overdue;
  final double rate;

  const _OverviewCard({
    required this.total,
    required this.completed,
    required this.active,
    required this.overdue,
    required this.rate,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final percent = (rate * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: CustomPaint(
              painter: _RingPainter(
                progress: rate,
                trackColor: palette.surfaceMuted,
                progressColor: palette.primary,
              ),
              child: Center(
                child: Text(
                  '${toPersianDigits(percent)}٪',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'بهره وری کلی',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 6),
                _MetricLine(
                  label: 'کل وظایف',
                  value: toPersianDigits(total),
                  color: palette.ink,
                ),
                _MetricLine(
                  label: 'انجام شده',
                  value: toPersianDigits(completed),
                  color: palette.success,
                ),
                _MetricLine(
                  label: 'در حال انجام',
                  value: toPersianDigits(active),
                  color: palette.primary,
                ),
                _MetricLine(
                  label: 'معوق',
                  value: toPersianDigits(overdue),
                  color: palette.danger,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricLine({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.5, color: palette.inkSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyActivityCard extends StatelessWidget {
  final List<DayCompletionStat> stats;

  const _WeeklyActivityCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final maxCount = stats.fold<int>(
      1,
      (prev, item) => item.completedCount > prev ? item.completedCount : prev,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'روند تکمیل ۷ روز اخیر',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: stats.map((item) {
                final ratio = item.completedCount / maxCount;
                final barHeight =
                    item.completedCount == 0 ? 6.0 : 18.0 + (ratio * 72.0);
                final shortDay = item.date.weekdayName.substring(0, 1);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        toPersianDigits(item.completedCount),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: item.completedCount > 0
                              ? palette.primary
                              : palette.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        width: 22,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: item.completedCount > 0
                              ? palette.primary
                              : palette.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        shortDay,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: palette.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  final Map<dynamic, ({int total, int completed})> breakdown;

  const _CategoryBreakdownCard({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تفکیک بر اساس دسته بندی',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 14),
          for (final entry in breakdown.entries) ...[
            Builder(
              builder: (context) {
                final cat = entry.key;
                final stats = entry.value;
                final ratio =
                    stats.total > 0 ? stats.completed / stats.total : 0.0;
                final color = cat.color(palette) as Color;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(cat.icon as IconData, size: 16, color: color),
                          const SizedBox(width: 6),
                          Text(
                            cat.label as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: palette.ink,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${toPersianDigits(stats.completed)} از ${toPersianDigits(stats.total)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          backgroundColor: palette.surfaceMuted,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
