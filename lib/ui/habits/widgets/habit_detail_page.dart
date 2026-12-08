import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/habits/view_models/habit_detail_stats.dart';
import 'package:momentum/ui/habits/widgets/habit_detail_sections.dart';
import 'package:momentum/ui/habits/widgets/habit_editor.dart';
import 'package:momentum/ui/habits/widgets/habit_widgets.dart';
import 'package:momentum/ui/shell/widgets/page_app_bar.dart';
import 'package:momentum/utils/dates.dart';

/// Habit detail – the whole page adopts the habit's own tonal palette.
class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.habits,
      builder: (context, _) {
        final habit = context.habits.byId(habitId);
        if (habit == null) return const Scaffold();
        return Theme(
          data: AppTheme.accented(
            Theme.of(context).colorScheme,
            habit.schemeOf(context),
          ),
          child: _Body(habit: habit),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.habit});

  final Habit habit;

  Future<void> _delete(BuildContext context) async {
    final streak = Insights.currentStreak(habit, Dates.today());
    final ok = await confirmDestructive(
      context,
      title: 'Excluir hábito?',
      message:
          '“${habit.name}” sai da sua lista. Você ainda pode desfazer logo '
          'depois.',
      confirmLabel: 'Excluir',
      details: [
        (
          icon: Icons.event_available_rounded,
          text: '${habit.completions.length} dias registrados',
        ),
        if (streak > 0)
          (
            icon: Icons.local_fire_department_rounded,
            text: 'Sequência atual de $streak dias',
          ),
        if (habit.reminder != null)
          (icon: Icons.notifications_off_rounded, text: 'Lembrete desativado'),
      ],
    );
    if (!ok || !context.mounted) return;
    context.haptic(HapticKind.heavy);
    final undo = context.habits.remove(habit.id);
    AppToast.undoable(context, 'Hábito “${habit.name}” excluído', undo);
    Navigator.pop(context);
  }

  void _toggleDay(BuildContext context, DateTime day) {
    final habits = context.habits;
    final before = habit;
    final nowDone = habits.toggle(habit.id, day);
    context.haptic(nowDone ? HapticKind.medium : HapticKind.selection);
    final label = Dates.sameDay(day, Dates.today())
        ? 'Hoje'
        : Dates.dayMonth(day);
    AppToast.show(
      context,
      nowDone ? '$label marcado como feito' : '$label desmarcado',
      icon: nowDone ? Icons.event_available_rounded : Icons.event_busy_rounded,
      tone: nowDone ? ToastTone.success : ToastTone.neutral,
      actionLabel: 'Desfazer',
      onAction: () {
        if (habits.byId(habit.id) != null) habits.update(before);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = HabitDetailStats.of(habit);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.canvas,
      body: ReadableWidth(
        child: CustomScrollView(
          slivers: [
            SliverAppBar.medium(
              title: Text(habit.name),
              actions: [
                IconButton.filledTonal(
                  tooltip: 'Editar hábito',
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => showHabitEditor(context, habit: habit),
                ),
                OverflowMenuButton(
                  items: [
                    OverflowMenuItem(
                      icon: Icons.delete_outline_rounded,
                      label: 'Excluir hábito',
                      destructive: true,
                      onPressed: () => _delete(context),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.list(
                children: [
                  HabitStreakCard(habit: habit, stats: stats),
                  const SizedBox(height: 12),
                  HabitTodayActions(habit: habit, stats: stats),
                  const SizedBox(height: 12),
                  HabitStatsRow(stats: stats),
                  const SectionHeader('Histórico'),
                  HabitHistoryCard(
                    habit: habit,
                    stats: stats,
                    onToggleDay: (d) => _toggleDay(context, d),
                  ),
                  const SectionHeader('Por dia da semana (8 semanas)'),
                  HabitWeekdayCard(stats: stats),
                ],
              ),
            ),
            const BottomClearance(fab: false),
          ],
        ),
      ),
    );
  }
}
