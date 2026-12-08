// Component gallery in light and dark, with the bundled font.
//
// Regenerate: fvm flutter test test/golden --update-goldens
@Tags(['golden'])
library;

import 'dart:io';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

String get _flutterRoot {
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/bin/cache/artifacts').existsSync()) {
    dir = dir.parent;
  }
  return dir.path;
}

class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.canvas,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          HeroSurface(
            primaryShape: MShape.cookie9,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const AppLogo(size: 56),
                const SizedBox(width: 16),
                Text(
                  'Momentum',
                  style: Theme.of(context).textTheme.headlineMedium!
                      .copyWith(color: HeroSurface.foreground(cs)),
                ),
              ],
            ),
          ),
          const SectionHeader('Formas'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final s in [
                MShape.cookie9,
                MShape.sunny,
                MShape.flower,
                MShape.clover8,
                MShape.gem,
                MShape.pentagon,
              ])
                ShapeIcon(
                  shape: s,
                  color: cs.primaryContainer,
                  icon: Icons.star_rounded,
                  iconColor: cs.onPrimaryContainer,
                ),
            ],
          ),
          const SectionHeader('Controles'),
          SegmentedGroup(
            children: [
              SwitchTile(
                icon: Icons.notifications_rounded,
                title: 'Ligado',
                value: true,
                onChanged: (_) {},
              ),
              SwitchTile(
                icon: Icons.vibration_rounded,
                title: 'Desligado',
                value: false,
                onChanged: (_) {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                avatar: const ChipAvatar(Icons.today_rounded, selected: true),
                label: const Text('Hoje'),
                selected: true,
                onSelected: (_) {},
              ),
              ChoiceChip(
                avatar: const ChipAvatar(
                  Icons.upcoming_rounded,
                  selected: false,
                ),
                label: const Text('Próximas'),
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
          const SectionHeader('Progresso'),
          Row(
            children: [
              WavyCircularProgress(
                value: 0.62,
                size: 96,
                color: cs.primary,
                trackColor: cs.primaryContainer,
                semanticsLabel: 'Progresso',
                child: Text(
                  '62%',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: WavyLinearProgress(
                  value: 0.4,
                  color: cs.tertiary,
                  trackColor: cs.tertiaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          EditorActions(
            primaryLabel: 'Salvar',
            primaryIcon: Icons.check_rounded,
            onPrimary: () {},
            onDelete: () {},
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(() async {
    await _loadFont(AppTypography.family, 'assets/fonts/RobotoFlex.ttf');
    await _loadFont(
      'MaterialIcons',
      '$_flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  for (final b in Brightness.values) {
    testWidgets('gallery ${b.name}', (tester) async {
      tester.view.physicalSize = const Size(412 * 2, 915 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(AppTheme.scheme(const Color(0xFF0B57D0), b)),
          home: const _Gallery(),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/gallery_${b.name}.png'),
      );
    });
  }
}
