import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/models/app_settings.dart';

/// Maps theme settings to Material values.
extension ThemePreferenceVisuals on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}

extension SeedPaletteVisuals on SeedPalette {
  Color get color => Color(argb);
}

extension PaletteStyleVisuals on PaletteStyle {
  /// What the style does, for tooltips and screen readers.
  String get description => switch (this) {
    PaletteStyle.fidelity => 'Fiel à cor escolhida',
    PaletteStyle.tonal => 'Tons suaves e equilibrados',
    PaletteStyle.vibrant => 'Cores mais saturadas',
    PaletteStyle.expressive => 'Mistura de matizes, mais ousada',
  };

  DynamicSchemeVariant get variant => switch (this) {
    PaletteStyle.fidelity => DynamicSchemeVariant.fidelity,
    PaletteStyle.tonal => DynamicSchemeVariant.tonalSpot,
    PaletteStyle.vibrant => DynamicSchemeVariant.vibrant,
    PaletteStyle.expressive => DynamicSchemeVariant.expressive,
  };
}

/// Per-habit tonal palettes. Hues are curated to sit comfortably next to the
/// brand blue.
abstract final class HabitColors {
  static const hues = <double>[220, 200, 175, 150, 95, 45, 25, 350, 300, 265];

  static ColorScheme of(double hue, Brightness brightness) =>
      AppTheme.hue(hue, brightness);
}
