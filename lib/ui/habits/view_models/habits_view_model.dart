import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show IconData, Icons;
import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/utils/dates.dart';

enum HabitFilter {
  all('Todos', Icons.apps_rounded),
  today('Hoje', Icons.today_rounded),
  pending('Pendentes', Icons.radio_button_unchecked_rounded),
  done('Feitos hoje', Icons.task_alt_rounded);

  const HabitFilter(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// What the Habits screen renders. Streaks are computed once per change
/// and shared by the summary and every card.
class HabitsState {
  const HabitsState({
    required this.today,
    required this.habits,
    required this.visible,
    required this.streaks,
    required this.scheduledToday,
    required this.doneToday,
  });

  final DateTime today;
  final List<Habit> habits;

  /// [habits] after search and filter.
  final List<Habit> visible;

  /// Current streak per habit id.
  final Map<String, int> streaks;
  final int scheduledToday;
  final int doneToday;

  int get bestStreak => streaks.values.fold(0, math.max);
  double get ratio => scheduledToday == 0 ? 0 : doneToday / scheduledToday;
}

class HabitsViewModel extends ViewModel<HabitsState> {
  HabitsViewModel(this._habits) : super([_habits]);

  HabitFilter _filter = HabitFilter.all;
  String _query = '';

  HabitFilter get filter => _filter;
  String get query => _query;

  /// Search or filter is hiding habits (reordering is disabled then).
  bool get isNarrowed => _query.trim().isNotEmpty || _filter != HabitFilter.all;

  set filter(HabitFilter v) {
    if (v == _filter) return;
    _filter = v;
    invalidate();
  }

  set query(String v) {
    if (v == _query) return;
    _query = v;
    invalidate();
  }

  final HabitRepository _habits;

  @override
  HabitsState compute() {
    final habits = _habits.habits;
    final today = Dates.today();
    final scheduled = habits.where((h) => h.isDueOn(today));
    final q = _query.trim().toLowerCase();
    return HabitsState(
      today: today,
      habits: habits,
      visible: [
        for (final h in habits)
          if ((q.isEmpty || h.name.toLowerCase().contains(q)) &&
              switch (_filter) {
                HabitFilter.all => true,
                HabitFilter.today => h.isScheduledOn(today),
                HabitFilter.pending => h.isDueOn(today) && !h.isDoneOn(today),
                HabitFilter.done => h.isDoneOn(today),
              })
            h,
      ],
      streaks: {for (final h in habits) h.id: Insights.currentStreak(h, today)},
      scheduledToday: scheduled.length,
      doneToday: scheduled.where((h) => h.isDoneOn(today)).length,
    );
  }
}
