import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/ui/tasks/widgets/task_editor.dart';
import 'package:momentum/utils/dates.dart';

/// A task row: swipe right to complete, left to delete, tap to edit.
///
/// Completing via the checkbox is *optimistic*: the row shows the finished
/// state immediately (morphing check, burst, drawn strikethrough) and only
/// commits after a short beat, so the row doesn't jump to another section
/// before the user has seen the result of their tap.
class TaskTile extends StatefulWidget {
  const TaskTile({super.key, required this.task, this.showDue = true});

  final Task task;
  final bool showDue;

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool _pendingDone = false;
  Timer? _commit;
  late TaskRepository _tasks;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tasks = context.tasks;
  }

  Task get task => widget.task;
  bool get _done => task.isDone || _pendingDone;

  @override
  void didUpdateWidget(TaskTile old) {
    super.didUpdateWidget(old);
    if (task.isDone) _pendingDone = false;
  }

  @override
  void dispose() {
    // Never lose a tap: flush a pending completion.
    if (_commit?.isActive ?? false) {
      _commit!.cancel();
      _completeNow();
    }
    super.dispose();
  }

  void _completeNow() {
    if (!(_tasks.byId(task.id)?.isDone ?? true)) _tasks.toggle(task.id);
  }

  void _onCheck() {
    if (_done) {
      _commit?.cancel();
      setState(() => _pendingDone = false);
      if (task.isDone) context.tasks.toggle(task.id);
      context.haptic(HapticKind.selection);
      return;
    }
    context.haptic(HapticKind.medium);
    setState(() => _pendingDone = true);
    final id = task.id;
    final tasks = context.tasks;
    _commit = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      _completeNow();
      final next = task.recurrence?.nextAfter(task.due ?? Dates.today());
      AppToast.show(
        context,
        next == null
            ? 'Tarefa concluída'
            : 'Concluída · próxima ${Dates.relative(next).toLowerCase()}',
        icon: next == null ? Icons.task_alt_rounded : Icons.repeat_rounded,
        tone: ToastTone.success,
        actionLabel: 'Desfazer',
        onAction: () {
          if (tasks.byId(id)?.isDone ?? false) tasks.toggle(id);
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final today = Dates.today();
    final overdue = task.isOverdue(today);

    return Dismissible(
      key: ValueKey('dismiss-${task.id}'),
      // The enclosing SegmentedGroup animates the collapse, so the row
      // must not resize itself.
      resizeDuration: null,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.4,
      },
      background: _SwipeBackground(
        color: cs.primary,
        onColor: cs.onPrimary,
        icon: _done ? Icons.undo_rounded : Icons.check_rounded,
        label: _done ? 'Reabrir' : 'Concluir',
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _SwipeBackground(
        color: cs.error,
        onColor: cs.onError,
        icon: Icons.delete_rounded,
        label: 'Excluir',
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          final wasDone = task.isDone;
          context.haptic(HapticKind.medium);
          context.tasks.toggle(task.id);
          AppToast.show(
            context,
            wasDone ? 'Tarefa reaberta' : 'Tarefa concluída',
            icon: wasDone ? Icons.replay_rounded : Icons.task_alt_rounded,
            tone: ToastTone.success,
          );
          return false;
        }
        return true;
      },
      onDismissed: (_) {
        context.haptic(HapticKind.heavy);
        final undo = context.tasks.remove(task.id);
        AppToast.undoable(context, '“${task.title}” excluída', undo);
      },
      child: InkWell(
        onTap: () => showTaskEditor(context, task: task),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
          child: Row(
            children: [
              BurstOnActivate(
                active: _done,
                color: cs.primary,
                child: ShapeCheck(
                  checked: _done,
                  shape: task.priority.shape,
                  color: task.priority.color(cs),
                  semanticLabel:
                      '${task.title}, prioridade ${task.priority.label.toLowerCase()}',
                  onChanged: (_) => _onCheck(),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StrikeText(
                      task.title,
                      struck: _done,
                      lineColor: cs.onSurfaceVariant,
                      style: text.titleMedium!.copyWith(
                        color: _done
                            ? cs.onSurfaceVariant.withValues(alpha: 0.75)
                            : cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedOpacity(
                      opacity: _done ? 0.6 : 1,
                      duration: Durations.medium1,
                      child: _Meta(
                        task: task,
                        overdue: overdue && !_done,
                        showDue: widget.showDue,
                      ),
                    ),
                    if (task.subtasks.isNotEmpty && !_done)
                      _Checklist(task: task),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.task,
    required this.overdue,
    required this.showDue,
  });

  final Task task;
  final bool overdue;
  final bool showDue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelMedium!
        .copyWith(color: cs.onSurfaceVariant);
    final items = <Widget>[
      if (task.priority.index >= Priority.high.index && !task.isDone)
        StatusPill(
          label: task.priority.label,
          foreground: task.priority.color(cs),
          size: PillSize.small,
        ),
      if (showDue && task.due != null)
        IconLabel(
          dense: true,
          icon: overdue ? Icons.schedule_rounded : Icons.event_rounded,
          text: overdue
              ? 'Atrasada · ${Dates.relative(task.due!)}'
              : Dates.relative(task.due!),
          style: overdue
              ? style.copyWith(color: cs.error, fontWeight: FontWeight.w800)
              : style,
          color: overdue ? cs.error : cs.onSurfaceVariant,
        ),
      if (task.time != null)
        IconLabel(
          dense: true,
          icon: Icons.schedule_rounded,
          text: Dates.clock(task.time!),
          style: style,
          color: cs.onSurfaceVariant,
        ),
      if (task.subtasks.isNotEmpty)
        IconLabel(
          dense: true,
          icon: Icons.checklist_rounded,
          text: '${task.subtasksDone}/${task.subtasks.length}',
          style: style,
          color: cs.onSurfaceVariant,
        ),
      IconLabel(
        dense: true,
        icon: task.category.icon,
        text: task.category.label,
        style: style,
        color: cs.onSurfaceVariant,
      ),
      if (task.recurrence != null)
        Tooltip(
          message: task.recurrence!.label,
          child: Icon(
            Icons.repeat_rounded,
            size: 16,
            color: cs.onSurfaceVariant,
          ),
        ),
      if (task.remind)
        Icon(Icons.notifications_rounded, size: 16, color: cs.onSurfaceVariant),
      if (task.notes.isNotEmpty)
        Icon(Icons.notes_rounded, size: 16, color: cs.onSurfaceVariant),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: items,
    );
  }
}

/// Inline checklist of an open task; items toggle in place.
class _Checklist extends StatelessWidget {
  const _Checklist({required this.task});

  final Task task;

  static const _max = 4;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final items = task.subtasks.take(_max);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in items)
            Semantics(
              checked: s.done,
              button: true,
              label: s.title,
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppShapes.small),
                onTap: () {
                  context.haptic(HapticKind.selection);
                  context.tasks.toggleSubtask(task.id, s.id);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        s.done
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 20,
                        color: s.done ? cs.primary : cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium!.copyWith(
                            color: s.done ? cs.onSurfaceVariant : cs.onSurface,
                            decoration: s.done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (task.subtasks.length > _max)
            Padding(
              padding: const EdgeInsets.only(left: 28, top: 2),
              child: Text(
                '+${task.subtasks.length - _max} itens',
                style: text.labelMedium!.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.onColor,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final Color color;
  final Color onColor;
  final IconData icon;
  final String label;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final left = alignment == Alignment.centerLeft;
    return ColoredBox(
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: left
              ? MainAxisAlignment.start
              : MainAxisAlignment.end,
          children: [
            Icon(icon, color: onColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge!
                  .copyWith(color: onColor),
            ),
          ],
        ),
      ),
    );
  }
}
