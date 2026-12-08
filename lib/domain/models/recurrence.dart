import 'package:flutter/foundation.dart';
import 'package:momentum/utils/dates.dart';

enum RecurrenceKind { daily, weekly, monthly }

/// How a task repeats. Weekly recurrences run on [weekdays] (ISO, 1 = Monday);
/// monthly ones on [monthDay], clamped to the month's last day.
@immutable
class Recurrence {
  const Recurrence.daily()
    : kind = RecurrenceKind.daily,
      weekdays = const {},
      monthDay = 1;

  const Recurrence.weekly(this.weekdays)
    : kind = RecurrenceKind.weekly,
      monthDay = 1;

  const Recurrence.monthly(this.monthDay)
    : kind = RecurrenceKind.monthly,
      weekdays = const {};

  final RecurrenceKind kind;
  final Set<int> weekdays;
  final int monthDay;

  /// First occurrence strictly after [day].
  DateTime nextAfter(DateTime day) {
    final d = Dates.dayOf(day);
    switch (kind) {
      case RecurrenceKind.daily:
        return Dates.addDays(d, 1);
      case RecurrenceKind.weekly:
        if (weekdays.isEmpty) return Dates.addDays(d, 7);
        for (var i = 1; i <= 7; i++) {
          final next = Dates.addDays(d, i);
          if (weekdays.contains(next.weekday)) return next;
        }
        return Dates.addDays(d, 7);
      case RecurrenceKind.monthly:
        var y = d.year, m = d.month;
        if (d.day >= _clampDay(y, m)) {
          m++;
          if (m > 12) {
            m = 1;
            y++;
          }
        }
        return DateTime(y, m, _clampDay(y, m));
    }
  }

  int _clampDay(int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return monthDay > last ? last : monthDay;
  }

  String get label => switch (kind) {
    RecurrenceKind.daily => 'Todo dia',
    RecurrenceKind.weekly when weekdays.length == 7 => 'Todo dia',
    RecurrenceKind.weekly
        when weekdays.length == 5 &&
            !weekdays.contains(6) &&
            !weekdays.contains(7) =>
      'Dias úteis',
    RecurrenceKind.weekly => () {
      final sorted = weekdays.toList()..sort();
      return 'Toda ${sorted.map(Dates.weekdayShort).join(', ')}';
    }(),
    RecurrenceKind.monthly => 'Todo dia $monthDay',
  };

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    if (kind == RecurrenceKind.weekly) 'weekdays': weekdays.toList()..sort(),
    if (kind == RecurrenceKind.monthly) 'monthDay': monthDay,
  };

  static Recurrence? fromJson(Object? json) {
    if (json is! Map) return null;
    return switch (json['kind']) {
      'daily' => const Recurrence.daily(),
      'weekly' => Recurrence.weekly({
        for (final d in (json['weekdays'] as List<Object?>? ?? const []))
          (d! as num).toInt(),
      }),
      'monthly' => Recurrence.monthly((json['monthDay'] as num?)?.toInt() ?? 1),
      _ => null,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is Recurrence &&
      other.kind == kind &&
      other.monthDay == monthDay &&
      setEquals(other.weekdays, weekdays);

  @override
  int get hashCode =>
      Object.hash(kind, monthDay, Object.hashAllUnordered(weekdays));
}
