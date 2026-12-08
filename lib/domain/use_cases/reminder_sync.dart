import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/settings_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/data/services/notification_service.dart';
import 'package:momentum/domain/reminders.dart';

/// Keeps scheduled notifications in step with tasks, habits and settings.
/// Changes are batched so a burst of edits reschedules only once.
class ReminderSync {
  ReminderSync(this._service, this._tasks, this._habits, this._settings);

  final NotificationService _service;
  final TaskRepository _tasks;
  final HabitRepository _habits;
  final SettingsRepository _settings;
  Timer? _debounce;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    for (final l in _sources) {
      l.addListener(_schedule);
    }
    _schedule();
  }

  List<Listenable> get _sources => [_tasks, _habits, _settings];

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _apply);
  }

  Future<void> _apply() async {
    try {
      await _service.replaceAll(
        Reminders.plan(
          _tasks.tasks,
          _habits.habits,
          _settings.value,
          DateTime.now(),
        ),
      );
    } catch (e) {
      debugPrint('Momentum: could not schedule reminders ($e)');
    }
  }

  void dispose() {
    _debounce?.cancel();
    if (!_started) return;
    for (final l in _sources) {
      l.removeListener(_schedule);
    }
  }
}
