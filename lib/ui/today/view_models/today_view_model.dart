import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/settings_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/utils/dates.dart';

/// What the Today screen renders.
class TodayState {
  const TodayState({
    required this.today,
    required this.open,
    required this.done,
    required this.habits,
    required this.progress,
    required this.momentum,
    required this.isEmpty,
    required this.summary,
    required this.summaryKey,
    required this.planCandidates,
  });

  final DateTime today;

  /// Today's open tasks: manual order when set, otherwise overdue first,
  /// then by time and priority.
  final List<Task> open;
  final List<Task> done;

  /// Habits scheduled for today.
  final List<Habit> habits;
  final Progress progress;
  final MomentumScore momentum;

  /// No tasks and no habits at all: show onboarding.
  final bool isEmpty;

  /// Weekly recap, shown on Sundays and Mondays until dismissed.
  final WeekSummary? summary;
  final String summaryKey;

  /// Open tasks for today or earlier, offered in the evening to move to
  /// tomorrow. Empty when the card shouldn't show.
  final List<Task> planCandidates;
}

class TodayViewModel extends ViewModel<TodayState> {
  TodayViewModel({
    required TaskRepository tasks,
    required HabitRepository habits,
    required SettingsRepository settings,
    this.clock = DateTime.now,
  }) : _tasks = tasks,
       _habits = habits,
       _settings = settings,
       super([tasks, habits, settings]);

  final TaskRepository _tasks;
  final HabitRepository _habits;
  final SettingsRepository _settings;

  /// Current time source (fixed in tests).
  final DateTime Function() clock;

  /// Hour from which "plan tomorrow" is offered.
  static const planHour = 18;

  static int _compare(Task a, Task b, DateTime today) {
    if (a.position != null || b.position != null) {
      if (a.position == null) return 1;
      if (b.position == null) return -1;
      return a.position!.compareTo(b.position!);
    }
    final o = (b.isOverdue(today) ? 1 : 0) - (a.isOverdue(today) ? 1 : 0);
    if (o != 0) return o;
    if (a.time != b.time) {
      if (a.time == null) return 1;
      if (b.time == null) return -1;
      return a.time!.compareTo(b.time!);
    }
    return b.priority.index.compareTo(a.priority.index);
  }

  @override
  TodayState compute() {
    final all = _tasks.tasks;
    final habits = _habits.habits;
    final settings = _settings.value;
    final now = clock();
    final today = Dates.today(now);
    final todays = Insights.tasksForToday(all, today);
    final summaryKey = Dates.key(Dates.startOfWeek(Dates.addDays(today, -1)));
    final showSummary =
        (today.weekday == DateTime.sunday ||
            today.weekday == DateTime.monday) &&
        settings.dismissedSummary != summaryKey;
    final summary = showSummary
        ? Insights.weekSummary(all, habits, today)
        : null;
    final showPlan =
        now.hour >= planHour && settings.dismissedPlan != Dates.key(today);
    return TodayState(
      today: today,
      open: todays.where((t) => !t.isDone).toList()
        ..sort((a, b) => _compare(a, b, today)),
      done: todays.where((t) => t.isDone).toList(),
      habits: habits.where((h) => h.isScheduledOn(today)).toList(),
      progress: Insights.todayProgress(all, habits, today),
      momentum: Insights.momentum(all, habits, today),
      isEmpty: all.isEmpty && habits.isEmpty,
      summary: summary == null || summary.isEmpty ? null : summary,
      summaryKey: summaryKey,
      planCandidates: showPlan ? Insights.openUntilToday(all, today) : const [],
    );
  }
}
