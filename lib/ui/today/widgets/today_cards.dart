import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/utils/dates.dart';

/// Shared frame of the dismissible cards on Today.
class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.shape,
    required this.title,
    required this.child,
    required this.onDismiss,
    this.actions = const [],
  });

  final IconData icon;
  final MShape shape;
  final String title;
  final Widget child;
  final VoidCallback onDismiss;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ShapeIcon(
                  shape: shape,
                  color: cs.secondaryContainer,
                  icon: icon,
                  iconColor: cs.onSecondaryContainer,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: text.titleMedium)),
                IconButton(
                  tooltip: 'Dispensar',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onDismiss,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(padding: const EdgeInsets.only(right: 12), child: child),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: actions,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Weekly recap: score, best day and strongest habit.
class WeekSummaryCard extends StatelessWidget {
  const WeekSummaryCard({
    super.key,
    required this.summary,
    required this.weekKey,
  });

  final WeekSummary summary;
  final String weekKey;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final delta = s.delta == 0
        ? 'igual à semana anterior'
        : '${s.delta > 0 ? '+' : ''}${s.delta} vs. semana anterior';

    return _NoticeCard(
      icon: Icons.auto_graph_rounded,
      shape: MShape.cookie12,
      title: 'Sua semana',
      onDismiss: () =>
          context.settings.update((x) => x.copyWith(dismissedSummary: weekKey)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  value: '${s.score}',
                  label: 'momentum · $delta',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SummaryStat(value: '${s.tasksDone}', label: 'tarefas'),
              ),
              Expanded(
                child: _SummaryStat(
                  value: '${s.habitChecks}',
                  label: 'check-ins',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (s.bestDay != null)
            _Line(
              icon: Icons.emoji_events_rounded,
              text:
                  'Melhor dia: ${Dates.weekdayLong(s.bestDay!.weekday)}, '
                  '${Dates.dayMonth(s.bestDay!)}',
            ),
          if (s.strongestHabit != null)
            _Line(
              icon: Icons.local_fire_department_rounded,
              text:
                  'Hábito mais forte: ${s.strongestHabit!.name} '
                  '(${(s.strongestRate * 100).round()}%)',
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Evening prompt to move today's unfinished tasks to tomorrow.
class PlanTomorrowCard extends StatelessWidget {
  const PlanTomorrowCard({super.key, required this.tasks});

  final List<Task> tasks;

  void _dismiss(BuildContext context) => context.settings.update(
    (s) => s.copyWith(dismissedPlan: Dates.key(Dates.today())),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final n = tasks.length;
    return _NoticeCard(
      icon: Icons.nightlight_round,
      shape: MShape.cookie9,
      title: 'Planejar amanhã',
      onDismiss: () => _dismiss(context),
      actions: [
        TextButton(
          clipBehavior: Clip.antiAlias,
          onPressed: () => _dismiss(context),
          child: const Text('Agora não'),
        ),
        FilledButton.icon(
          clipBehavior: Clip.antiAlias,
          icon: const Icon(Icons.east_rounded),
          label: Text(n == 1 ? 'Mover para amanhã' : 'Mover $n para amanhã'),
          onPressed: () {
            final undo = context.tasks.reschedule(
              tasks.map((t) => t.id),
              Dates.addDays(Dates.today(), 1),
            );
            context.haptic(HapticKind.medium);
            AppToast.show(
              context,
              n == 1
                  ? 'Tarefa movida para amanhã'
                  : '$n tarefas movidas para amanhã',
              icon: Icons.event_repeat_rounded,
              tone: ToastTone.success,
              actionLabel: 'Desfazer',
              onAction: undo,
            );
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            n == 1
                ? 'Ficou 1 tarefa aberta hoje.'
                : 'Ficaram $n tarefas abertas hoje.',
            style: text.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (final t in tasks.take(3))
            _Line(icon: t.category.icon, text: t.title),
          if (n > 3)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 26),
              child: Text(
                'e mais ${n - 3}',
                style: text.labelMedium!.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

/// Leading glyph for a task in reorder lists: its priority shape.
class TaskGlyph extends StatelessWidget {
  const TaskGlyph({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ShapeBlob(
      shape: task.priority.shape,
      color: task.priority.color(cs).withValues(alpha: 0.18),
      size: 24,
    );
  }
}

/// Headline number over a short label in the weekly summary.
class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: text.headlineSmall!.copyWith(color: cs.primary)),
        Text(
          label,
          style: text.labelMedium!.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
