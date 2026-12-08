import 'package:material_ui/material_ui.dart';

/// Expressive type scale built on Roboto Flex's variable axes.
///
/// Display/headline roles get a wider, heavier cut so key moments (dates,
/// scores, streaks) feel bold, while body/label roles stay calm for reading.
abstract final class AppTypography {
  /// Bundled with this package, hence the `packages/app_ui/` prefix.
  static const family = 'packages/app_ui/RobotoFlex';

  static TextStyle _style(
    double size,
    double height,
    double weight, {
    double width = 100,
    double tracking = 0,
    double grade = 0,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: height / size,
      letterSpacing: tracking,
      fontWeight: _nearestWeight(weight),
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('wdth', width),
        FontVariation('opsz', size.clamp(8, 144)),
        FontVariation('GRAD', grade),
      ],
    );
  }

  static FontWeight _nearestWeight(double w) {
    final index = ((w / 100).round() - 1).clamp(0, 8);
    return FontWeight.values[index];
  }

  // Product-grade scale: tight, confident headlines; calm body copy.
  static TextTheme textTheme() => TextTheme(
    displayLarge: _style(57, 64, 600, width: 104, tracking: -1.5),
    displayMedium: _style(45, 52, 600, width: 104, tracking: -1),
    displaySmall: _style(36, 44, 600, width: 102, tracking: -0.6),
    headlineLarge: _style(32, 40, 600, width: 102, tracking: -0.5),
    headlineMedium: _style(28, 36, 600, width: 102, tracking: -0.4),
    headlineSmall: _style(24, 32, 600, tracking: -0.2),
    titleLarge: _style(22, 28, 560, tracking: -0.1),
    titleMedium: _style(16, 24, 560, tracking: 0.1),
    titleSmall: _style(14, 20, 560, tracking: 0.1),
    bodyLarge: _style(16, 24, 400, tracking: 0.1),
    bodyMedium: _style(14, 20, 400, tracking: 0.15),
    bodySmall: _style(12, 16, 400, tracking: 0.3),
    labelLarge: _style(14, 20, 560, tracking: 0.1),
    labelMedium: _style(12, 16, 560, tracking: 0.4),
    labelSmall: _style(11, 16, 560, tracking: 0.4),
  );
}

extension ExpressiveText on TextStyle {
  /// Emphasized variant: heavier and wider without changing size.
  TextStyle get emphasized => copyWith(
    fontWeight: FontWeight.w700,
    fontVariations: [
      for (final v in fontVariations ?? const <FontVariation>[])
        if (v.axis != 'wght' && v.axis != 'wdth') v,
      const FontVariation('wght', 720),
      const FontVariation('wdth', 108),
    ],
  );

  /// Condensed numerals for dense data.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
