import 'package:flutter/foundation.dart';

/// Light/dark preference. Names match Flutter's `ThemePreference` so stored
/// values stay compatible.
enum ThemePreference { system, light, dark }

/// Brand accent the colour scheme is generated from.
enum SeedPalette {
  blue('Azul', 0xFF0B57D0),
  indigo('Índigo', 0xFF3F51D9),
  teal('Petróleo', 0xFF00796B),
  violet('Violeta', 0xFF6A3DF0),
  rose('Rosa', 0xFFC2185B),
  amber('Âmbar', 0xFFB26A00);

  const SeedPalette(this.label, this.argb);
  final String label;
  final int argb;
}

/// How the colour scheme is derived from the seed.
enum PaletteStyle {
  fidelity('Fiel'),
  tonal('Tonal'),
  vibrant('Vibrante'),
  expressive('Expressiva');

  const PaletteStyle(this.label);
  final String label;
}

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemePreference.system,
    this.seed = SeedPalette.blue,
    this.paletteStyle = PaletteStyle.fidelity,
    this.useDynamicColor = false,
    this.reduceMotion = false,
    this.haptics = true,
    this.notifications = false,
    this.weeklySummary = true,
    this.seenAchievements = const {},
    this.dismissedSummary,
    this.dismissedPlan,
  });

  final ThemePreference themeMode;
  final SeedPalette seed;
  final PaletteStyle paletteStyle;
  final bool useDynamicColor;
  final bool reduceMotion;
  final bool haptics;

  /// Reminders for habits and tasks (and the weekly summary) are delivered.
  final bool notifications;
  final bool weeklySummary;

  /// Achievement ids already celebrated.
  final Set<String> seenAchievements;

  /// Week key ([Dates.key] of its Monday) whose summary card was dismissed.
  final String? dismissedSummary;

  /// Day key whose "plan tomorrow" card was dismissed.
  final String? dismissedPlan;

  AppSettings copyWith({
    ThemePreference? themeMode,
    SeedPalette? seed,
    PaletteStyle? paletteStyle,
    bool? useDynamicColor,
    bool? reduceMotion,
    bool? haptics,
    bool? notifications,
    bool? weeklySummary,
    Set<String>? seenAchievements,
    String? dismissedSummary,
    String? dismissedPlan,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    seed: seed ?? this.seed,
    paletteStyle: paletteStyle ?? this.paletteStyle,
    useDynamicColor: useDynamicColor ?? this.useDynamicColor,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    haptics: haptics ?? this.haptics,
    notifications: notifications ?? this.notifications,
    weeklySummary: weeklySummary ?? this.weeklySummary,
    seenAchievements: seenAchievements ?? this.seenAchievements,
    dismissedSummary: dismissedSummary ?? this.dismissedSummary,
    dismissedPlan: dismissedPlan ?? this.dismissedPlan,
  );

  Map<String, Object?> toJson() => {
    'themeMode': themeMode.name,
    'seed': seed.name,
    'paletteStyle': paletteStyle.name,
    'useDynamicColor': useDynamicColor,
    'reduceMotion': reduceMotion,
    'haptics': haptics,
    'notifications': notifications,
    'weeklySummary': weeklySummary,
    'seenAchievements': seenAchievements.toList()..sort(),
    'dismissedSummary': dismissedSummary,
    'dismissedPlan': dismissedPlan,
  };

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    themeMode:
        ThemePreference.values.asNameMap()[json['themeMode']] ??
        ThemePreference.system,
    seed: SeedPalette.values.asNameMap()[json['seed']] ?? SeedPalette.blue,
    paletteStyle:
        PaletteStyle.values.asNameMap()[json['paletteStyle']] ??
        PaletteStyle.fidelity,
    useDynamicColor: json['useDynamicColor'] as bool? ?? false,
    reduceMotion: json['reduceMotion'] as bool? ?? false,
    haptics: json['haptics'] as bool? ?? true,
    notifications: json['notifications'] as bool? ?? false,
    weeklySummary: json['weeklySummary'] as bool? ?? true,
    seenAchievements: {
      for (final id in (json['seenAchievements'] as List<Object?>? ?? const []))
        id! as String,
    },
    dismissedSummary: json['dismissedSummary'] as String?,
    dismissedPlan: json['dismissedPlan'] as String?,
  );
}
