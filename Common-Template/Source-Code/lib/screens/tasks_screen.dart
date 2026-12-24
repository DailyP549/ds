import 'package:material_ui/material_ui.dart';

import '../models/farm_task.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';

enum _TaskFilter { all, pending, done }

/// Checklist of farm tasks with add, filter, toggle and delete (with undo).
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  _TaskFilter _filter = _TaskFilter.all;

  Future<void> _openAddTaskDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AddTaskDialog(
        onSave: (title, detail) {
          widget.controller.addTask(title: title, detail: detail);
        },
      ),
    );
  }

  Future<void> _deleteTask(BuildContext context, FarmTask task) async {
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteTask(task.id);
    if (removed == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${task.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.controller.restoreTask(removed.$1, removed.$2);
            },
          ),
        ),
      );
  }

  List<FarmTask> _filterTasks(List<FarmTask> tasks) {
    return switch (_filter) {
      _TaskFilter.all => tasks,
      _TaskFilter.pending => tasks.where((t) => !t.done).toList(growable: false),
      _TaskFilter.done => tasks.where((t) => t.done).toList(growable: false),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tasks = widget.controller.tasks;
    final doneCount = widget.controller.completedTaskCount;
    final progress = tasks.isEmpty ? 0.0 : doneCount / tasks.length;
    final visible = _filterTasks(tasks);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('Farm tasks')),
            FilledButton.icon(
              key: const Key('add-task-button'),
              onPressed: () => _openAddTaskDialog(context),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                minimumSize: const Size(0, 42),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add task'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          tasks.isEmpty
              ? 'No farm tasks yet.'
              : 'Tap a task when it is completed. $doneCount of ${tasks.length} done.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12.5,
          ),
        ),
        if (tasks.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: colors.primaryContainer,
              color: colors.secondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final (value, label) in const <(_TaskFilter, String)>[
                (_TaskFilter.all, 'All'),
                (_TaskFilter.pending, 'Pending'),
                (_TaskFilter.done, 'Done'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(label, style: const TextStyle(fontSize: 11.5)),
                    selected: _filter == value,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => _filter = value),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        if (tasks.isEmpty)
          const EmptyState(
            icon: Icons.task_alt,
            title: 'No farm tasks',
            description: 'Add a task to keep your farm schedule on track.',
          )
        else if (visible.isEmpty)
          const EmptyState(
            icon: Icons.filter_alt_off_outlined,
            title: 'No tasks in this view',
            description: 'Switch filters to see your other tasks.',
          )
        else
          for (final task in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TaskCard(
                task: task,
                onToggle: () => widget.controller.toggleTask(task.id),
                onDelete: () => _deleteTask(context, task),
              ),
            ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final FarmTask task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      key: ValueKey<String>('task-${task.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 6, 10),
          child: Row(
            children: <Widget>[
              Checkbox(
                key: ValueKey<String>('task-checkbox-${task.id}'),
                value: task.done,
                onChanged: (_) => onToggle(),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                        decoration:
                            task.done ? TextDecoration.lineThrough : null,
                        color: task.done
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.detail,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (task.done)
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(
                    Icons.check_circle,
                    color: colors.secondary,
                    size: 20,
                  ),
                ),
              IconButton(
                key: ValueKey<String>('delete-task-${task.id}'),
                tooltip: 'Delete task',
                visualDensity: VisualDensity.compact,
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline,
                  size: 19,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
