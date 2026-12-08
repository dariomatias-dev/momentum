import 'package:flutter_test/flutter_test.dart';
import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/achievements.dart';
import 'package:momentum/domain/backup.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/recurrence.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/domain/reminders.dart';
import 'package:momentum/ui/habits/view_models/habit_detail_stats.dart';
import 'package:momentum/utils/dates.dart';

void main() {
  final today = DateTime(2026, 12, 2); // Wednesday
  DateTime day(int offset) => Dates.addDays(today, offset);

  group('recurrence', () {
    test('daily, weekly and monthly next dates', () {
      expect(const Recurrence.daily().nextAfter(today), day(1));
      expect(
        const Recurrence.weekly({1}).nextAfter(today),
        DateTime(2026, 12, 7),
      );
      expect(const Recurrence.weekly({3}).nextAfter(today), day(7));
      expect(
        const Recurrence.monthly(5).nextAfter(today),
        DateTime(2026, 12, 5),
      );
      expect(
        const Recurrence.monthly(31).nextAfter(DateTime(2027, 1, 31)),
        DateTime(2027, 2, 28),
      );
    });

    test('json round trip', () {
      const r = Recurrence.weekly({1, 3, 5});
      expect(Recurrence.fromJson(r.toJson()), r);
      expect(Recurrence.fromJson(null), isNull);
    });

    test(
      'completing a recurring task creates the next one; undo removes it',
      () {
        final repo = TaskRepository(MomentumStorage(MemoryStore()));
        repo.add(
          Task(
            id: 'a',
            title: 'Pagar conta',
            due: today,
            recurrence: const Recurrence.monthly(2),
            subtasks: const [Subtask(id: 's', title: 'Boleto', done: true)],
            createdAt: today,
          ),
        );
        repo.toggle('a');
        expect(repo.tasks, hasLength(2));
        final next = repo.tasks.firstWhere((t) => !t.isDone);
        expect(next.due, DateTime(2027, 1, 2));
        expect(next.seriesId, 'a');
        expect(next.subtasks.single.done, isFalse);

        repo.toggle('a');
        expect(repo.tasks, hasLength(1));
        expect(repo.tasks.single.isDone, isFalse);
      },
    );

    test('reschedule moves tasks and undo restores them', () {
      final repo = TaskRepository(MomentumStorage(MemoryStore()));
      repo.add(Task(id: 'a', title: 'x', due: today, createdAt: today));
      final undo = repo.reschedule(['a'], day(1));
      expect(repo.tasks.single.due, day(1));
      undo();
      expect(repo.tasks.single.due, today);
    });
  });

  group('habits', () {
    Habit counter() => Habit(
      id: 'h',
      name: 'Água',
      target: 3,
      unit: 'copos',
      createdAt: day(-30),
    );

    test('counter reaches the goal and starts over', () {
      var h = counter();
      h = h.incremented(today).incremented(today);
      expect(h.countOn(today), 2);
      expect(h.isDoneOn(today), isFalse);
      expect(h.ratioOn(today), closeTo(2 / 3, 1e-9));
      h = h.incremented(today);
      expect(h.isDoneOn(today), isTrue);
      expect(h.progress, isEmpty);
      h = h.incremented(today);
      expect(h.countOn(today), 0);
    });

    test('days off keep the streak', () {
      var h = Habit(id: 'h', name: 'x', createdAt: day(-10));
      for (final o in [-4, -3, -1, 0]) {
        h = h.toggled(day(o));
      }
      expect(Insights.currentStreak(h, today), 2);
      h = h.skipToggled(day(-2));
      expect(Insights.currentStreak(h, today), 4);
      expect(h.isDueOn(day(-2)), isFalse);
    });

    test('detail stats are cached per habit version', () {
      final h = Habit(id: 'h', name: 'x', createdAt: day(-10)).toggled(today);
      final a = HabitDetailStats.of(h, today);
      expect(identical(a, HabitDetailStats.of(h, today)), isTrue);
      expect(a.doneToday, isTrue);
      expect(a.perWeekday[today.weekday - 1], 1);
      final next = h.toggled(today);
      expect(HabitDetailStats.of(next, today).doneToday, isFalse);
    });

    test('json keeps new fields', () {
      final h = counter()
          .incremented(today)
          .skipToggled(day(-1))
          .copyWith(reminder: () => 480);
      final back = Habit.fromJson(h.toJson());
      expect(back.target, 3);
      expect(back.unit, 'copos');
      expect(back.countOn(today), 1);
      expect(back.isSkippedOn(day(-1)), isTrue);
      expect(back.reminder, 480);
    });

    test('repository reorders', () {
      final repo = HabitRepository(MomentumStorage(MemoryStore()));
      for (final id in ['a', 'b', 'c']) {
        repo.add(Habit(id: id, name: id, createdAt: today));
      }
      repo.reorder(['b', 'c', 'a']);
      expect(repo.habits.map((h) => h.id), ['b', 'c', 'a']);
    });
  });

  test('partial progress counts checklists and counters', () {
    final tasks = [
      Task(
        id: 't',
        title: 'x',
        due: today,
        subtasks: const [
          Subtask(id: '1', title: 'a', done: true),
          Subtask(id: '2', title: 'b'),
          Subtask(id: '3', title: 'c'),
        ],
        createdAt: today,
      ),
    ];
    final habits = [
      Habit(
        id: 'h',
        name: 'x',
        target: 4,
        createdAt: today,
      ).incremented(today).incremented(today),
    ];
    final p = Insights.todayProgress(tasks, habits, today);
    expect(p.done, 0);
    expect(p.total, 2);
    expect(p.score, closeTo(0.25 + 0.5, 1e-9));
  });

  test('backup round trip and validation', () {
    final tasks = [
      Task(
        id: 't',
        title: 'x',
        due: today,
        time: 600,
        recurrence: const Recurrence.daily(),
        createdAt: today,
      ),
    ];
    final habits = [Habit(id: 'h', name: 'y', createdAt: today)];
    final data = BackupCodec.decode(BackupCodec.encode(tasks, habits, today));
    expect(data.tasks.single.time, 600);
    expect(data.tasks.single.recurrence, const Recurrence.daily());
    expect(data.habits.single.name, 'y');
    expect(() => BackupCodec.decode('{}'), throwsFormatException);
    expect(() => BackupCodec.decode('nope'), throwsFormatException);
  });

  test('reminders plan', () {
    final now = DateTime(2026, 12, 2, 8);
    final tasks = [
      Task(
        id: 'a',
        title: 'a',
        due: today,
        time: 600,
        remind: true,
        createdAt: today,
      ),
      Task(id: 'b', title: 'b', due: today, remind: true, createdAt: today),
      Task(id: 'c', title: 'c', due: day(-1), remind: true, createdAt: today),
      Task(id: 'd', title: 'd', due: today, createdAt: today),
    ];
    final habits = [
      Habit(
        id: 'h',
        name: 'h',
        weekdays: const {1, 3},
        reminder: 420,
        createdAt: today,
      ),
    ];
    expect(Reminders.plan(tasks, habits, const AppSettings(), now), isEmpty);

    final plan = Reminders.plan(
      tasks,
      habits,
      const AppSettings(notifications: true),
      now,
    );
    expect(plan.map((r) => r.key), [
      'habit:h:1',
      'habit:h:3',
      'task:b',
      'task:a',
      'summary',
    ]);
    expect(plan[2].at, DateTime(2026, 12, 2, 9));
  });

  test('achievements and weekly summary', () {
    var h = Habit(id: 'h', name: 'Ler', createdAt: day(-10));
    for (var i = -6; i <= 0; i++) {
      h = h.toggled(day(i));
    }
    final all = Achievements.evaluate(const [], [h], today);
    final unlocked = {
      for (final a in all)
        if (a.unlocked) a.id,
    };
    expect(unlocked, containsAll(['streak7', 'perfect1', 'perfect7']));
    expect(
      Achievements.fresh(all, {'streak7'}).map((a) => a.id),
      isNot(contains('streak7')),
    );

    final s = Insights.weekSummary(const [], [h], today);
    expect(s.habitChecks, 7);
    expect(s.strongestHabit?.id, 'h');
    expect(s.strongestRate, 1);
  });
}
