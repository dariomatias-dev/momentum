import 'package:app_ui/app_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {bool haptics = true}) => MaterialApp(
  theme: AppTheme.build(
    AppTheme.scheme(const Color(0xFF0B57D0), Brightness.light),
  ),
  home: HapticScope(
    enabled: haptics,
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('haptics', () {
    Future<List<String>> tapSwitch(WidgetTester tester, bool enabled) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') calls.add('$call');
          return null;
        },
      );
      await tester.pumpWidget(
        _host(AppSwitch(value: false, onChanged: (_) {}), haptics: enabled),
      );
      await tester.tap(find.byType(AppSwitch));
      await tester.pump(const Duration(milliseconds: 300));
      return calls;
    }

    testWidgets('fires when enabled', (tester) async {
      expect(await tapSwitch(tester, true), isNotEmpty);
    });

    testWidgets('silent when the scope disables it', (tester) async {
      expect(await tapSwitch(tester, false), isEmpty);
    });
  });

  testWidgets('AppSwitch reports the toggled value', (tester) async {
    bool? value;
    await tester.pumpWidget(
      _host(AppSwitch(value: false, onChanged: (v) => value = v)),
    );
    await tester.tap(find.byType(AppSwitch));
    await tester.pump(const Duration(milliseconds: 300));
    expect(value, isTrue);
  });

  testWidgets('SwitchTile is disabled without a callback', (tester) async {
    await tester.pumpWidget(
      _host(const SwitchTile(title: 'Opção', value: true, onChanged: null)),
    );
    expect(tester.widget<ListTile>(find.byType(ListTile)).enabled, isFalse);
  });

  testWidgets('reorder sheet returns the saved order', (tester) async {
    List<String>? result;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showReorderSheet<String>(
              context,
              title: 'Ordem',
              items: const ['a', 'b', 'c'],
              label: (s) => s,
              leading: (_) => const SizedBox.square(dimension: 24),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final handle = find.byIcon(Icons.drag_handle_rounded).first;
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await drag.moveBy(const Offset(0, 140));
    await tester.pump(const Duration(milliseconds: 200));
    await drag.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar ordem'));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.first, isNot('a'));
    expect(result!.toSet(), {'a', 'b', 'c'});
  });

  testWidgets('SectionHeader is exposed as a header', (tester) async {
    await tester.pumpWidget(_host(const SectionHeader('Título')));
    expect(
      tester.getSemantics(find.text('Título')),
      matchesSemantics(isHeader: true, label: 'Título'),
    );
  });

  testWidgets('StatusPill exposes its semantics label', (tester) async {
    await tester.pumpWidget(
      _host(
        const StatusPill(
          icon: Icons.local_fire_department_rounded,
          label: '7',
          foreground: Colors.black,
          semanticsLabel: 'Sequência de 7 dias',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Sequência de 7 dias'), findsOneWidget);
  });

  testWidgets('SwatchButton reports selection and taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        SwatchButton(
          color: Colors.blue,
          onColor: Colors.white,
          selected: true,
          label: 'Cor Azul',
          caption: 'Azul',
          onTap: () => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.bySemanticsLabel('Cor Azul'));
    expect(
      node.getSemanticsData().flagsCollection.isSelected.toBoolOrNull(),
      isTrue,
    );
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('Azul'));
    expect(taps, 1);
  });

  testWidgets('PickerTile shows chevron, clear when set, disabled', (
    tester,
  ) async {
    var cleared = false;
    Widget tile({required bool set, VoidCallback? onTap}) => PickerTile(
      icon: Icons.schedule_rounded,
      title: 'Horário',
      value: set ? '14:00' : 'Dia todo',
      isSet: set,
      onTap: onTap,
      onClear: () => cleared = true,
    );
    await tester.pumpWidget(_host(tile(set: false, onTap: () {})));
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.pumpWidget(_host(tile(set: true, onTap: () {})));
    await tester.tap(find.byTooltip('Remover'));
    expect(cleared, isTrue);
    await tester.pumpWidget(_host(tile(set: true)));
    expect(find.byTooltip('Remover'), findsNothing);
  });

  test('window classes follow Material breakpoints', () {
    expect(WindowClass.of(599), WindowClass.compact);
    expect(WindowClass.of(600), WindowClass.medium);
    expect(WindowClass.of(840), WindowClass.expanded);
  });
}
