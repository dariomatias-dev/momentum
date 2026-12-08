import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

enum HeroTone {
  /// Saturated brand fill – the single headline card of a screen.
  brand,

  /// Tonal fill – secondary summaries.
  soft,
}

/// The app's "hero" surface: a layered brand fill reserved for one headline
/// card per screen.
///
/// Layers, back to front: a diagonal two-stop gradient, a soft light sheen in
/// the top-left corner, and two oversized brand shapes bleeding off the edges
/// at very low opacity. Everything is static and isolated in its own layer,
/// so the decoration costs one rasterisation, not a per-frame repaint.
class HeroSurface extends StatelessWidget {
  const HeroSurface({
    super.key,
    required this.child,
    this.tone = HeroTone.brand,
    this.padding = const EdgeInsets.all(24),
    this.primaryShape = MShape.cookie12,
    this.secondaryShape = MShape.clover4,
    this.onTap,
    this.tapHint,
  });

  final Widget child;
  final HeroTone tone;
  final EdgeInsetsGeometry padding;
  final MShape primaryShape;
  final MShape secondaryShape;

  /// Makes the whole surface a button (ripple clipped to its corners).
  final VoidCallback? onTap;

  /// What tapping does, read by screen readers ("mostrar pendentes").
  final String? tapHint;

  /// Content colour to use on a hero of [tone].
  static Color foreground(ColorScheme cs, [HeroTone tone = HeroTone.brand]) =>
      switch (tone) {
        HeroTone.brand => cs.isLight ? cs.onPrimary : cs.onPrimaryContainer,
        HeroTone.soft => cs.onSecondaryContainer,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = foreground(cs, tone);
    final (start, end) = switch (tone) {
      HeroTone.brand when cs.isLight => (
        _shift(cs.primary, hue: -6, lightness: 0.05),
        _shift(cs.primary, hue: 16, lightness: -0.1),
      ),
      HeroTone.brand => (
        _shift(cs.primaryContainer, hue: -6, lightness: 0.03),
        _shift(cs.primaryContainer, hue: 16, lightness: -0.06),
      ),
      HeroTone.soft => (
        cs.secondaryContainer,
        _shift(cs.secondaryContainer, hue: 14, lightness: -0.04),
      ),
    };
    const radius = BorderRadius.all(Radius.circular(AppShapes.extraLarge));

    return DecoratedBox(
      // Tinted ambient shadow: lifts the hero off the canvas in light mode.
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: cs.isLight && tone == HeroTone.brand
            ? [
                BoxShadow(
                  color: start.withValues(alpha: 0.28),
                  blurRadius: 28,
                  spreadRadius: -6,
                  offset: const Offset(0, 14),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: _Backdrop(
                  start: start,
                  end: end,
                  ink: fg,
                  primary: primaryShape,
                  secondary: secondaryShape,
                ),
              ),
            ),
            Padding(padding: padding, child: child),
            if (onTap != null)
              Positioned.fill(
                child: Semantics(
                  button: true,
                  hint: tapHint,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () {
                        context.haptic(HapticKind.selection);
                        onTap!();
                      },
                      splashColor: fg.withValues(alpha: 0.12),
                      highlightColor: fg.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Same colour family, nudged in hue/lightness: keeps the gradient on-brand
/// (no muddy midpoint from mixing unrelated roles).
Color _shift(Color c, {double hue = 0, double lightness = 0}) {
  final hsl = HSLColor.fromColor(c);
  return hsl
      .withHue((hsl.hue + hue) % 360)
      .withLightness((hsl.lightness + lightness).clamp(0.0, 1.0))
      .toColor();
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({
    required this.start,
    required this.end,
    required this.ink,
    required this.primary,
    required this.secondary,
  });

  final Color start, end, ink;
  final MShape primary, secondary;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [start, end],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Sheen.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.9, -1.1),
                  radius: 1.1,
                  colors: [
                    Colors.white.withValues(alpha: 0.14),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -64,
            top: -72,
            child: _Glyph(shape: primary, color: ink, size: 220, alpha: 0.09),
          ),
          Positioned(
            left: -40,
            bottom: -56,
            child: _Glyph(
              shape: secondary,
              color: ink,
              size: 132,
              alpha: 0.06,
              rotation: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({
    required this.shape,
    required this.color,
    required this.size,
    required this.alpha,
    this.rotation = 0.15,
  });

  final MShape shape;
  final Color color;
  final double size, alpha, rotation;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: color.withValues(alpha: alpha),
        shape: PolarShapeBorder(shape, rotation: rotation),
      ),
    ),
  );
}
