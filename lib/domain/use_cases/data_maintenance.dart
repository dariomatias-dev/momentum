import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/data/seed/sample_data.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/backup.dart';
import 'package:momentum/utils/dates.dart';

/// Operations that span several repositories: sample data, erasing
/// everything, and backup export / import.
class DataMaintenance {
  DataMaintenance(this._storage, this.tasks, this.habits);

  final MomentumStorage _storage;
  final TaskRepository tasks;
  final HabitRepository habits;

  void loadSample() {
    final now = DateTime.now();
    tasks.replaceAll([...SampleData.tasks(now), ...tasks.tasks]);
    habits.replaceAll([...habits.habits, ...SampleData.habits(now)]);
  }

  /// Backup file contents for the current data.
  String exportBackup() =>
      BackupCodec.encode(tasks.tasks, habits.habits, DateTime.now());

  /// Suggested backup file name, e.g. `momentum-2026-12-02.json`.
  String backupFileName() => 'momentum-${Dates.key(DateTime.now())}.json';

  /// Replaces all tasks and habits with [data].
  void restore(BackupData data) {
    tasks.replaceAll(data.tasks);
    habits.replaceAll(data.habits);
  }

  Future<void> eraseAll() async {
    tasks.replaceAll(const []);
    habits.replaceAll(const []);
    await _storage.clearData();
  }
}
