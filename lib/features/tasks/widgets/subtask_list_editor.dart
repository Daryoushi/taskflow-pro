import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/subtask.dart';

class SubtaskListEditor extends StatefulWidget {
  final List<Subtask> subtasks;
  final ValueChanged<List<Subtask>> onChanged;

  const SubtaskListEditor({
    super.key,
    required this.subtasks,
    required this.onChanged,
  });

  @override
  State<SubtaskListEditor> createState() => _SubtaskListEditorState();
}

class _SubtaskListEditorState extends State<SubtaskListEditor> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    final next = [
      ...widget.subtasks,
      Subtask(
        id: 'tmp_${DateTime.now().microsecondsSinceEpoch}',
        taskId: '',
        title: text,
        sortOrder: widget.subtasks.length,
      ),
    ];
    _inputController.clear();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addSubtask(),
                  decoration: const InputDecoration(
                    hintText: 'افزودن زیرکار جدید...',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _addSubtask,
                icon: const Icon(Icons.add_rounded),
                tooltip: 'افزودن زیرکار',
              ),
            ],
          ),
          if (widget.subtasks.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (var i = 0; i < widget.subtasks.length; i++)
              _SubtaskRow(
                subtask: widget.subtasks[i],
                onToggle: () {
                  final next = [...widget.subtasks];
                  next[i] = next[i].copyWith(
                    isCompleted: !next[i].isCompleted,
                  );
                  widget.onChanged(next);
                },
                onRemove: () {
                  final next = [...widget.subtasks]..removeAt(i);
                  widget.onChanged(next);
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _SubtaskRow extends StatelessWidget {
  final Subtask subtask;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  const _SubtaskRow({
    required this.subtask,
    required this.onToggle,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Checkbox(
            value: subtask.isCompleted,
            onChanged: (_) => onToggle(),
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: Text(
              subtask.title,
              style: TextStyle(
                fontSize: 13.5,
                color: subtask.isCompleted ? palette.inkMuted : palette.ink,
                decoration:
                    subtask.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: palette.inkMuted,
            ),
            tooltip: 'حذف زیرکار',
          ),
        ],
      ),
    );
  }
}
