import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/utils/dates.dart';

/// Everything the habit detail page derives from one habit, computed once
/// per habit version and day. Habits are immutable, so a new instance means
/// new data; theme or layout rebuilds reuse the cached result.
class HabitDetailStats {
  HabitDetailStats._(Habit habit, this.today)
    : doneToday = habit.isDoneOn(today),
      skippedToday = habit.isSkippedOn(today),
      currentStreak = Insights.currentStreak(habit, today),
      bestStreak = Insights.bestStreak(habit, today),
      rate30 = Insights.completionRate(habit, today, days: 30),
      created = Dates.dayOf(habit.createdAt),
      perWeekday = _perWeekday(habit, today);

  factory HabitDetailStats.of(Habit habit, [DateTime? now]) {
    final today = Dates.today(now);
    final cached = _cache[habit];
    if (cached != null && Dates.sameDay(cached.today, today)) return cached;
    return _cache[habit] = HabitDetailStats._(habit, today);
  }

  static final _cache = Expando<HabitDetailStats>('HabitDetailStats');

  final DateTime today;
  final bool doneToday;
  final bool skippedToday;
  final int currentStreak;
  final int bestStreak;
  final double rate30;
  final DateTime created;

  /// Completions per weekday (Monday first) over the last 8 weeks.
  final List<int> perWeekday;

  static List<int> _perWeekday(Habit habit, DateTime today) {
    final counts = List<int>.filled(7, 0);
    for (var i = 0; i < 56; i++) {
      final d = Dates.addDays(today, -i);
      if (habit.isDoneOn(d)) counts[d.weekday - 1]++;
    }
    return counts;
  }
}
