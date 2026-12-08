import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the layer rules documented in docs/ARCHITECTURE.md.
void main() {
  Iterable<(String, String)> importsOf(String dir) sync* {
    final files = Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    final re = RegExp(r"^(?:import|export) '([^']+)';", multiLine: true);
    for (final f in files) {
      for (final m in re.allMatches(f.readAsStringSync())) {
        yield (f.path, m.group(1)!);
      }
    }
  }

  void expectNoImports(String dir, List<String> forbidden) {
    final violations = [
      for (final (file, uri) in importsOf(dir))
        if (forbidden.any(uri.startsWith)) '$file -> $uri',
    ];
    expect(violations, isEmpty, reason: 'Layer rule broken in $dir');
  }

  test('domain depends on nothing but utils (no UI, no data services)', () {
    expectNoImports('lib/domain/models', [
      'package:material_ui',
      'package:flutter/material.dart',
      'package:flutter/widgets.dart',
      'package:momentum/ui/',
      'package:momentum/data/',
      'package:momentum/app/',
    ]);
    expectNoImports('lib/domain', [
      'package:material_ui',
      'package:momentum/ui/',
      'package:momentum/app/',
    ]);
  });

  test('data layer never reaches into UI or app wiring', () {
    expectNoImports('lib/data', [
      'package:material_ui',
      'package:flutter/material.dart',
      'package:momentum/ui/',
      'package:momentum/app/',
    ]);
  });

  test('shared UI (ui/core) does not depend on features', () {
    final features = ['today', 'tasks', 'habits', 'stats', 'settings', 'shell'];
    expectNoImports('lib/ui/core', [
      for (final f in features) 'package:momentum/ui/$f/',
    ]);
  });

  test('design system package stays app-agnostic', () {
    expectNoImports('packages/app_ui/lib', ['package:momentum/']);
    final pubspec = File('packages/app_ui/pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('momentum:'), isFalse);
  });

  test('UI primitives live in app_ui, not in the app', () {
    for (final dir in ['theme', 'motion', 'shapes']) {
      expect(
        Directory('lib/ui/core/$dir').existsSync(),
        isFalse,
        reason: 'lib/ui/core/$dir belongs in packages/app_ui',
      );
    }
  });

  test('view models are UI-free (no widgets, no BuildContext)', () {
    for (final f in ['today', 'tasks', 'habits', 'stats']) {
      final dir = 'lib/ui/$f/view_models';
      if (!Directory(dir).existsSync()) continue;
      for (final file in Directory(dir).listSync().whereType<File>()) {
        expect(
          file.readAsStringSync().contains('BuildContext'),
          isFalse,
          reason: '${file.path} must not take a BuildContext',
        );
      }
    }
  });
}
