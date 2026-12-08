import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';

/// A notification to schedule. Either one-shot ([at]) or weekly on
/// [weekday] at [minutes] after midnight.
class Reminder {
  const Reminder.once({
    required this.key,
    required this.title,
    required this.body,
    required DateTime this.at,
  }) : weekday = null,
       minutes = null;

  const Reminder.weekly({
    required this.key,
    required this.title,
    required this.body,
    required int this.weekday,
    required int this.minutes,
  }) : at = null;

  /// Stable identity, e.g. `habit:<id>:3`.
  final String key;
  final String title;
  final String body;
  final DateTime? at;
  final int? weekday;
  final int? minutes;
}

/// Decides which notifications should exist for the current data.
abstract final class Reminders {
  /// Morning time used for tasks without a time.
  static const defaultTaskMinutes = 9 * 60;

  /// Sunday evening.
  static const summaryMinutes = 19 * 60;

  /// Upper bound of one-shot task reminders kept by the OS.
  static const maxTaskReminders = 40;

  static List<Reminder> plan(
    List<Task> tasks,
    List<Habit> habits,
    AppSettings settings,
    DateTime now,
  ) {
    if (!settings.notifications) return const [];
    final out = <Reminder>[];

    for (final h in habits) {
      final m = h.reminder;
      if (m == null) continue;
      for (final w in h.weekdays) {
        out.add(
          Reminder.weekly(
            key: 'habit:${h.id}:$w',
            title: h.name,
            body: h.isCounter
                ? 'Meta de hoje: ${h.target}${h.unit.isEmpty ? '' : ' ${h.unit}'}'
                : 'Hora de cuidar deste hábito',
            weekday: w,
            minutes: m,
          ),
        );
      }
    }

    final upcoming = <(DateTime, Task)>[];
    for (final t in tasks) {
      if (t.isDone || !t.remind || t.due == null) continue;
      final at = t.due!.add(Duration(minutes: t.time ?? defaultTaskMinutes));
      if (at.isAfter(now)) upcoming.add((at, t));
    }
    upcoming.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (at, t) in upcoming.take(maxTaskReminders)) {
      out.add(
        Reminder.once(
          key: 'task:${t.id}',
          title: t.title,
          body: t.time == null ? 'Tarefa para hoje' : 'Tarefa agora',
          at: at,
        ),
      );
    }

    if (settings.weeklySummary) {
      out.add(
        const Reminder.weekly(
          key: 'summary',
          title: 'Sua semana no Momentum',
          body: 'Veja seu score, o melhor dia e o hábito mais forte.',
          weekday: DateTime.sunday,
          minutes: summaryMinutes,
        ),
      );
    }
    return out;
  }
}
