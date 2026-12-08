import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/habits/widgets/habit_editor.dart';
import 'package:momentum/ui/habits/widgets/habit_widgets.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';
import 'package:momentum/ui/tasks/widgets/task_editor.dart';
import 'package:momentum/ui/tasks/widgets/task_tile.dart';
import 'package:momentum/utils/dates.dart';

class AllClearCard extends StatelessWidget {
  const AllClearCard({super.key, required this.hasDone});
  final bool hasDone;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ShapeIcon(
              shape: MShape.flower,
              color: cs.secondaryContainer,
              icon: hasDone
                  ? Icons.celebration_rounded
                  : Icons.wb_sunny_rounded,
              iconColor: cs.onSecondaryContainer,
              size: 56,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                hasDone
                    ? 'Todas as tarefas de hoje concluídas.'
                    : 'Nenhuma tarefa para hoje.',
                style: text.titleMedium,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Nova tarefa',
              onPressed: () => showTaskEditor(context),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class DoneToggle extends StatelessWidget {
  const DoneToggle({
    super.key,
    required this.count,
    required this.expanded,
    required this.onTap,
  });

  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spec = Motion.spatial(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        clipBehavior: Clip.antiAlias,
        onPressed: onTap,
        icon: AnimatedRotation(
          turns: expanded ? 0.5 : 0,
          duration: spec.duration,
          curve: spec.curve,
          child: const Icon(Icons.expand_more_rounded),
        ),
        label: Text('Concluídas hoje · $count'),
      ),
    );
  }
}

class DoneTaskList extends StatelessWidget {
  const DoneTaskList({super.key, required this.tasks, required this.visible});

  final List<Task> tasks;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final spec = Motion.spatial(context);
    return AnimatedSize(
      duration: spec.duration,
      curve: spec.curve,
      alignment: Alignment.topCenter,
      child: visible
          ? SegmentedGroup(
              children: [
                for (final t in tasks) TaskTile(key: ValueKey(t.id), task: t),
              ],
            )
          : const SizedBox(width: double.infinity),
    );
  }
}

/// Today's habits: a horizontal strip on phones, a wrapping grid when the
/// page has room for it.
class TodayHabitStrip extends StatelessWidget {
  const TodayHabitStrip({super.key, required this.habits, required this.wrap});

  final List<Habit> habits;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    if (wrap) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(
          spacing: 8,
          runSpacing: 12,
          children: [
            for (final (i, h) in habits.indexed)
              Entrance(
                index: i + 1,
                child: HabitPebble(habit: h),
              ),
          ],
        ),
      );
    }
    return SizedBox(
      height: 132,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: habits.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) => Entrance(
          index: i + 1,
          child: HabitPebble(habit: habits[i]),
        ),
      ),
    );
  }
}

class TodayHeader extends StatelessWidget {
  const TodayHeader({super.key, required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 8, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Dates.heroDate(now),
                  style: text.labelLarge!.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(Dates.greeting(now), style: text.headlineMedium),
                ),
              ],
            ),
          ),
          const SettingsAction(),
        ],
      ),
    );
  }
}

class TodayWelcome extends StatelessWidget {
  const TodayWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.rocket_launch_rounded,
      title: 'Bem-vindo ao Momentum',
      graphic: const AppLogo(size: 96),
      message:
          'Organize tarefas, cultive hábitos e veja seu ritmo crescer '
          'a cada dia.',
      shape: MShape.cookie12,
      action: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          FilledButton.icon(
            clipBehavior: Clip.antiAlias,
            onPressed: () => showTaskEditor(context),
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Primeira tarefa'),
          ),
          FilledButton.tonalIcon(
            clipBehavior: Clip.antiAlias,
            onPressed: () => showHabitEditor(context),
            icon: const Icon(Icons.self_improvement_rounded),
            label: const Text('Novo hábito'),
          ),
          TextButton(
            clipBehavior: Clip.antiAlias,
            onPressed: () {
              context.scope.data.loadSample();
              AppToast.show(
                context,
                'Dados de exemplo carregados. Explore à vontade!',
                icon: Icons.auto_awesome_rounded,
                tone: ToastTone.success,
              );
            },
            child: const Text('Explorar com dados de exemplo'),
          ),
        ],
      ),
    );
  }
}
