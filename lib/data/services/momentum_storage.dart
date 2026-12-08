import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';

/// Persistence service: reads and writes Momentum documents. Data is stored as versioned
/// JSON documents; corrupt documents fall back to empty data instead of
/// crashing the app.
class MomentumStorage {
  MomentumStorage(this._store);

  final KeyValueStore _store;

  static const _tasksKey = 'momentum.v1.tasks';
  static const _habitsKey = 'momentum.v1.habits';
  static const _settingsKey = 'momentum.v1.settings';

  Future<List<Task>> loadTasks() => _loadList(_tasksKey, Task.fromJson);

  Future<void> saveTasks(List<Task> tasks) =>
      _store.write(_tasksKey, jsonEncode([for (final t in tasks) t.toJson()]));

  Future<List<Habit>> loadHabits() => _loadList(_habitsKey, Habit.fromJson);

  Future<void> saveHabits(List<Habit> habits) => _store.write(
    _habitsKey,
    jsonEncode([for (final h in habits) h.toJson()]),
  );

  Future<AppSettings> loadSettings() async {
    final raw = await _store.read(_settingsKey);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
        (jsonDecode(raw) as Map<Object?, Object?>).cast<String, Object?>(),
      );
    } catch (e) {
      debugPrint('Momentum: invalid settings, using defaults ($e)');
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) =>
      _store.write(_settingsKey, jsonEncode(settings.toJson()));

  Future<void> clearData() async {
    await _store.delete(_tasksKey);
    await _store.delete(_habitsKey);
  }

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, Object?>) fromJson,
  ) async {
    final raw = await _store.read(key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<Object?>;
      return [
        for (final item in list)
          fromJson((item! as Map<Object?, Object?>).cast<String, Object?>()),
      ];
    } catch (e) {
      debugPrint('Momentum: could not decode "$key" ($e)');
      return [];
    }
  }
}
