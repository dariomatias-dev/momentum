import 'package:flutter_test/flutter_test.dart';
import 'package:momentum/data/seed/sample_data.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/utils/dates.dart';

void main() {
  final today = DateTime(2026, 11, 30); // Monday
  DateTime ago(int d) => Dates.addDays(today, -d);

  Habit habit({
    Set<int> days = const {1, 2, 3, 4, 5, 6, 7},
    List<int> done = const [],
  }) => Habit(
    id: 'h',
    name: 'Ler',
    weekdays: days,
    completions: {for (final d in done) Dates.key(ago(d))},
    createdAt: ago(30),
  );

  group('Dates', () {
    test('daysBetween ignores DST and time of day', () {
      expect(
        Dates.daysBetween(DateTime(2026, 3, 1, 23), DateTime(2026, 3, 2, 1)),
        1,
      );
      expect(Dates.daysBetween(today, ago(10)), -10);
    });

    test('key round-trips', () {
      expect(Dates.parseKey(Dates.key(today)), today);
    });
  });

  group('streaks', () {
    test('unfinished today does not break the streak', () {
      expect(Insights.currentStreak(habit(done: [1, 2, 3]), today), 3);
    });

    test('done today extends the streak', () {
      expect(Insights.currentStreak(habit(done: [0, 1, 2]), today), 3);
    });

    test('a missed past day breaks it', () {
      expect(Insights.currentStreak(habit(done: [0, 2, 3]), today), 1);
    });

    test('unscheduled days are skipped', () {
      // Weekdays only; today is Monday, so Sat/Sun (1, 2 days ago) are off.
      final h = habit(days: {1, 2, 3, 4, 5}, done: [3, 4]);
      expect(Insights.currentStreak(h, today), 2);
    });

    test('best streak finds the longest run', () {
      expect(Insights.bestStreak(habit(done: [1, 2, 5, 6, 7, 8]), today), 4);
    });
  });

  test('completion rate excludes pending today', () {
    final h = habit(done: [1, 2]);
    expect(Insights.completionRate(h, today, days: 4), closeTo(2 / 3, 1e-9));
  });

  group('tasks', () {
    Task task(String id, {DateTime? due, DateTime? completedAt}) => Task(
      id: id,
      title: id,
      due: due,
      createdAt: ago(5),
      completedAt: completedAt,
    );

    test('today includes overdue + due today + finished today', () {
      final tasks = [
        task('overdue', due: ago(2)),
        task('today', due: today),
        task('tomorrow', due: Dates.addDays(today, 1)),
        task(
          'doneToday',
          due: ago(3),
          completedAt: today.add(const Duration(hours: 9)),
        ),
        task('doneBefore', due: ago(3), completedAt: ago(1)),
        task('someday'),
      ];
      expect(
        Insights.tasksForToday(tasks, today).map((t) => t.id),
        unorderedEquals(['overdue', 'today', 'doneToday']),
      );
    });

    test('progress mixes tasks and scheduled habits', () {
      final p = Insights.todayProgress(
        [task('a', due: today, completedAt: today), task('b', due: today)],
        [
          habit(done: [0]),
        ],
        today,
      );
      expect((p.done, p.total), (2, 3));
    });

    test('completedPerDay buckets by day', () {
      final counts = Insights.completedPerDay(
        [
          task('a', completedAt: today.add(const Duration(hours: 22))),
          task('b', completedAt: ago(6)),
          task('c', completedAt: ago(7)),
        ],
        today,
        7,
      );
      expect(counts, [1, 0, 0, 0, 0, 0, 1]);
    });
  });

  test('momentum score stays within 0–100 on sample data', () {
    final s = Insights.momentum(
      SampleData.tasks(today),
      SampleData.habits(today),
      today,
    );
    expect(s.score, inInclusiveRange(0, 100));
    expect(s.previous, inInclusiveRange(0, 100));
  });

  group('repository', () {
    test('round-trips tasks, habits and settings', () async {
      final repo = MomentumStorage(MemoryStore());
      final tasks = SampleData.tasks(today).take(5).toList();
      final habits = SampleData.habits(today);
      await repo.saveTasks(tasks);
      await repo.saveHabits(habits);
      await repo.saveSettings(const AppSettings(haptics: false));

      final t = await repo.loadTasks();
      final h = await repo.loadHabits();
      expect(t.map((e) => e.toJson()), tasks.map((e) => e.toJson()));
      expect(h.map((e) => e.toJson()), habits.map((e) => e.toJson()));
      expect((await repo.loadSettings()).haptics, isFalse);
    });

    test('corrupt data falls back to empty', () async {
      final store = MemoryStore()..data['momentum.v1.tasks'] = '{not json';
      expect(await MomentumStorage(store).loadTasks(), isEmpty);
    });
  });
}
