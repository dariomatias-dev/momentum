import 'package:flutter/foundation.dart';
import 'package:momentum/utils/dates.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.iconKey = 'star',
    this.hue = 255,
    this.shapeKey = 'cookie9',
    this.weekdays = const {1, 2, 3, 4, 5, 6, 7},
    this.completions = const {},
    this.target = 1,
    this.unit = '',
    this.progress = const {},
    this.skips = const {},
    this.reminder,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Key into the UI icon catalogue; stored as a key so data survives icon
  /// changes.
  final String iconKey;

  /// Seed hue (0–360) used to derive this habit's tonal palette.
  final double hue;

  /// Name of the avatar shape (see the design system's shape catalogue).
  final String shapeKey;

  /// Scheduled ISO weekdays (1 = Monday … 7 = Sunday).
  final Set<int> weekdays;

  /// Completed days as [Dates.key] strings.
  final Set<String> completions;

  /// Daily goal; 1 means a simple done / not done habit.
  final int target;

  /// Unit shown next to counts, e.g. "copos".
  final String unit;

  /// Partial counts for days that haven't reached [target].
  final Map<String, int> progress;

  /// Days off (rest, travel, illness): they neither count nor break streaks.
  final Set<String> skips;

  /// Daily reminder time in minutes after midnight.
  final int? reminder;
  final DateTime createdAt;

  bool get isCounter => target > 1;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);

  bool isSkippedOn(DateTime day) => skips.contains(Dates.key(day));

  /// Scheduled and not taken off.
  bool isDueOn(DateTime day) => isScheduledOn(day) && !isSkippedOn(day);

  bool isDoneOn(DateTime day) => completions.contains(Dates.key(day));

  int countOn(DateTime day) {
    final k = Dates.key(day);
    return completions.contains(k) ? target : progress[k] ?? 0;
  }

  /// Progress for [day] between 0 and 1.
  double ratioOn(DateTime day) => countOn(day) / target;

  String get scheduleLabel {
    if (weekdays.length == 7) return 'Todos os dias';
    if (weekdays.length == 5 &&
        !weekdays.contains(6) &&
        !weekdays.contains(7)) {
      return 'Dias úteis';
    }
    if (weekdays.length == 2 && weekdays.containsAll({6, 7})) {
      return 'Fins de semana';
    }
    final sorted = weekdays.toList()..sort();
    return sorted.map(Dates.weekdayShort).join(' · ');
  }

  Habit copyWith({
    String? name,
    String? iconKey,
    double? hue,
    String? shapeKey,
    Set<int>? weekdays,
    Set<String>? completions,
    int? target,
    String? unit,
    Map<String, int>? progress,
    Set<String>? skips,
    int? Function()? reminder,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    hue: hue ?? this.hue,
    shapeKey: shapeKey ?? this.shapeKey,
    weekdays: weekdays ?? this.weekdays,
    completions: completions ?? this.completions,
    target: target ?? this.target,
    unit: unit ?? this.unit,
    progress: progress ?? this.progress,
    skips: skips ?? this.skips,
    reminder: reminder != null ? reminder() : this.reminder,
    createdAt: createdAt,
  );

  /// Sets the count for [day]; reaching [target] marks the day as done.
  Habit withCount(DateTime day, int count) {
    final k = Dates.key(day);
    final c = count.clamp(0, target);
    final done = {...completions}..remove(k);
    final partial = {...progress}..remove(k);
    if (c >= target) {
      done.add(k);
    } else if (c > 0) {
      partial[k] = c;
    }
    return copyWith(
      completions: done,
      progress: partial,
      skips: c > 0 ? ({...skips}..remove(k)) : skips,
    );
  }

  /// Done ↔ not done for [day].
  Habit toggled(DateTime day) => withCount(day, isDoneOn(day) ? 0 : target);

  /// One step towards the goal; a finished day starts over.
  Habit incremented(DateTime day) =>
      withCount(day, isDoneOn(day) ? 0 : countOn(day) + 1);

  /// Marks or unmarks [day] as a day off, clearing its progress.
  Habit skipToggled(DateTime day) {
    final k = Dates.key(day);
    if (skips.contains(k)) return copyWith(skips: {...skips}..remove(k));
    return withCount(day, 0).copyWith(skips: {...skips, k});
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'icon': iconKey,
    'hue': hue,
    'shape': shapeKey,
    'weekdays': weekdays.toList()..sort(),
    'completions': completions.toList()..sort(),
    if (target > 1) 'target': target,
    if (unit.isNotEmpty) 'unit': unit,
    if (progress.isNotEmpty) 'progress': progress,
    if (skips.isNotEmpty) 'skips': skips.toList()..sort(),
    if (reminder != null) 'reminder': reminder,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Habit.fromJson(Map<String, Object?> json) => Habit(
    id: json['id']! as String,
    name: json['name']! as String,
    iconKey: (json['icon'] as String?) ?? 'star',
    hue: (json['hue'] as num?)?.toDouble() ?? 255,
    shapeKey: (json['shape'] as String?) ?? 'cookie9',
    weekdays: {
      for (final d in (json['weekdays'] as List<Object?>? ?? const []))
        (d! as num).toInt(),
    },
    completions: {
      for (final d in (json['completions'] as List<Object?>? ?? const []))
        d! as String,
    },
    target: (json['target'] as num?)?.toInt() ?? 1,
    unit: (json['unit'] as String?) ?? '',
    progress: {
      for (final e
          in ((json['progress'] as Map<Object?, Object?>?) ?? const {}).entries)
        e.key! as String: (e.value! as num).toInt(),
    },
    skips: {
      for (final d in (json['skips'] as List<Object?>? ?? const []))
        d! as String,
    },
    reminder: (json['reminder'] as num?)?.toInt(),
    createdAt: DateTime.parse(json['createdAt']! as String),
  );
}
