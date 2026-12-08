// Visual snapshots of the main screens with real fonts.
//
// Regenerate: fvm flutter test test/golden --update-goldens
@Tags(['golden'])
library;

import 'dart:io';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/momentum_app.dart';
import 'package:momentum/data/seed/sample_data.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/ui/achievements/widgets/achievement_widgets.dart';
import 'package:momentum/ui/shell/widgets/app_navigation_bar.dart';
import 'package:momentum/utils/dates.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final bytes = File(p).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

String get _flutterRoot {
  // .../bin/cache/dart-sdk/bin/dart → flutter root
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/bin/cache/artifacts').existsSync()) {
    dir = dir.parent;
  }
  return dir.path;
}

Future<void> _pumpFrames(WidgetTester tester, [int n = 25]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    await _loadFont(AppTypography.family, [
      'packages/app_ui/assets/fonts/RobotoFlex.ttf',
    ]);
    await _loadFont('MaterialIcons', [
      '$_flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  Future<void> boot(
    WidgetTester tester, {
    bool sample = true,
    AppSettings? settings,
    bool settle = true,
    Size size = const Size(412, 915),
  }) async {
    final today = Dates.today();
    // Time-dependent cards (plan tomorrow, weekly recap) stay out of the
    // shared shots so they don't change with the hour or weekday.
    settings ??= AppSettings(
      dismissedPlan: Dates.key(today),
      dismissedSummary: Dates.key(Dates.startOfWeek(Dates.addDays(today, -1))),
    );
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 32);
    addTearDown(tester.view.reset);
    // Render real shadows instead of the test framework's outline stand-ins.
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final repo = MomentumStorage(MemoryStore());
    if (sample) {
      final now = DateTime.now();
      await repo.saveTasks(SampleData.tasks(now));
      await repo.saveHabits(SampleData.habits(now));
    }
    await tester.pumpWidget(
      MomentumApp(repository: repo, initialSettings: settings),
    );
    if (settle) await _pumpFrames(tester);
  }

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppNavigationBar),
        matching: find.bySemanticsLabel(label),
      ),
    );
    await _pumpFrames(tester);
  }

  Future<void> snap(String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('$name.png'));

  testWidgets('screens', (tester) async {
    await boot(tester);
    await snap('01_today');
    await tab(tester, 'Tarefas');
    await snap('02_tasks');
    await tab(tester, 'Hábitos');
    await snap('03_habits');
    await tester.tap(find.text('Ler 20 páginas'));
    await _pumpFrames(tester);
    await snap('04_habit_detail');
    await tester.tap(find.byTooltip('Mais opções'));
    await _pumpFrames(tester);
    await snap('20_habit_menu');
    await tester.tap(find.text('Excluir hábito'));
    await _pumpFrames(tester);
    await snap('21_delete_dialog');
    await tester.tap(find.text('Cancelar'));
    await _pumpFrames(tester);
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -3000),
    );
    await _pumpFrames(tester);
    await snap('22_habit_detail_end');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await _pumpFrames(tester);
    await tab(tester, 'Estatísticas');
    await snap('05_stats');
    await tab(tester, 'Hoje');
    await tester.tap(find.byTooltip('Criar'));
    await _pumpFrames(tester);
    await snap('06_fab_menu');
    await tester.tap(find.text('Nova tarefa').last);
    await _pumpFrames(tester);
    await snap('07_task_editor');
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -2000),
    );
    await _pumpFrames(tester);
    await snap('19_task_editor_end');
  });

  testWidgets('achievements and habit editor', (tester) async {
    await boot(tester);
    await tab(tester, 'Estatísticas');
    await tester.scrollUntilVisible(
      find.byType(AchievementGrid),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -200),
    );
    await _pumpFrames(tester);
    await snap('17_achievements');
    await tab(tester, 'Hábitos');
    await tester.longPress(find.text('Beber água'));
    await _pumpFrames(tester);
    await snap('18_habit_actions');
  });

  for (final (name, size) in [
    ('tablet', const Size(800, 1280)),
    ('landscape', const Size(1280, 800)),
    ('phone_land', const Size(915, 412)),
  ]) {
    testWidgets('$name layout', (tester) async {
      await boot(tester, size: size);
      await snap('${name}_1_today');
      await tester.tap(find.byTooltip('Ajustes'));
      await _pumpFrames(tester);
      await snap('${name}_5_settings');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await _pumpFrames(tester);
      for (final (i, label) in [
        (2, 'Tarefas'),
        (3, 'Hábitos'),
        (4, 'Estatísticas'),
      ]) {
        await tester.tap(find.text(label).first);
        await _pumpFrames(tester);
        await snap('${name}_${i}_${label.toLowerCase()}');
      }
      await tester.tap(find.text('Hoje').first);
      await _pumpFrames(tester);
      await tester.tap(find.byTooltip('Criar'));
      await _pumpFrames(tester);
      await tester.tap(find.text('Nova tarefa').last);
      await _pumpFrames(tester);
      await snap('${name}_6_editor');
    });
  }

  testWidgets('splash', (tester) async {
    await boot(tester, settle: false);
    await tester.pump(const Duration(milliseconds: 700));
    await snap('00_splash');
    await _pumpFrames(tester);
  });

  testWidgets('swipe between pages', (tester) async {
    await boot(tester);
    final gesture = await tester.startGesture(const Offset(300, 300));
    await gesture.moveBy(const Offset(-40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-160, 0));
    await tester.pump();
    await snap('15_swipe');
    await gesture.up();
    await _pumpFrames(tester);
  });

  testWidgets('end of list', (tester) async {
    await boot(tester);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -3000),
    );
    await _pumpFrames(tester);
    await snap('16_today_end');
  });

  testWidgets('empty + settings', (tester) async {
    await boot(tester, sample: false);
    await snap('08_welcome');
    await tester.tap(find.byTooltip('Ajustes'));
    await _pumpFrames(tester);
    await snap('09_settings');
  });

  testWidgets('interactions', (tester) async {
    await boot(tester);
    await tester.tap(
      find.bySemanticsLabel(
        RegExp('Estudar para a prova de inglês, prioridade'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 220));
    await snap('10_task_completing');
    await _pumpFrames(tester, 12);
    await snap('11_toast');
    await tester.tap(find.text('Fazer compras do mês'));
    await _pumpFrames(tester);
    await snap('14_task_edit');
  });

  testWidgets('dark', (tester) async {
    await boot(
      tester,
      settings: const AppSettings(themeMode: ThemePreference.dark),
    );
    await snap('12_today_dark');
    await tab(tester, 'Hábitos');
    await snap('13_habits_dark');
  });
}
