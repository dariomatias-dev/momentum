import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/habits/view_models/habit_detail_stats.dart';
import 'package:momentum/ui/habits/widgets/habit_widgets.dart';
import 'package:momentum/utils/dates.dart';

/// Avatar, schedule and the current streak, the first thing on the page.
class HabitStreakCard extends StatelessWidget {
  const HabitStreakCard({super.key, required this.habit, required this.stats});

  final Habit habit;
  final HabitDetailStats stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = stats.doneToday;
    final current = stats.currentStreak;
    return Card(
      color: cs.card,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            HabitAvatar(
              habit: habit,
              done: done,
              size: 96,
              heroTag: 'habit-${habit.id}',
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.reminder == null
                        ? habit.scheduleLabel
                        : '${habit.scheduleLabel} · '
                              '${Dates.clock(habit.reminder!)}',
                    style: text.labelLarge!.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AnimatedNumber(
                        value: current,
                        style: text.displayMedium!.emphasized.copyWith(
                          color: cs.onSurface,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          current == 1 ? 'dia\nseguido' : 'dias\nseguidos',
                          style: text.labelLarge!.copyWith(
                            color: cs.onSurface,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Main check-in button plus "one less" and "day off" when they apply.
class HabitTodayActions extends StatelessWidget {
  const HabitTodayActions({
    super.key,
    required this.habit,
    required this.stats,
  });

  final Habit habit;
  final HabitDetailStats stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final today = stats.today;
    final done = stats.doneToday;
    final skipped = stats.skippedToday;
    final main = SizedBox(
      height: 64,
      child: FilledButton.icon(
        clipBehavior: Clip.antiAlias,
        style: FilledButton.styleFrom(
          backgroundColor: done ? cs.secondaryContainer : cs.primary,
          foregroundColor: done ? cs.onSecondaryContainer : cs.onPrimary,
          textStyle: text.titleLarge,
        ),
        onPressed: skipped
            ? () => toggleHabitSkip(context, habit)
            : () => toggleHabitToday(context, habit),
        icon: Icon(
          skipped
              ? Icons.event_available_rounded
              : done
              ? Icons.undo_rounded
              : habit.isCounter
              ? Icons.add_circle_rounded
              : Icons.check_circle_rounded,
          size: 28,
        ),
        label: Text(
          skipped
              ? 'Remover folga'
              : done
              ? (habit.isCounter ? 'Recomeçar hoje' : 'Desfazer hoje')
              : habit.isCounter
              ? 'Somar · ${habit.countLabel(habit.countOn(today))}'
              : 'Marcar hoje',
        ),
      ),
    );
    if (skipped || !habit.isScheduledOn(today)) return main;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        main,
        const SizedBox(height: 8),
        Row(
          children: [
            if (habit.isCounter && habit.countOn(today) > 0) ...[
              Expanded(
                child: OutlinedButton.icon(
                  clipBehavior: Clip.antiAlias,
                  icon: const Icon(Icons.remove_rounded),
                  label: const Text('Um a menos'),
                  onPressed: () => context.habits.setCount(
                    habit.id,
                    today,
                    habit.countOn(today) - 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (!done)
              Expanded(
                child: OutlinedButton.icon(
                  clipBehavior: Clip.antiAlias,
                  icon: const Icon(Icons.beach_access_rounded),
                  label: const Text('Folga hoje'),
                  onPressed: () => toggleHabitSkip(context, habit),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Best streak and 30-day rate side by side.
class HabitStatsRow extends StatelessWidget {
  const HabitStatsRow({super.key, required this.stats});

  final HabitDetailStats stats;

  @override
  Widget build(BuildContext context) {
    final best = stats.bestStreak;
    final rate = stats.rate30;
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Recorde de dias',
            value: '$best',
            shape: MShape.sunny,
            icon: Icons.emoji_events_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            label: 'Taxa em 30 dias',
            value: '${(rate * 100).round()}%',
            shape: MShape.clover4,
            icon: Icons.percent_rounded,
          ),
        ),
      ],
    );
  }
}

/// Editable calendar: tap toggles a day, long press marks a day off.
class HabitHistoryCard extends StatelessWidget {
  const HabitHistoryCard({
    super.key,
    required this.habit,
    required this.stats,
    required this.onToggleDay,
  });

  final Habit habit;
  final HabitDetailStats stats;
  final ValueChanged<DateTime> onToggleDay;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final today = stats.today;
    final created = stats.created;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CalendarHeatmap(
              end: today,
              weeks: 16,
              intensity: (d) => habit.isDoneOn(d) ? 1 : 0,
              isMarked: habit.isDoneOn,
              isOutlined: habit.isSkippedOn,
              onLongPressDay: (d) => toggleHabitSkip(context, habit, d),
              isDisabled: (d) => !habit.isScheduledOn(d) || d.isBefore(created),
              onTapDay: onToggleDay,
            ),
            const SizedBox(height: 12),
            Text(
              'Toque em um dia para corrigir o histórico. '
              'Segure para marcar folga.',
              style: text.bodySmall!.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Completions per weekday over the last eight weeks.
class HabitWeekdayCard extends StatelessWidget {
  const HabitWeekdayCard({super.key, required this.stats});

  final HabitDetailStats stats;

  @override
  Widget build(BuildContext context) {
    final today = stats.today;
    final perWeekday = stats.perWeekday;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
        child: SpringBarChart(
          values: perWeekday,
          labels: [for (var w = 1; w <= 7; w++) Dates.weekdayLetter(w)],
          highlight: today.weekday - 1,
          semanticsLabel: 'Conclusões por dia da semana',
        ),
      ),
    );
  }
}

/// Icon, value and label for one headline number.
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.shape,
    required this.icon,
  });

  final String label;
  final String value;
  final MShape shape;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      color: cs.card,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ShapeIcon(
              shape: shape,
              color: cs.primaryContainer,
              icon: icon,
              iconColor: cs.onPrimaryContainer,
              size: 44,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: text.headlineSmall!.emphasized.copyWith(
                      color: cs.onSurface,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium!.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
