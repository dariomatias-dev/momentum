import 'dart:math' as math;

import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/domain/achievements.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/utils/dates.dart';

/// Everything the Statistics screen renders, derived in one pass.
class StatsState {
  StatsState({
    required this.today,
    required this.score,
    required this.week,
    required this.activity,
    required this.categories,
    required this.bestWeekday,
    required this.bestStreak,
    this.streakHabit,
    required this.done30,
    required this.habitRates,
    required this.achievements,
    required this.weekSummary,
  }) : weekTotal = week.fold(0, (a, b) => a + b),
       maxActivity = math.max(1, activity.fold(0, math.max)),
       firstActivityDay = Dates.addDays(today, -(activity.length - 1));

  final DateTime today;
  final MomentumScore score;

  /// Completed tasks for each of the last 7 days (oldest first).
  final List<int> week;
  final int weekTotal;

  /// Daily activity (tasks + habits) for the heatmap, oldest first.
  final List<int> activity;
  final int maxActivity;
  final DateTime firstActivityDay;

  final Map<TaskCategory, int> categories;
  final int? bestWeekday;
  final int bestStreak;

  /// Habit holding [bestStreak], when there is one.
  final Habit? streakHabit;
  final int done30;

  /// Habits with their 30-day completion rate, best first.
  final List<(Habit habit, double rate)> habitRates;

  /// Milestones: unlocked first, then by closeness to the goal.
  final List<Achievement> achievements;
  final WeekSummary weekSummary;

  /// 0–1 heatmap intensity for [day].
  double intensity(DateTime day) {
    final i = Dates.daysBetween(firstActivityDay, day);
    if (i < 0 || i >= activity.length) return 0;
    return activity[i] / maxActivity;
  }
}

class StatsViewModel extends ViewModel<StatsState> {
  StatsViewModel({
    required TaskRepository tasks,
    required HabitRepository habits,
  }) : _tasks = tasks,
       _habits = habits,
       super([tasks, habits]);

  static const heatmapWeeks = 18;

  final TaskRepository _tasks;
  final HabitRepository _habits;

  @override
  StatsState compute() {
    final tasks = _tasks.tasks;
    final habits = _habits.habits;
    final today = Dates.today();
    Habit? top;
    var best = 0;
    for (final h in habits) {
      final streak = Insights.currentStreak(h, today);
      if (streak > best) (top, best) = (h, streak);
    }
    return StatsState(
      today: today,
      score: Insights.momentum(tasks, habits, today),
      week: Insights.completedPerDay(tasks, today, 7),
      activity: Insights.activity(tasks, habits, today, 7 * heatmapWeeks),
      categories: Insights.categoryBreakdown(tasks, today),
      bestWeekday: Insights.bestWeekday(tasks, habits, today),
      bestStreak: best,
      streakHabit: top,
      done30: Insights.completedPerDay(
        tasks,
        today,
        30,
      ).fold(0, (a, b) => a + b),
      habitRates: [
        for (final h in habits) (h, Insights.completionRate(h, today)),
      ]..sort((a, b) => b.$2.compareTo(a.$2)),
      achievements: Achievements.evaluate(tasks, habits, today)
        ..sort((a, b) {
          if (a.unlocked != b.unlocked) return a.unlocked ? -1 : 1;
          return b.ratio.compareTo(a.ratio);
        }),
      weekSummary: Insights.weekSummary(tasks, habits, today),
    );
  }
}
