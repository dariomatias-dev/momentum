import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/habits/widgets/habit_widgets.dart';
import 'package:momentum/utils/dates.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({super.key, required this.habit, required this.streak});

  final Habit habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final hs = habit.schemeOf(context);
    final text = Theme.of(context).textTheme;
    final today = Dates.today();
    final done = habit.isDoneOn(today);
    final scheduledToday = habit.isScheduledOn(today);
    final skipped = habit.isSkippedOn(today);
    final status = !scheduledToday
        ? 'Não agendado hoje · ${habit.scheduleLabel}'
        : skipped
        ? 'Folga hoje · ${habit.scheduleLabel}'
        : habit.isCounter
        ? 'Hoje: ${habit.countLabel(habit.countOn(today))}'
        : habit.scheduleLabel;

    return Card(
      color: Theme.of(context).colorScheme.card,
      child: InkWell(
        onTap: () => openHabit(context, habit),
        onLongPress: () => showHabitActions(context, habit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Pressable(
                    semanticLabel: done
                        ? 'Desmarcar ${habit.name} hoje'
                        : 'Marcar ${habit.name} como feito hoje',
                    onTap: skipped
                        ? () => toggleHabitSkip(context, habit)
                        : () => toggleHabitToday(context, habit),
                    child: HabitAvatar(
                      habit: habit,
                      done: done,
                      size: 60,
                      heroTag: 'habit-${habit.id}',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: text.titleLarge!.copyWith(color: hs.onSurface),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          status,
                          style: text.bodyMedium!.copyWith(
                            color: hs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (streak > 0)
                    StatusPill(
                      icon: Icons.local_fire_department_rounded,
                      label: '$streak',
                      emphasized: true,
                      semanticsLabel: 'Sequência de $streak dias',
                      foreground: streak >= 3
                          ? hs.onPrimaryContainer
                          : hs.onSurfaceVariant,
                      background: streak >= 3
                          ? hs.primaryContainer
                          : hs.surfaceContainerHighest,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              WeekDots(habit: habit, scheme: hs),
            ],
          ),
        ),
      ),
    );
  }
}
