import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/momentum_app.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/data/services/notification_permission_service.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/models/task.dart';

import 'app_test.dart' show settle;

/// Scriptable permission: [onRequest] decides what the system prompt returns.
class _FakePermissions implements NotificationPermissionService {
  _FakePermissions(this.status, {this.onRequest});

  NotificationPermission status;
  NotificationPermission Function()? onRequest;
  int prompts = 0;
  int settingsOpened = 0;

  @override
  Future<NotificationPermission> check() async => status;

  @override
  Future<NotificationPermission> request() async {
    if (status != NotificationPermission.denied) return status;
    prompts++;
    return status = onRequest?.call() ?? status;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  Future<MomentumStorage> openSettings(
    WidgetTester tester,
    _FakePermissions permissions, {
    AppSettings settings = const AppSettings(),
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final repo = MomentumStorage(MemoryStore());
    await repo.saveTasks([
      Task(id: 't', title: 'x', createdAt: DateTime.now()),
    ]);
    await tester.pumpWidget(
      MomentumApp(
        repository: repo,
        initialSettings: settings,
        permissions: permissions,
      ),
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Ajustes'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Resumo semanal'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await settle(tester);
    return repo;
  }

  Future<void> tapReminders(WidgetTester tester) async {
    final tile = find.textContaining('Avisos de hábitos');
    await tester.ensureVisible(tile);
    await tester.pump();
    await tester.tap(tile);
    await settle(tester);
  }

  testWidgets('not asked yet: explains, prompts and turns reminders on', (
    tester,
  ) async {
    final p = _FakePermissions(
      NotificationPermission.denied,
      onRequest: () => NotificationPermission.granted,
    );
    final repo = await openSettings(tester, p);
    await tapReminders(tester);
    expect(find.text('Receber lembretes?'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await settle(tester);
    expect(p.prompts, 1);
    expect((await repo.loadSettings()).notifications, isTrue);
  });

  testWidgets('"Agora não" skips the system prompt', (tester) async {
    final p = _FakePermissions(NotificationPermission.denied);
    final repo = await openSettings(tester, p);
    await tapReminders(tester);
    await tester.tap(find.text('Agora não'));
    await settle(tester);
    expect(p.prompts, 0);
    expect((await repo.loadSettings()).notifications, isFalse);
  });

  testWidgets('denied at the prompt keeps reminders off and offers retry', (
    tester,
  ) async {
    final p = _FakePermissions(
      NotificationPermission.denied,
      onRequest: () => NotificationPermission.denied,
    );
    final repo = await openSettings(tester, p);
    await tapReminders(tester);
    await tester.tap(find.text('Continuar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tentar de novo'), findsOneWidget);
    await settle(tester);
    expect((await repo.loadSettings()).notifications, isFalse);
  });

  testWidgets('blocked: opens system settings and enables on return', (
    tester,
  ) async {
    final p = _FakePermissions(NotificationPermission.permanentlyDenied);
    final repo = await openSettings(tester, p);
    await tapReminders(tester);
    expect(find.text('Notificações bloqueadas'), findsOneWidget);
    await tester.tap(find.text('Abrir configurações'));
    await settle(tester);
    expect(p.settingsOpened, 1);

    p.status = NotificationPermission.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect((await repo.loadSettings()).notifications, isTrue);
  });

  testWidgets('revoked in the system: settings shows a warning', (
    tester,
  ) async {
    final p = _FakePermissions(NotificationPermission.permanentlyDenied);
    await openSettings(
      tester,
      p,
      settings: const AppSettings(notifications: true),
    );
    expect(find.text('Notificações bloqueadas no sistema'), findsOneWidget);

    p.status = NotificationPermission.granted;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(find.text('Notificações bloqueadas no sistema'), findsNothing);
  });
}
