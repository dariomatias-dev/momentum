import 'package:app_ui/app_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/momentum_app.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/ui/shell/widgets/app_navigation_bar.dart';

/// The app has continuous decorative motion, so tests pump fixed frames
/// instead of pumpAndSettle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<MomentumStorage> boot(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final repo = MomentumStorage(MemoryStore());
    await tester.pumpWidget(
      MomentumApp(repository: repo, initialSettings: settings),
    );
    await settle(tester);
    return repo;
  }

  testWidgets('first run shows welcome, then creates and completes a task', (
    tester,
  ) async {
    final repo = await boot(tester);
    expect(find.text('Bem-vindo ao Momentum'), findsOneWidget);

    await tester.tap(find.text('Primeira tarefa'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Escrever testes');
    await tester.pump();
    await tester.ensureVisible(find.text('Adicionar'));
    await tester.pump();
    await tester.tap(find.text('Adicionar'));
    await settle(tester);

    expect(find.text('Escrever testes'), findsOneWidget);
    expect((await repo.loadTasks()).single.title, 'Escrever testes');

    await tester.tap(
      find.bySemanticsLabel(RegExp('Escrever testes, prioridade')),
    );
    await settle(tester);
    expect((await repo.loadTasks()).single.isDone, isTrue);
    expect(find.text('Dia completo! Você manteve o ritmo.'), findsOneWidget);
  });

  testWidgets(
    'sample data renders every tab in dark theme with reduced motion',
    (tester) async {
      await boot(
        tester,
        settings: const AppSettings(
          themeMode: ThemePreference.dark,
          reduceMotion: true,
        ),
      );
      await tester.tap(find.text('Explorar com dados de exemplo'));
      await settle(tester);
      expect(find.text('Hábitos de hoje'), findsOneWidget);

      for (final tab in ['Tarefas', 'Hábitos', 'Estatísticas', 'Hoje']) {
        await tester.tap(
          find.descendant(
            of: find.byType(AppNavigationBar),
            matching: find.bySemanticsLabel(tab),
          ),
        );
        await settle(tester);
        expect(tester.takeException(), isNull, reason: tab);
      }

      await tester.tap(
        find.descendant(
          of: find.byType(AppNavigationBar),
          matching: find.bySemanticsLabel('Estatísticas'),
        ),
      );
      await settle(tester);
      expect(find.text('Momentum da semana'), findsOneWidget);
    },
  );

  testWidgets('FAB menu opens and launches habit editor', (tester) async {
    await boot(tester);
    await tester.tap(find.byTooltip('Criar'));
    await settle(tester);
    await tester.tap(find.text('Novo hábito').last);
    await settle(tester);
    expect(find.text('Frequência'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Caminhar');
    await tester.pump();
    await tester.tap(find.text('Criar hábito').last);
    await settle(tester);
    expect(find.text('Caminhar'), findsWidgets);
  });

  testWidgets('system colors apply on the first frame', (tester) async {
    const accent = Color(0xFF8B5000);
    await tester.pumpWidget(
      MomentumApp(
        repository: MomentumStorage(MemoryStore()),
        initialSettings: const AppSettings(useDynamicColor: true),
        systemAccent: accent,
      ),
    );
    final primary = Theme.of(tester.element(find.byType(Scaffold).first))
        .colorScheme
        .primary;
    expect(primary, AppTheme.scheme(accent, Brightness.light).primary);
    await settle(tester);
  });
}
