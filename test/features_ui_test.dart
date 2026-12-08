import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/momentum_app.dart';
import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/settings_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/data/services/backup_files.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/backup.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/today/view_models/today_view_model.dart';
import 'package:momentum/utils/dates.dart';

import 'app_test.dart' show settle;

class _MemoryFiles implements BackupFiles {
  String? saved;
  String? toOpen;

  @override
  Future<bool> save(String fileName, String contents) async {
    saved = contents;
    return true;
  }

  @override
  Future<String?> open() async => toOpen;
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('today view model', () {
    final today = DateTime(2026, 12, 6); // Sunday
    late TaskRepository tasks;
    late HabitRepository habits;
    late SettingsRepository settings;

    setUp(() {
      final storage = MomentumStorage(MemoryStore());
      tasks = TaskRepository(storage);
      habits = HabitRepository(storage);
      settings = SettingsRepository(storage, const AppSettings());
      tasks.add(Task(id: 'a', title: 'a', due: today, createdAt: today));
      tasks.add(
        Task(
          id: 'b',
          title: 'b',
          due: Dates.addDays(today, -1),
          completedAt: Dates.addDays(today, -1),
          createdAt: today,
        ),
      );
      habits.add(
        Habit(id: 'h', name: 'h', createdAt: Dates.addDays(today, -7)),
      );
    });

    TodayState at(int hour) => TodayViewModel(
      tasks: tasks,
      habits: habits,
      settings: settings,
      clock: () => today.add(Duration(hours: hour)),
    ).state;

    test('plan tomorrow only in the evening and until dismissed', () {
      expect(at(10).planCandidates, isEmpty);
      expect(at(19).planCandidates.map((t) => t.id), ['a']);
      settings.update((s) => s.copyWith(dismissedPlan: Dates.key(today)));
      expect(at(19).planCandidates, isEmpty);
    });

    test('weekly recap on Sunday until dismissed', () {
      final s = at(10);
      expect(s.summary, isNotNull);
      settings.update((x) => x.copyWith(dismissedSummary: s.summaryKey));
      expect(at(10).summary, isNull);
    });

    test('manual order wins over default sorting', () {
      tasks.add(
        Task(
          id: 'c',
          title: 'c',
          due: today,
          priority: Priority.urgent,
          createdAt: today,
        ),
      );
      expect(at(10).open.map((t) => t.id), ['c', 'a']);
      tasks.reorder(['a', 'c']);
      expect(at(10).open.map((t) => t.id), ['a', 'c']);
    });
  });

  testWidgets('settings exports and restores a backup', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final files = _MemoryFiles();
    final repo = MomentumStorage(MemoryStore());
    final now = DateTime.now();
    await repo.saveTasks([Task(id: 't', title: 'Original', createdAt: now)]);
    await tester.pumpWidget(
      MomentumApp(
        repository: repo,
        initialSettings: const AppSettings(),
        backupFiles: files,
      ),
    );
    await settle(tester);

    await tester.tap(find.byTooltip('Ajustes'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Exportar backup'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Exportar backup'));
    await settle(tester);
    expect(BackupCodec.decode(files.saved!).tasks.single.title, 'Original');

    files.toOpen = BackupCodec.encode(
      [Task(id: 'r', title: 'Restaurada', createdAt: now)],
      const [],
      now,
    );
    await tester.tap(find.text('Importar backup'));
    await settle(tester);
    expect(find.text('Restaurar backup?'), findsOneWidget);
    await tester.tap(find.text('Restaurar'));
    await settle(tester);
    expect((await repo.loadTasks()).single.title, 'Restaurada');

    files.toOpen = '{"app": "outro"}';
    await tester.tap(find.text('Importar backup'));
    await settle(tester);
    expect(find.text('Restaurar backup?'), findsNothing);
  });
}
