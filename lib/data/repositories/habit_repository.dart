import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/utils/dates.dart';

/// Source of truth for habits and their completion history.
class HabitRepository extends ChangeNotifier {
  HabitRepository(this._storage);

  final MomentumStorage _storage;
  List<Habit> _habits = const [];

  List<Habit> get habits => _habits;

  Future<void> load() async {
    _habits = await _storage.loadHabits();
    notifyListeners();
  }

  void _commit(List<Habit> next) {
    _habits = List.unmodifiable(next);
    notifyListeners();
    unawaited(_storage.saveHabits(_habits));
  }

  Habit? byId(String id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  void add(Habit habit) => _commit([..._habits, habit]);

  void update(Habit habit) =>
      _commit([for (final h in _habits) h.id == habit.id ? habit : h]);

  /// Toggles completion for [day] (defaults to today). Returns the new state.
  bool toggle(String id, [DateTime? day]) {
    final h = byId(id);
    if (h == null) return false;
    final d = day ?? Dates.today();
    final next = h.toggled(d);
    update(next);
    return next.isDoneOn(d);
  }

  /// One step towards the daily goal (a finished day starts over).
  /// Returns whether [day] is now done.
  bool increment(String id, [DateTime? day]) {
    final h = byId(id);
    if (h == null) return false;
    final d = day ?? Dates.today();
    final next = h.incremented(d);
    update(next);
    return next.isDoneOn(d);
  }

  void setCount(String id, DateTime day, int count) {
    final h = byId(id);
    if (h != null) update(h.withCount(day, count));
  }

  /// Toggles a day off. Returns whether [day] is now skipped.
  bool toggleSkip(String id, [DateTime? day]) {
    final h = byId(id);
    if (h == null) return false;
    final d = day ?? Dates.today();
    final next = h.skipToggled(d);
    update(next);
    return next.isSkippedOn(d);
  }

  /// Applies a new order; habits not in [ordered] keep their place at the end.
  void reorder(List<String> ordered) {
    final pos = {for (var i = 0; i < ordered.length; i++) ordered[i]: i};
    final next = [..._habits]
      ..sort((a, b) => (pos[a.id] ?? 1 << 30).compareTo(pos[b.id] ?? 1 << 30));
    _commit(next);
  }

  VoidCallback remove(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index < 0) return () {};
    final removed = _habits[index];
    _commit([..._habits]..removeAt(index));
    return () {
      final next = [..._habits];
      next.insert(index.clamp(0, next.length), removed);
      _commit(next);
    };
  }

  void replaceAll(List<Habit> habits) => _commit(habits);
}
