import 'package:material_ui/material_ui.dart';
import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/notification_permissions.dart';
import 'package:momentum/data/repositories/settings_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/data/services/backup_files.dart';
import 'package:momentum/domain/use_cases/data_maintenance.dart';
import 'package:momentum/domain/use_cases/reminder_sync.dart';

/// Dependency scope. Controllers are [Listenable]s; widgets subscribe with
/// [ListenableBuilder] where they need rebuilds, keeping rebuilds local.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.tasks,
    required this.habits,
    required this.settings,
    required this.data,
    required this.reminders,
    required this.permissions,
    required this.backupFiles,
    required super.child,
  });

  final TaskRepository tasks;
  final HabitRepository habits;
  final SettingsRepository settings;
  final DataMaintenance data;
  final ReminderSync reminders;
  final NotificationPermissions permissions;
  final BackupFiles backupFiles;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope old) =>
      tasks != old.tasks || habits != old.habits || settings != old.settings;
}

extension AppScopeX on BuildContext {
  AppScope get scope => AppScope.of(this);
  TaskRepository get tasks => scope.tasks;
  HabitRepository get habits => scope.habits;
  SettingsRepository get settings => scope.settings;
}
