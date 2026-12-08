import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/utils/dates.dart';
import 'package:momentum/utils/ids.dart';

/// Source of truth for tasks.
///
/// Holds the in-memory list, notifies listeners on every change and persists
/// it through [MomentumStorage] without blocking the UI (write-behind).
class TaskRepository extends ChangeNotifier {
  TaskRepository(this._storage);

  final MomentumStorage _storage;
  List<Task> _tasks = const [];

  List<Task> get tasks => _tasks;

  Future<void> load() async {
    _tasks = await _storage.loadTasks();
    notifyListeners();
  }

  void _commit(List<Task> next) {
    _tasks = List.unmodifiable(next);
    notifyListeners();
    unawaited(_storage.saveTasks(_tasks));
  }

  Task? byId(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  void add(Task task) => _commit([task, ..._tasks]);

  void update(Task task) =>
      _commit([for (final t in _tasks) t.id == task.id ? task : t]);

  /// Completes or reopens a task. Completing a recurring task creates its
  /// next occurrence; reopening it removes that occurrence again.
  void toggle(String id) {
    final t = byId(id);
    if (t == null) return;
    final now = DateTime.now();
    if (t.isDone) {
      final next = t.nextOccurrence('', t.completedAt!);
      final series = t.seriesId ?? t.id;
      _commit([
        for (final x in _tasks)
          if (x.id == id)
            t.copyWith(completedAt: () => null)
          else if (!(next != null &&
              !x.isDone &&
              x.seriesId == series &&
              x.due != null &&
              Dates.sameDay(x.due!, next.due!)))
            x,
      ]);
      return;
    }
    final next = t.nextOccurrence(newId('t'), now);
    _commit([
      ?next,
      for (final x in _tasks)
        x.id == id
            ? t.copyWith(
                completedAt: () => now,
                seriesId: t.recurrence == null
                    ? null
                    : () => t.seriesId ?? t.id,
              )
            : x,
    ]);
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final t = byId(taskId);
    if (t == null) return;
    update(
      t.copyWith(
        subtasks: [
          for (final s in t.subtasks)
            s.id == subtaskId ? s.copyWith(done: !s.done) : s,
        ],
      ),
    );
  }

  /// Applies a manual order to [ordered] (the visible list of a day).
  void reorder(List<String> ordered) {
    final pos = {for (var i = 0; i < ordered.length; i++) ordered[i]: i};
    _commit([
      for (final t in _tasks)
        pos.containsKey(t.id)
            ? t.copyWith(position: () => pos[t.id]!.toDouble())
            : t,
    ]);
  }

  /// Moves [ids] to [day] and returns a callback that undoes the move.
  VoidCallback reschedule(Iterable<String> ids, DateTime day) {
    final before = _tasks;
    final set = ids.toSet();
    _commit([
      for (final t in _tasks)
        set.contains(t.id)
            ? t.copyWith(due: () => day, position: () => null)
            : t,
    ]);
    return () => _commit(before);
  }

  /// Removes a task and returns a callback that restores it (for "Undo").
  VoidCallback remove(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index < 0) return () {};
    final removed = _tasks[index];
    _commit([..._tasks]..removeAt(index));
    return () {
      final next = [..._tasks];
      next.insert(index.clamp(0, next.length), removed);
      _commit(next);
    };
  }

  void replaceAll(List<Task> tasks) => _commit(tasks);
}
