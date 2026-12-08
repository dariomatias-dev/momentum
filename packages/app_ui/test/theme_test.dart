import 'package:app_ui/app_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('builds light and dark themes from any seed', () {
    for (final b in Brightness.values) {
      final cs = AppTheme.scheme(const Color(0xFF0B57D0), b);
      final theme = AppTheme.build(cs);
      expect(theme.colorScheme.brightness, b);
      expect(
        theme.textTheme.bodyLarge!.fontFamily,
        'packages/app_ui/RobotoFlex',
      );
    }
  });

  test('hue schemes are cached and follow brightness', () {
    final a = AppTheme.hue(150, Brightness.light);
    expect(identical(a, AppTheme.hue(150, Brightness.light)), isTrue);
    expect(AppTheme.hue(150, Brightness.dark).brightness, Brightness.dark);
  });

  test('layered surfaces differ between canvas and card', () {
    final cs = AppTheme.scheme(const Color(0xFF0B57D0), Brightness.light);
    expect(cs.canvas, isNot(cs.card));
  });

  test('schemes and themes are cached for repeated settings rebuilds', () {
    const seed = Color(0xFF00696B);
    final cs = AppTheme.scheme(seed, Brightness.dark);
    expect(identical(cs, AppTheme.scheme(seed, Brightness.dark)), isTrue);
    expect(identical(AppTheme.build(cs), AppTheme.build(cs)), isTrue);
    expect(
      identical(
        cs,
        AppTheme.scheme(seed, Brightness.dark, DynamicSchemeVariant.vibrant),
      ),
      isFalse,
    );
  });
}
