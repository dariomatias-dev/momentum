import 'package:app_ui/src/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive corner scale. Components take the role the spec
/// gives them; values off this scale need a documented reason.
abstract final class AppShapes {
  static const double none = 0;

  /// Tooltips, snackbars, inner corners of connected groups.
  static const double extraSmall = 4;

  /// Chips, tags, small inline containers.
  static const double small = 8;

  /// Text fields, pressed buttons, small cards.
  static const double medium = 12;

  /// FABs, cards inside sheets, drag targets.
  static const double large = 16;

  /// Content cards and grouped lists.
  static const double largeIncreased = 20;

  /// Sheets, dialogs, hero surfaces, the navigation bar.
  static const double extraLarge = 28;
  static const double extraLargeIncreased = 32;
  static const double extraExtraLarge = 48;

  /// Pill: badges, status capsules, progress tracks.
  static const double full = 999;

  /// Inner corner radius for segmented (grouped) lists and button groups.
  static const double inner = extraSmall;
}

/// Layered surfaces: a soft canvas with crisp, elevated-by-contrast cards –
/// the layering used by large-scale Material products.
extension AppSurfaces on ColorScheme {
  bool get isLight => brightness == Brightness.light;

  /// Page background.
  Color get canvas => isLight ? surfaceContainerLow : surface;

  /// Primary content containers (cards, list groups, sheets).
  Color get card => isLight ? surfaceContainerLowest : surfaceContainer;

  /// Recessed fills inside cards (inputs, tracks, chips).
  Color get recessed => isLight ? surfaceContainer : surfaceContainerHighest;
}

abstract final class AppTheme {
  /// Full M3 scheme generated from [seed], cached: generating a scheme is
  /// the costly part of a theme change, and settings rebuild often.
  static ColorScheme scheme(
    Color seed,
    Brightness brightness, [
    DynamicSchemeVariant variant = DynamicSchemeVariant.tonalSpot,
  ]) => _schemeCache[(seed.toARGB32(), brightness, variant)] ??=
      ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
        dynamicSchemeVariant: variant,
      );

  static final Map<(int, Brightness, DynamicSchemeVariant), ColorScheme>
  _schemeCache = {};

  /// Theme for [cs], cached per scheme instance so rebuilding the app for an
  /// unrelated setting reuses the same [ThemeData] (and skips the theme
  /// animation entirely).
  static ThemeData build(ColorScheme cs) => _themeCache[cs] ??= _build(cs);

  static final Expando<ThemeData> _themeCache = Expando('AppTheme.build');

  /// Theme that keeps [base]'s neutral surfaces and takes only the accent
  /// roles from [accent] (a habit's own palette, for instance). Cached per
  /// pair of scheme instances.
  static ThemeData accented(ColorScheme base, ColorScheme accent) =>
      (_accentCache[base] ??= Expando<ThemeData>())[accent] ??= build(
        base.copyWith(
          primary: accent.primary,
          onPrimary: accent.onPrimary,
          primaryContainer: accent.primaryContainer,
          onPrimaryContainer: accent.onPrimaryContainer,
          secondaryContainer: accent.secondaryContainer,
          onSecondaryContainer: accent.onSecondaryContainer,
          inversePrimary: accent.inversePrimary,
          surfaceTint: accent.surfaceTint,
        ),
      );

  static final _accentCache = Expando<Expando<ThemeData>>('AppTheme.accented');

  /// Tonal scheme for an accent [hue] (0–360), cached. Used for per-item
  /// palettes that sit next to the brand color.
  static ColorScheme hue(double hue, Brightness brightness) =>
      _hueCache[(hue, brightness)] ??= ColorScheme.fromSeed(
        seedColor: HSLColor.fromAHSL(1, hue, 0.65, 0.48).toColor(),
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
      );

  static final Map<(double, Brightness), ColorScheme> _hueCache = {};

  static ThemeData _build(ColorScheme cs) {
    final text = AppTypography.textTheme().apply(
      bodyColor: cs.onSurface,
      displayColor: cs.onSurface,
    );

    // M3 Expressive buttons morph: round at rest, squarer while pressed.
    WidgetStateProperty<OutlinedBorder> morphingShape([
      double pressed = AppShapes.medium,
    ]) => WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(pressed))
          : const StadiumBorder(),
    );

    const buttonAnim = Durations.short4;
    final buttonText = WidgetStatePropertyAll(text.labelLarge);
    ButtonStyle buttonStyle() => ButtonStyle(
      shape: morphingShape(),
      animationDuration: buttonAnim,
      textStyle: buttonText,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      brightness: cs.brightness,
      fontFamily: AppTypography.family,
      textTheme: text,
      scaffoldBackgroundColor: cs.canvas,
      canvasColor: cs.canvas,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        // Tonal lift once content scrolls underneath (animated by AppBar).
        backgroundColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.scrolledUnder)
              ? (cs.isLight ? cs.surfaceContainer : cs.surfaceContainerHigh)
              : cs.canvas,
        ),
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle()),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle()),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle().copyWith(
          side: WidgetStatePropertyAll(BorderSide(color: cs.outlineVariant)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          shape: morphingShape(AppShapes.small),
          animationDuration: buttonAnim,
          textStyle: buttonText,
        ),
      ),
      // Icon buttons can't clip their ink, so they keep one stable shape
      // (a morph would leave the ripple out of step with the outline).
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primaryContainer,
        foregroundColor: cs.onPrimaryContainer,
        elevation: 2,
        highlightElevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShapes.large),
        ),
        extendedTextStyle: text.titleSmall,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cs.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShapes.largeIncreased),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppShapes.small)),
        ),
        color: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) {
            return s.contains(WidgetState.selected)
                ? cs.onSurface.withValues(alpha: 0.12)
                : Colors.transparent;
          }
          return s.contains(WidgetState.selected) ? cs.primary : cs.card;
        }),
        labelStyle: text.labelLarge!.copyWith(
          color: WidgetStateColor.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) {
              return cs.onSurface.withValues(alpha: 0.38);
            }
            return s.contains(WidgetState.selected)
                ? cs.onPrimary
                : cs.onSurfaceVariant;
          }),
        ),
        iconTheme: IconThemeData(size: 18, color: cs.primary),
        side: WidgetStateBorderSide.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: cs.outlineVariant),
        ),
        elevation: 0,
        pressElevation: 0,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        elevation: 0,
        backgroundColor: cs.surfaceContainer,
        indicatorColor: cs.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? cs.onSecondaryContainer
                : cs.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? text.labelMedium!.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                )
              : text.labelMedium!.copyWith(color: cs.onSurfaceVariant),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cs.canvas,
        indicatorColor: cs.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        labelType: NavigationRailLabelType.all,
        selectedLabelTextStyle: text.labelMedium!.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: text.labelMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.card,
        modalBackgroundColor: cs.card,
        showDragHandle: true,
        dragHandleColor: cs.outlineVariant,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppShapes.extraLarge),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShapes.extraLarge),
        ),
        titleTextStyle: text.headlineSmall,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: cs.inverseSurface,
        contentTextStyle: text.bodyMedium!.copyWith(color: cs.onInverseSurface),
        actionTextColor: cs.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppShapes.extraSmall),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: cs.recessed,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppShapes.medium),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppShapes.medium),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(cs.card),
        hintStyle: WidgetStatePropertyAll(
          text.bodyLarge!.copyWith(color: cs.onSurfaceVariant),
        ),
        constraints: const BoxConstraints(minHeight: 52),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12),
        ),
      ),
      // Opt into the 2024+ M3 indicator/slider visuals (gaps, stop dots).
      // ignore: deprecated_member_use
      progressIndicatorTheme: const ProgressIndicatorThemeData(year2023: false),
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? const Icon(Icons.check_rounded)
              : null,
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minVerticalPadding: 12,
        iconColor: cs.onSurfaceVariant,
        titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodyMedium!.copyWith(
          color: cs.onSurfaceVariant,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant.withValues(alpha: 0.6),
        space: 1,
        thickness: 1,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: cs.inverseSurface,
          borderRadius: BorderRadius.circular(AppShapes.extraSmall),
        ),
        textStyle: text.bodySmall!.copyWith(color: cs.onInverseSurface),
      ),
    );
  }
}
