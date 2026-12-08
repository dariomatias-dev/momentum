import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/utils/dates.dart';

class Progress {
  const Progress(this.done, this.total, [double? score])
    : score = score ?? done * 1.0;
  final int done;
  final int total;

  /// [done] plus partial credit (checklists, habit counters).
  final double score;
  double get ratio => total == 0 ? 0 : (score / total).clamp(0, 1);
  bool get isComplete => total > 0 && done >= total;
}

/// The last seven days at a glance.
class WeekSummary {
  const WeekSummary({
    required this.score,
    required this.delta,
    required this.tasksDone,
    required this.habitChecks,
    required this.bestDay,
    required this.strongestHabit,
    required this.strongestRate,
  });

  final int score;
  final int delta;
  final int tasksDone;
  final int habitChecks;

  /// Day with the most activity, or null when the week was empty.
  final DateTime? bestDay;
  final Habit? strongestHabit;
  final double strongestRate;

  bool get isEmpty => tasksDone == 0 && habitChecks == 0;
}

class MomentumScore {
  const MomentumScore(this.score, this.previous);

  /// 0–100 blend of habit adherence, task throughput and consistency.
  final int score;
  final int previous;
  int get delta => score - previous;
}

/// Pure functions over tasks and habits. No Flutter, no I/O.
abstract final class Insights {
  // ---------------------------------------------------------------- tasks --

  /// Tasks relevant to [today]: due today or overdue (open), plus tasks
  /// finished today.
  static List<Task> tasksForToday(List<Task> tasks, DateTime today) {
    final day = Dates.dayOf(today);
    return [
      for (final t in tasks)
        if (t.isDone
            ? Dates.sameDay(t.completedAt!, day)
            : t.due != null && !t.due!.isAfter(day))
          t,
    ];
  }

  static Progress todayProgress(
    List<Task> tasks,
    List<Habit> habits,
    DateTime today,
  ) {
    final todays = tasksForToday(tasks, today);
    final due = habits.where((h) => h.isDueOn(today)).toList();
    return Progress(
      todays.where((t) => t.isDone).length +
          due.where((h) => h.isDoneOn(today)).length,
      todays.length + due.length,
      todays.fold<double>(0, (s, t) => s + t.completion) +
          due.fold<double>(0, (s, h) => s + h.ratioOn(today)),
    );
  }

  /// Completed-task counts per day, oldest first, ending at [today].
  static List<int> completedPerDay(List<Task> tasks, DateTime today, int days) {
    final start = Dates.addDays(Dates.dayOf(today), -(days - 1));
    final counts = List<int>.filled(days, 0);
    for (final t in tasks) {
      if (!t.isDone) continue;
      final i = Dates.daysBetween(start, t.completedAt!);
      if (i >= 0 && i < days) counts[i]++;
    }
    return counts;
  }

  /// Open tasks due today or earlier: candidates for "plan tomorrow".
  static List<Task> openUntilToday(List<Task> tasks, DateTime today) {
    final day = Dates.dayOf(today);
    return [
      for (final t in tasks)
        if (!t.isDone && t.due != null && !t.due!.isAfter(day)) t,
    ];
  }

  static int tasksCompleted(List<Task> tasks) =>
      tasks.where((t) => t.isDone).length;

  static Map<TaskCategory, int> categoryBreakdown(
    List<Task> tasks,
    DateTime today, {
    int days = 30,
  }) {
    final from = Dates.addDays(Dates.dayOf(today), -(days - 1));
    final map = {for (final c in TaskCategory.values) c: 0};
    for (final t in tasks) {
      if (t.isDone && !t.completedAt!.isBefore(from)) {
        map[t.category] = map[t.category]! + 1;
      }
    }
    return map;
  }

  // --------------------------------------------------------------- habits --

  static bool _existed(Habit h, DateTime day) =>
      !Dates.dayOf(day).isBefore(Dates.dayOf(h.createdAt));

  /// Consecutive scheduled days completed. Days off are ignored, and an
  /// unfinished *today* doesn't break the streak – the day isn't over yet.
  static int currentStreak(Habit h, DateTime today) {
    var streak = 0;
    var d = Dates.dayOf(today);
    for (var i = 0; i < 800 && _existed(h, d); i++, d = Dates.addDays(d, -1)) {
      if (!h.isDueOn(d)) continue;
      if (h.isDoneOn(d)) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }

  static int bestStreak(Habit h, DateTime today) {
    var best = 0, run = 0;
    final end = Dates.dayOf(today);
    for (
      var d = Dates.dayOf(h.createdAt);
      !d.isAfter(end);
      d = Dates.addDays(d, 1)
    ) {
      if (!h.isDueOn(d)) continue;
      if (h.isDoneOn(d)) {
        run++;
        if (run > best) best = run;
      } else if (!Dates.sameDay(d, end)) {
        run = 0;
      }
    }
    return best;
  }

  /// Share of scheduled days completed in the last [days] (today counts only
  /// once it's done).
  static double completionRate(Habit h, DateTime today, {int days = 30}) {
    var scheduled = 0, done = 0;
    final end = Dates.dayOf(today);
    for (var i = 0; i < days; i++) {
      final d = Dates.addDays(end, -i);
      if (!_existed(h, d)) break;
      if (!h.isDueOn(d)) continue;
      final isDone = h.isDoneOn(d);
      if (i == 0 && !isDone) continue;
      scheduled++;
      if (isDone) done++;
    }
    return scheduled == 0 ? 0 : done / scheduled;
  }

  // ------------------------------------------------------------- combined --

  /// Activity (tasks completed + habits done) per day, oldest first.
  static List<int> activity(
    List<Task> tasks,
    List<Habit> habits,
    DateTime today,
    int days,
  ) {
    final counts = completedPerDay(tasks, today, days);
    final start = Dates.addDays(Dates.dayOf(today), -(days - 1));
    for (final h in habits) {
      for (final k in h.completions) {
        final i = Dates.daysBetween(start, Dates.parseKey(k));
        if (i >= 0 && i < days) counts[i]++;
      }
    }
    return counts;
  }

  static MomentumScore momentum(
    List<Task> tasks,
    List<Habit> habits,
    DateTime today,
  ) {
    final end = Dates.dayOf(today);
    return MomentumScore(
      _weekScore(tasks, habits, end),
      _weekScore(tasks, habits, Dates.addDays(end, -7)),
    );
  }

  static int _weekScore(List<Task> tasks, List<Habit> habits, DateTime end) {
    final start = Dates.addDays(end, -6);
    bool inWindow(DateTime d) =>
        !Dates.dayOf(d).isBefore(start) && !Dates.dayOf(d).isAfter(end);

    // Habit adherence.
    var scheduled = 0, habitDone = 0;
    final activeDays = <String>{};
    for (final h in habits) {
      for (var d = start; !d.isAfter(end); d = Dates.addDays(d, 1)) {
        if (!_existed(h, d) || !h.isDueOn(d)) continue;
        final done = h.isDoneOn(d);
        if (Dates.sameDay(d, end) && !done) continue;
        scheduled++;
        if (done) {
          habitDone++;
          activeDays.add(Dates.key(d));
        }
      }
    }

    // Task throughput: finished vs. what was due in the window.
    var finished = 0, missed = 0;
    for (final t in tasks) {
      if (t.isDone && inWindow(t.completedAt!)) {
        finished++;
        activeDays.add(Dates.key(t.completedAt!));
      } else if (t.due != null &&
          inWindow(t.due!) &&
          t.due!.isBefore(end) &&
          (!t.isDone || t.completedAt!.isAfter(Dates.addDays(end, 1)))) {
        missed++;
      }
    }

    final parts = <(double, double)>[
      if (scheduled > 0) (habitDone / scheduled, 0.4),
      if (finished + missed > 0) (finished / (finished + missed), 0.35),
      (activeDays.length / 7, 0.25),
    ];
    final weight = parts.fold<double>(0, (s, p) => s + p.$2);
    final value = parts.fold<double>(0, (s, p) => s + p.$1 * p.$2) / weight;
    return (value * 100).round().clamp(0, 100);
  }

  static WeekSummary weekSummary(
    List<Task> tasks,
    List<Habit> habits,
    DateTime today,
  ) {
    final m = momentum(tasks, habits, today);
    final counts = activity(tasks, habits, today, 7);
    final start = Dates.addDays(Dates.dayOf(today), -6);
    var best = 0;
    DateTime? bestDay;
    for (var i = 0; i < 7; i++) {
      if (counts[i] > best) {
        best = counts[i];
        bestDay = Dates.addDays(start, i);
      }
    }
    final tasksDone = completedPerDay(tasks, today, 7).fold(0, (a, b) => a + b);
    Habit? strongest;
    var strongestRate = 0.0;
    for (final h in habits) {
      final r = completionRate(h, today, days: 7);
      if (r > strongestRate) {
        strongestRate = r;
        strongest = h;
      }
    }
    return WeekSummary(
      score: m.score,
      delta: m.delta,
      tasksDone: tasksDone,
      habitChecks: counts.fold(0, (a, b) => a + b) - tasksDone,
      bestDay: bestDay,
      strongestHabit: strongest,
      strongestRate: strongestRate,
    );
  }

  /// Days on which every due habit was done (at least one was due).
  static int perfectDays(List<Habit> habits, DateTime today, {int days = 400}) {
    if (habits.isEmpty) return 0;
    final end = Dates.dayOf(today);
    var count = 0;
    for (var i = 0; i < days; i++) {
      final d = Dates.addDays(end, -i);
      var due = 0, done = 0;
      for (final h in habits) {
        if (!_existed(h, d) || !h.isDueOn(d)) continue;
        due++;
        if (h.isDoneOn(d)) done++;
      }
      if (due > 0 && done == due) count++;
    }
    return count;
  }

  /// ISO weekday with the most activity in the last [days], or null.
  static int? bestWeekday(
    List<Task> tasks,
    List<Habit> habits,
    DateTime today, {
    int days = 56,
  }) {
    final counts = activity(tasks, habits, today, days);
    final start = Dates.addDays(Dates.dayOf(today), -(days - 1));
    final byWeekday = List<int>.filled(8, 0);
    for (var i = 0; i < days; i++) {
      byWeekday[Dates.addDays(start, i).weekday] += counts[i];
    }
    var best = 0, bestDay = 0;
    for (var w = 1; w <= 7; w++) {
      if (byWeekday[w] > best) {
        best = byWeekday[w];
        bestDay = w;
      }
    }
    return best == 0 ? null : bestDay;
  }
}
