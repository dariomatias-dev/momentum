import 'package:material_ui/material_ui.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/view_model.dart';
import 'package:momentum/utils/dates.dart';

enum TaskFilter {
  open('Abertas', Icons.radio_button_unchecked_rounded),
  today('Hoje', Icons.today_rounded),
  upcoming('Próximas', Icons.upcoming_rounded),
  someday('Sem data', Icons.all_inclusive_rounded),
  done('Concluídas', Icons.task_alt_rounded);

  const TaskFilter(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Tasks grouped into titled sections for the current filters.
class TasksState {
  const TasksState(this.groups);
  final List<(String title, List<Task> tasks)> groups;
}

/// Holds the Tasks screen's filter inputs and derives the grouped list.
class TasksViewModel extends ViewModel<TasksState> {
  TasksViewModel(this._tasks) : super([_tasks]);

  final TaskRepository _tasks;

  TaskFilter _filter = TaskFilter.open;
  TaskCategory? _category;
  String _query = '';

  TaskFilter get filter => _filter;
  TaskCategory? get category => _category;
  String get query => _query;

  /// A search or category filter is narrowing the list.
  bool get isNarrowed => _query.trim().isNotEmpty || _category != null;

  set filter(TaskFilter v) {
    if (v == _filter) return;
    _filter = v;
    invalidate();
  }

  set category(TaskCategory? v) {
    if (v == _category) return;
    _category = v;
    invalidate();
  }

  set query(String v) {
    if (v == _query) return;
    _query = v;
    invalidate();
  }

  @override
  TasksState compute() {
    final all = _tasks.tasks;
    final today = Dates.today();
    final q = query.trim().toLowerCase();
    bool matches(Task t) =>
        (category == null || t.category == category) &&
        (q.isEmpty ||
            t.title.toLowerCase().contains(q) ||
            t.notes.toLowerCase().contains(q));

    int byPriority(Task a, Task b) {
      final p = b.priority.index.compareTo(a.priority.index);
      return p != 0 ? p : a.createdAt.compareTo(b.createdAt);
    }

    if (filter == TaskFilter.done) {
      final done = all.where((t) => t.isDone && matches(t)).toList()
        ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
      final groups = <String, List<Task>>{};
      for (final t in done.take(150)) {
        groups.putIfAbsent(Dates.relative(t.completedAt!), () => []).add(t);
      }
      return TasksState([for (final e in groups.entries) (e.key, e.value)]);
    }

    final open = all.where((t) => !t.isDone && matches(t)).toList();
    final overdue = <Task>[], todays = <Task>[], tomorrow = <Task>[];
    final week = <Task>[], later = <Task>[], someday = <Task>[];
    for (final t in open) {
      if (t.due == null) {
        someday.add(t);
        continue;
      }
      final d = Dates.daysBetween(today, t.due!);
      if (d < 0) {
        overdue.add(t);
      } else if (d == 0) {
        todays.add(t);
      } else if (d == 1) {
        tomorrow.add(t);
      } else if (d < 7) {
        week.add(t);
      } else {
        later.add(t);
      }
    }
    int byDue(Task a, Task b) {
      final c = a.due!.compareTo(b.due!);
      return c != 0 ? c : byPriority(a, b);
    }

    overdue.sort(byDue);
    todays.sort(byPriority);
    tomorrow.sort(byPriority);
    week.sort(byDue);
    later.sort(byDue);
    someday.sort(byPriority);

    final groups = switch (filter) {
      TaskFilter.open => [
        ('Atrasadas', overdue),
        ('Hoje', todays),
        ('Amanhã', tomorrow),
        ('Nos próximos dias', week),
        ('Mais tarde', later),
        ('Sem data', someday),
      ],
      TaskFilter.today => [('Atrasadas', overdue), ('Hoje', todays)],
      TaskFilter.upcoming => [
        ('Amanhã', tomorrow),
        ('Nos próximos dias', week),
        ('Mais tarde', later),
      ],
      TaskFilter.someday => [('Sem data', someday)],
      TaskFilter.done => <(String, List<Task>)>[],
    };
    return TasksState(groups.where((g) => g.$2.isNotEmpty).toList());
  }
}
