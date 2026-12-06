import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/jalali_date.dart';
import '../../../core/utils/persian_numbers.dart';
import '../../../data/models/subtask.dart';
import '../../../data/models/task.dart';
import '../../../state/task_controller.dart';
import '../widgets/jalali_date_picker_sheet.dart';
import '../widgets/subtask_list_editor.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;
  final DateTime? initialDueDate;

  const TaskFormScreen({
    super.key,
    this.task,
    this.initialDueDate,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late TaskPriority _priority;
  late TaskCategory _category;
  late bool _isPinned;
  DateTime? _dueDate;
  late bool _hasReminder;
  DateTime? _reminderTime;
  late List<Subtask> _subtasks;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _priority = t?.priority ?? TaskPriority.medium;
    _category = t?.category ?? TaskCategory.personal;
    _isPinned = t?.isPinned ?? false;
    _dueDate = t?.dueDate ?? widget.initialDueDate;
    _hasReminder = t?.hasReminder ?? false;
    _reminderTime = t?.reminderTime;
    _subtasks = List<Subtask>.from(t?.subtasks ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'ویرایش وظیفه' : 'وظیفه جدید'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _deleteTask,
              icon: Icon(Icons.delete_outline_rounded, color: palette.danger),
              tooltip: 'حذف وظیفه',
            ),
          IconButton(
            onPressed: () => setState(() => _isPinned = !_isPinned),
            icon: Icon(
              _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _isPinned ? palette.primary : palette.inkSecondary,
            ),
            tooltip: _isPinned ? 'برداشتن سنجاق' : 'سنجاق کردن',
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: FilledButton(
              onPressed: _saveTask,
              style: FilledButton.styleFrom(
                minimumSize: const Size(76, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('ذخیره'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'عنوان وظیفه',
                        hintText: 'مثلا: ارسال گزارش هفتگی پروژه',
                        prefixIcon: Icon(Icons.task_alt_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'لطفا عنوان وظیفه را وارد کنید';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'توضیحات (اختیاری)',
                        hintText: 'جزئیات، لینک یا یادداشت مرتبط...',
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 44),
                          child: Icon(Icons.notes_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _SectionHeader(title: 'اولویت'),
                    const SizedBox(height: 10),
                    _buildPrioritySelector(palette),
                    const SizedBox(height: 22),
                    const _SectionHeader(title: 'دسته بندی'),
                    const SizedBox(height: 10),
                    _buildCategorySelector(palette),
                    const SizedBox(height: 22),
                    const _SectionHeader(title: 'زمان بندی و یادآوری'),
                    const SizedBox(height: 10),
                    _buildScheduleCard(palette),
                    const SizedBox(height: 22),
                    _SectionHeader(
                      title: 'زیرکارها (${toPersianDigits(_subtasks.length)})',
                    ),
                    const SizedBox(height: 10),
                    SubtaskListEditor(
                      subtasks: _subtasks,
                      onChanged: (next) => setState(() => _subtasks = next),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrioritySelector(AppPalette palette) {
    return Row(
      children: TaskPriority.values.reversed.map((priority) {
        final selected = _priority == priority;
        final color = priority.color(palette);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: selected
                  ? color.withValues(alpha: 0.14)
                  : palette.surface,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => setState(() => _priority = priority),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? color : palette.border,
                      width: selected ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(priority.icon, color: color, size: 22),
                      const SizedBox(height: 4),
                      Text(
                        priority.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? color : palette.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategorySelector(AppPalette palette) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TaskCategory.values.map((category) {
        final selected = _category == category;
        final color = category.color(palette);

        return Material(
          color: selected ? color.withValues(alpha: 0.14) : palette.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () => setState(() => _category = category),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? color : palette.border,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(category.icon, size: 17, color: color),
                  const SizedBox(width: 6),
                  Text(
                    category.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? color : palette.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildScheduleCard(AppPalette palette) {
    final today = JalaliDate.today();
    final tomorrow = today.addDays(1);
    final nextWeek = today.addDays(7);

    final selectedJalali =
        _dueDate != null ? JalaliDate.fromDateTime(_dueDate!) : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PresetDateChip(
                label: 'امروز',
                selected: selectedJalali?.isSameDay(today) ?? false,
                onTap: () => _setDueDate(today.toDateTime()),
              ),
              _PresetDateChip(
                label: 'فردا',
                selected: selectedJalali?.isSameDay(tomorrow) ?? false,
                onTap: () => _setDueDate(tomorrow.toDateTime()),
              ),
              _PresetDateChip(
                label: 'هفته بعد',
                selected: selectedJalali?.isSameDay(nextWeek) ?? false,
                onTap: () => _setDueDate(nextWeek.toDateTime()),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickJalaliDate,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 19,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      selectedJalali != null
                          ? selectedJalali.formatFull()
                          : 'انتخاب تاریخ از تقویم شمسی',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: selectedJalali != null
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: selectedJalali != null
                            ? palette.ink
                            : palette.inkMuted,
                      ),
                    ),
                  ),
                  if (_dueDate != null)
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _dueDate = null;
                          _hasReminder = false;
                          _reminderTime = null;
                        });
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        size: 19,
                        color: palette.danger,
                      ),
                      tooltip: 'حذف تاریخ',
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 16),
          Row(
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: _hasReminder ? palette.primary : palette.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: _hasReminder ? _pickReminderTime : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'یادآور اعلان',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_hasReminder && _reminderTime != null)
                        Text(
                          'ساعت ${formatTimePersian(_reminderTime!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Switch(
                value: _hasReminder,
                onChanged: (enabled) async {
                  if (!enabled) {
                    setState(() {
                      _hasReminder = false;
                      _reminderTime = null;
                    });
                    return;
                  }
                  await _pickReminderTime();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _setDueDate(DateTime date) {
    setState(() {
      _dueDate = date;
      if (_hasReminder && _reminderTime != null) {
        _reminderTime = DateTime(
          date.year,
          date.month,
          date.day,
          _reminderTime!.hour,
          _reminderTime!.minute,
        );
      }
    });
  }

  Future<void> _pickJalaliDate() async {
    final picked = await JalaliDatePickerSheet.show(
      context,
      initialDate: _dueDate,
    );
    if (picked != null) {
      _setDueDate(picked);
    }
  }

  Future<void> _pickReminderTime() async {
    final initial = _reminderTime != null
        ? TimeOfDay.fromDateTime(_reminderTime!)
        : TimeOfDay.now();

    final time = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (time == null) return;
    final base = _dueDate ?? DateTime.now();
    setState(() {
      _dueDate ??= DateTime(base.year, base.month, base.day);
      _hasReminder = true;
      _reminderTime = DateTime(
        base.year,
        base.month,
        base.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<TaskController>();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (_isEditing) {
      final updated = widget.task!.copyWith(
        title: title,
        description: description,
        priority: _priority,
        category: _category,
        isPinned: _isPinned,
        dueDate: _dueDate,
        hasReminder: _hasReminder,
        reminderTime: _reminderTime,
        subtasks: _subtasks,
      );
      await controller.updateTask(updated);
    } else {
      await controller.addTask(
        title: title,
        description: description,
        priority: _priority,
        category: _category,
        isPinned: _isPinned,
        dueDate: _dueDate,
        hasReminder: _hasReminder,
        reminderTime: _reminderTime,
        subtaskTitles: _subtasks.map((s) => s.title).toList(),
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'تغییرات وظیفه ذخیره شد' : 'وظیفه جدید ثبت شد',
        ),
      ),
    );
  }

  Future<void> _deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف وظیفه'),
        content: const Text('آیا از حذف این وظیفه مطمئن هستید؟'),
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
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    await context.read<TaskController>().deleteTask(widget.task!.id);
    if (!mounted) return;
    Navigator.pop(context);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: context.palette.inkSecondary,
      ),
    );
  }
}

class _PresetDateChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PresetDateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: palette.primaryContainer,
      backgroundColor: palette.surfaceMuted.withValues(alpha: 0.7),
      side: BorderSide(
        color: selected ? palette.primary : Colors.transparent,
      ),
      labelStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? palette.onPrimaryContainer : palette.inkSecondary,
      ),
    );
  }
}
