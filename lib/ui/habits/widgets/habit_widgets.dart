import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/ui/core/presentation/theme_visuals.dart';
import 'package:momentum/ui/habits/widgets/habit_detail_page.dart';
import 'package:momentum/utils/dates.dart';

extension HabitScheme on Habit {
  ColorScheme schemeOf(BuildContext context) =>
      HabitColors.of(hue, Theme.of(context).brightness);
}

void openHabit(BuildContext context, Habit habit) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => HabitDetailPage(habitId: habit.id)),
  );
}

/// Main action on a habit for today: toggles it, or adds one step when the
/// habit has a numeric goal.
void toggleHabitToday(BuildContext context, Habit habit) {
  final habits = context.habits;
  final today = Dates.today();
  final before = habit;
  final done = habit.isCounter
      ? habits.increment(habit.id)
      : habits.toggle(habit.id);
  final after = habits.byId(habit.id)!;
  void undo() {
    if (habits.byId(habit.id) != null) habits.update(before);
  }

  if (habit.isCounter && !done) {
    final c = after.countOn(today);
    context.haptic(c == 0 ? HapticKind.selection : HapticKind.light);
    if (c == 0) return;
    AppToast.show(
      context,
      '${habit.name} · ${habit.countLabel(c)}',
      icon: Icons.add_circle_rounded,
      duration: const Duration(milliseconds: 1500),
    );
    return;
  }
  context.haptic(done ? HapticKind.heavy : HapticKind.selection);
  if (!done) return;
  final streak = Insights.currentStreak(after, today);
  AppToast.show(
    context,
    streak > 1
        ? '${habit.name} · $streak dias seguidos'
        : '${habit.name} concluído hoje',
    icon: Icons.local_fire_department_rounded,
    tone: ToastTone.success,
    duration: const Duration(milliseconds: 2500),
    actionLabel: 'Desfazer',
    onAction: undo,
  );
}

/// Marks or unmarks today as a day off, with undo.
void toggleHabitSkip(BuildContext context, Habit habit, [DateTime? day]) {
  final habits = context.habits;
  final before = habit;
  final skipped = habits.toggleSkip(habit.id, day);
  context.haptic(HapticKind.selection);
  AppToast.show(
    context,
    skipped ? 'Folga marcada. A sequência continua.' : 'Folga removida',
    icon: skipped ? Icons.beach_access_rounded : Icons.event_available_rounded,
    actionLabel: 'Desfazer',
    onAction: () {
      if (habits.byId(habit.id) != null) habits.update(before);
    },
  );
}

/// Quick actions for a habit on a given day (long press).
Future<void> showHabitActions(BuildContext context, Habit habit) {
  final today = Dates.today();
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (sheet) {
      final h = context.habits.byId(habit.id) ?? habit;
      final skipped = h.isSkippedOn(today);
      final count = h.countOn(today);
      return Padding(
        padding: EdgeInsets.only(bottom: sheetBottomGap(sheet, 16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: HabitAvatar(habit: h, done: h.isDoneOn(today), size: 40),
              title: Text(h.name),
              subtitle: Text(
                h.isCounter ? 'Hoje: ${h.countLabel(count)}' : h.scheduleLabel,
              ),
            ),
            const Divider(),
            if (h.isCounter && count > 0 && !skipped)
              ListTile(
                leading: const Icon(Icons.remove_circle_outline_rounded),
                title: const Text('Desfazer um passo'),
                onTap: () {
                  context.habits.setCount(h.id, today, count - 1);
                  Navigator.pop(sheet);
                },
              ),
            if (h.isScheduledOn(today))
              ListTile(
                leading: Icon(
                  skipped
                      ? Icons.event_available_rounded
                      : Icons.beach_access_rounded,
                ),
                title: Text(skipped ? 'Remover folga' : 'Folga hoje'),
                subtitle: skipped
                    ? null
                    : const Text('Não conta e não quebra a sequência'),
                onTap: () {
                  Navigator.pop(sheet);
                  toggleHabitSkip(context, h);
                },
              ),
            ListTile(
              leading: const Icon(Icons.insights_rounded),
              title: const Text('Ver detalhes'),
              onTap: () {
                Navigator.pop(sheet);
                openHabit(context, h);
              },
            ),
          ],
        ),
      );
    },
  );
}

extension HabitCounts on Habit {
  /// "3/8 copos"
  String countLabel(int count) =>
      '$count/$target${unit.isEmpty ? '' : ' $unit'}';
}

/// Habit avatar that morphs and spins a little when completed.
class HabitAvatar extends StatelessWidget {
  const HabitAvatar({
    super.key,
    required this.habit,
    required this.done,
    this.size = 64,
    this.heroTag,
  });

  final Habit habit;
  final bool done;
  final double size;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final hs = habit.schemeOf(context);
    final cs = Theme.of(context).colorScheme;
    final spec = Motion.spatialFast(context);
    final today = Dates.today();
    final skipped = !done && habit.isSkippedOn(today);
    final count = habit.countOn(today);
    final partial = habit.isCounter && !done && count > 0;
    if (skipped) {
      return SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: cs.surfaceContainerHighest,
            shape: PolarShapeBorder(habit.shape),
          ),
          child: Icon(
            Icons.beach_access_rounded,
            size: size * 0.4,
            color: cs.onSurfaceVariant,
          ),
        ),
      );
    }
    Widget avatar = BurstOnActivate(
      active: done,
      color: hs.primary,
      spread: 0.8,
      child: AnimatedShape(
        shape: done ? MShape.sunny : habit.shape,
        color: done ? hs.primary : hs.primaryContainer,
        size: size,
        rotation: done ? 0.125 : 0,
        child: AnimatedSwitcher(
          duration: spec.duration,
          switchInCurve: spec.curve,
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: partial
              ? Text(
                  '$count/${habit.target}',
                  key: const ValueKey('count'),
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    color: hs.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.24,
                  ),
                )
              : Icon(
                  done ? Icons.check_rounded : habit.icon,
                  key: ValueKey(done),
                  size: size * 0.44,
                  color: done ? hs.onPrimary : hs.onPrimaryContainer,
                ),
        ),
      ),
    );
    if (habit.isCounter && !done) {
      avatar = Stack(
        alignment: Alignment.center,
        children: [
          avatar,
          SizedBox.square(
            dimension: size + 8,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: count / habit.target),
              duration: Motion.spatial(context).duration,
              curve: Motion.spatial(context).curve,
              builder: (context, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 3,
                strokeCap: StrokeCap.round,
                color: hs.primary,
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
        ],
      );
    }
    if (heroTag != null) {
      avatar = Hero(tag: heroTag!, child: avatar);
    }
    return avatar;
  }
}

/// Large tactile habit button for the Today screen.
class HabitPebble extends StatelessWidget {
  const HabitPebble({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final today = Dates.today();
    final done = habit.isDoneOn(today);
    final skipped = habit.isSkippedOn(today);
    final state = skipped
        ? 'folga hoje'
        : done
        ? 'concluído hoje'
        : habit.isCounter
        ? habit.countLabel(habit.countOn(today))
        : 'pendente hoje';
    return SizedBox(
      width: 92,
      child: Pressable(
        semanticLabel:
            '${habit.name}, $state. '
            'Toque para ${habit.isCounter ? 'somar' : 'alternar'}, '
            'segure para mais opções.',
        onTap: skipped
            ? () => toggleHabitSkip(context, habit)
            : () => toggleHabitToday(context, habit),
        onLongPress: () => showHabitActions(context, habit),
        child: Column(
          children: [
            HabitAvatar(habit: habit, done: done, size: 68),
            const SizedBox(height: 10),
            Text(
              habit.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge!.copyWith(
                color: done || skipped ? cs.onSurfaceVariant : cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Last 7 days as small shapes: filled = done, outlined = missed,
/// faint dot = not scheduled.
class WeekDots extends StatelessWidget {
  const WeekDots({super.key, required this.habit, required this.scheme});

  final Habit habit;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final today = Dates.today();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 6; i >= 0; i--)
          _WeekDot(
            habit: habit,
            scheme: scheme,
            day: Dates.addDays(today, -i),
            isToday: i == 0,
          ),
      ],
    );
  }
}

/// One day of [WeekDots]: weekday letter over the day's state.
class _WeekDot extends StatelessWidget {
  const _WeekDot({
    required this.habit,
    required this.scheme,
    required this.day,
    required this.isToday,
  });

  final Habit habit;
  final ColorScheme scheme;
  final DateTime day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final d = day;
    final skipped = habit.isSkippedOn(d);
    final scheduled = habit.isScheduledOn(d) && !skipped;
    final done = habit.isDoneOn(d);
    final missed = scheduled && !done && !isToday;
    return Column(
      children: [
        Text(
          Dates.weekdayLetter(d.weekday),
          style: text.labelSmall!.copyWith(
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w900 : null,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox.square(
          dimension: 22,
          child: skipped
              ? Icon(
                  Icons.beach_access_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                )
              : done
              ? ShapeBlob(shape: habit.shape, color: scheme.primary, size: 22)
              : Center(
                  child: Container(
                    width: scheduled ? 18 : 6,
                    height: scheduled ? 18 : 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheduled ? null : scheme.outlineVariant,
                      border: scheduled
                          ? Border.all(
                              color: missed
                                  ? scheme.outline
                                  : scheme.primary.withValues(alpha: 0.6),
                              width: 2,
                            )
                          : null,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
