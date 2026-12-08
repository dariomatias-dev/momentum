import 'package:flutter/foundation.dart';
import 'package:momentum/domain/models/recurrence.dart';
import 'package:momentum/utils/dates.dart';

enum Priority {
  low('Baixa'),
  medium('Média'),
  high('Alta'),
  urgent('Urgente');

  const Priority(this.label);
  final String label;
}

enum TaskCategory {
  personal('Pessoal'),
  work('Trabalho'),
  study('Estudos'),
  health('Saúde'),
  home('Casa'),
  errands('Compras');

  const TaskCategory(this.label);
  final String label;
}

/// A checklist item inside a task.
@immutable
class Subtask {
  const Subtask({required this.id, required this.title, this.done = false});

  final String id;
  final String title;
  final bool done;

  Subtask copyWith({String? title, bool? done}) =>
      Subtask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'done': done};

  factory Subtask.fromJson(Map<String, Object?> json) => Subtask(
    id: json['id']! as String,
    title: json['title']! as String,
    done: json['done'] as bool? ?? false,
  );
}

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.priority = Priority.medium,
    this.category = TaskCategory.personal,
    this.due,
    this.time,
    this.recurrence,
    this.seriesId,
    this.subtasks = const [],
    this.remind = false,
    this.position,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final Priority priority;
  final TaskCategory category;

  /// Calendar day the task is due (time stripped), or null for "someday".
  final DateTime? due;

  /// Time of day in minutes after midnight, only meaningful with [due].
  final int? time;
  final Recurrence? recurrence;

  /// Shared by every occurrence of a recurring task.
  final String? seriesId;
  final List<Subtask> subtasks;

  /// Send a notification on the due day (at [time], or in the morning).
  final bool remind;

  /// Manual order within the day; null keeps the automatic order.
  final double? position;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get isDone => completedAt != null;

  bool isOverdue(DateTime today) =>
      !isDone && due != null && due!.isBefore(Dates.dayOf(today));

  int get subtasksDone => subtasks.where((s) => s.done).length;

  /// Completion between 0 and 1, counting checklist items when open.
  double get completion => isDone
      ? 1
      : subtasks.isEmpty
      ? 0
      : subtasksDone / (subtasks.length + 1);

  /// Due moment, when both day and time are set.
  DateTime? get dueAt =>
      due == null || time == null ? null : due!.add(Duration(minutes: time!));

  Task copyWith({
    String? title,
    String? notes,
    Priority? priority,
    TaskCategory? category,
    DateTime? Function()? due,
    int? Function()? time,
    Recurrence? Function()? recurrence,
    String? Function()? seriesId,
    List<Subtask>? subtasks,
    bool? remind,
    double? Function()? position,
    DateTime? Function()? completedAt,
  }) => Task(
    id: id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    priority: priority ?? this.priority,
    category: category ?? this.category,
    due: due != null ? due() : this.due,
    time: time != null ? time() : this.time,
    recurrence: recurrence != null ? recurrence() : this.recurrence,
    seriesId: seriesId != null ? seriesId() : this.seriesId,
    subtasks: subtasks ?? this.subtasks,
    remind: remind ?? this.remind,
    position: position != null ? position() : this.position,
    createdAt: createdAt,
    completedAt: completedAt != null ? completedAt() : this.completedAt,
  );

  /// Next open occurrence of a recurring task, or null.
  Task? nextOccurrence(String id, DateTime now) {
    final r = recurrence;
    if (r == null) return null;
    final from = due ?? Dates.dayOf(now);
    return Task(
      id: id,
      title: title,
      notes: notes,
      priority: priority,
      category: category,
      due: r.nextAfter(from),
      time: time,
      recurrence: r,
      seriesId: seriesId ?? this.id,
      subtasks: [for (final s in subtasks) s.copyWith(done: false)],
      remind: remind,
      createdAt: now,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'notes': notes,
    'priority': priority.name,
    'category': category.name,
    'due': due == null ? null : Dates.key(due!),
    if (time != null) 'time': time,
    if (recurrence != null) 'recurrence': recurrence!.toJson(),
    if (seriesId != null) 'seriesId': seriesId,
    if (subtasks.isNotEmpty) 'subtasks': [for (final s in subtasks) s.toJson()],
    if (remind) 'remind': true,
    if (position != null) 'position': position,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory Task.fromJson(Map<String, Object?> json) => Task(
    id: json['id']! as String,
    title: json['title']! as String,
    notes: (json['notes'] as String?) ?? '',
    priority: Priority.values.asNameMap()[json['priority']] ?? Priority.medium,
    category:
        TaskCategory.values.asNameMap()[json['category']] ??
        TaskCategory.personal,
    due: json['due'] == null ? null : Dates.parseKey(json['due']! as String),
    time: (json['time'] as num?)?.toInt(),
    recurrence: Recurrence.fromJson(json['recurrence']),
    seriesId: json['seriesId'] as String?,
    subtasks: [
      for (final s in (json['subtasks'] as List<Object?>? ?? const []))
        Subtask.fromJson((s! as Map<Object?, Object?>).cast<String, Object?>()),
    ],
    remind: json['remind'] as bool? ?? false,
    position: (json['position'] as num?)?.toDouble(),
    createdAt: DateTime.parse(json['createdAt']! as String),
    completedAt: json['completedAt'] == null
        ? null
        : DateTime.parse(json['completedAt']! as String),
  );
}
