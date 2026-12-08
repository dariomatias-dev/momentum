import 'dart:convert';

import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';

/// Contents of a backup file.
class BackupData {
  const BackupData({
    required this.tasks,
    required this.habits,
    required this.exportedAt,
  });

  final List<Task> tasks;
  final List<Habit> habits;
  final DateTime exportedAt;
}

/// Encodes and decodes the backup file format:
/// `{"app": "momentum", "version": 1, "exportedAt": …, "tasks": […], "habits": […]}`.
abstract final class BackupCodec {
  static const version = 1;

  static String encode(List<Task> tasks, List<Habit> habits, DateTime now) =>
      const JsonEncoder.withIndent('  ').convert({
        'app': 'momentum',
        'version': version,
        'exportedAt': now.toIso8601String(),
        'tasks': [for (final t in tasks) t.toJson()],
        'habits': [for (final h in habits) h.toJson()],
      });

  /// Throws [FormatException] when [source] is not a Momentum backup.
  static BackupData decode(String source) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      throw const FormatException('O arquivo não é um JSON válido.');
    }
    if (json is! Map || json['app'] != 'momentum') {
      throw const FormatException('O arquivo não é um backup do Momentum.');
    }
    if ((json['version'] as num? ?? 0) > version) {
      throw const FormatException(
        'Backup criado por uma versão mais nova do app.',
      );
    }
    try {
      Map<String, Object?> map(Object? o) =>
          (o! as Map<Object?, Object?>).cast<String, Object?>();
      return BackupData(
        tasks: [
          for (final t in json['tasks'] as List<Object?>? ?? const [])
            Task.fromJson(map(t)),
        ],
        habits: [
          for (final h in json['habits'] as List<Object?>? ?? const [])
            Habit.fromJson(map(h)),
        ],
        exportedAt:
            DateTime.tryParse(json['exportedAt'] as String? ?? '') ??
            DateTime.now(),
      );
    } catch (_) {
      throw const FormatException('O backup está corrompido.');
    }
  }
}
