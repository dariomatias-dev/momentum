import 'dart:math' as math;

import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:material_ui/material_ui.dart';

/// A container whose shape, colour, size and rotation morph with springs.
class AnimatedShape extends StatelessWidget {
  const AnimatedShape({
    super.key,
    required this.shape,
    required this.color,
    this.size,
    this.rotation = 0,
    this.side = BorderSide.none,
    this.child,
    this.spatial = true,
  });

  final MShape shape;
  final Color color;
  final double? size;

  /// Rotation in turns (1.0 = 360°).
  final double rotation;
  final BorderSide side;
  final Widget? child;

  /// Use a bouncy spatial spring (true) or a calm effects spring.
  final bool spatial;

  @override
  Widget build(BuildContext context) {
    final spec = spatial ? Motion.spatial(context) : Motion.effects(context);
    return AnimatedContainer(
      duration: spec.duration,
      curve: spec.curve,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: color,
        shape: PolarShapeBorder(
          shape,
          rotation: rotation * 2 * math.pi,
          side: side,
        ),
      ),
      child: child,
    );
  }
}

/// A morphing shape that is its own button.
///
/// Press feedback (a state layer plus a slight squish) lives *inside* the
/// shape and is clipped by the shape's current, mid-animation outline, so
/// it always matches what is on screen, unlike an ink splash with its own
/// fixed radius or border. The touch target is at least [hitSize] square.
class ShapeButton extends StatefulWidget {
  const ShapeButton({
    super.key,
    required this.shape,
    required this.color,
    required this.size,
    required this.onTap,
    this.rotation = 0,
    this.side = BorderSide.none,
    this.child,
    this.stateLayerColor,
    this.hitSize = 48,
    this.pressedScale = 0.9,
    this.semanticLabel,
    this.selected,
    this.checked,
  });

  final MShape shape;
  final Color color;
  final double size;
  final VoidCallback onTap;

  /// Rotation in turns (1.0 = 360°).
  final double rotation;
  final BorderSide side;
  final Widget? child;

  /// Colour of the pressed overlay; defaults to the content colour.
  final Color? stateLayerColor;
  final double hitSize;
  final double pressedScale;
  final String? semanticLabel;
  final bool? selected;
  final bool? checked;

  @override
  State<ShapeButton> createState() => _ShapeButtonState();
}

class _ShapeButtonState extends State<ShapeButton> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final spatial = Motion.spatial(context);
    final fast = Motion.spatialFast(context);
    final layer =
        widget.stateLayerColor ?? Theme.of(context).colorScheme.onSurface;
    final hit = math.max(widget.size, widget.hitSize);

    return Semantics(
      button: true,
      selected: widget.selected,
      checked: widget.checked,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: SizedBox.square(
          dimension: hit,
          child: Center(
            child: AnimatedScale(
              scale: _pressed ? widget.pressedScale : 1,
              duration: fast.duration,
              curve: fast.curve,
              child: AnimatedContainer(
                duration: spatial.duration,
                curve: spatial.curve,
                width: widget.size,
                height: widget.size,
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                  color: widget.color,
                  shape: PolarShapeBorder(
                    widget.shape,
                    rotation: widget.rotation * 2 * math.pi,
                    side: widget.side,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: AnimatedOpacity(
                        opacity: _pressed ? 0.14 : 0,
                        // Appear instantly-ish, fade out gently.
                        duration: Duration(milliseconds: _pressed ? 60 : 220),
                        curve: Curves.easeOut,
                        child: ColoredBox(color: layer),
                      ),
                    ),
                    ?widget.child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Solid shape with no content: decorative blobs, priority glyphs, done
/// markers.
class ShapeBlob extends StatelessWidget {
  const ShapeBlob({
    super.key,
    required this.shape,
    required this.color,
    required this.size,
  });

  final MShape shape;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: PolarShapeBorder(shape)),
    ),
  );
}

/// Static shape with an icon – used for habit avatars and pickers.
class ShapeIcon extends StatelessWidget {
  const ShapeIcon({
    super.key,
    required this.shape,
    required this.color,
    required this.icon,
    required this.iconColor,
    this.size = 48,
    this.iconSize,
  });

  final MShape shape;
  final Color color;
  final IconData icon;
  final Color iconColor;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: color,
          shape: PolarShapeBorder(shape),
        ),
        child: Icon(icon, color: iconColor, size: iconSize ?? size * 0.46),
      ),
    );
  }
}

/// Continuously and slowly rotating shape (decorative). Static when motion is
/// reduced.
class SpinningShape extends StatefulWidget {
  const SpinningShape({
    super.key,
    required this.shape,
    required this.color,
    this.size = 200,
    this.period = const Duration(seconds: 24),
    this.child,
  });

  final MShape shape;
  final Color color;
  final double size;
  final Duration period;
  final Widget? child;

  @override
  State<SpinningShape> createState() => _SpinningShapeState();
}

class _SpinningShapeState extends State<SpinningShape>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Own layer: rotating it never repaints the surroundings, and the
        // shape itself is rasterised once and only transformed.
        RepaintBoundary(
          child: RotationTransition(
            turns: _c,
            child: RepaintBoundary(
              child: AnimatedShape(
                shape: widget.shape,
                color: widget.color,
                size: widget.size,
              ),
            ),
          ),
        ),
        ?widget.child,
      ],
    );
  }
}

/// Expressive loading indicator: a shape that morphs through the shape
/// catalog while rotating.
class MorphingLoadingIndicator extends StatefulWidget {
  const MorphingLoadingIndicator({super.key, this.size = 48, this.color});

  final double size;
  final Color? color;

  @override
  State<MorphingLoadingIndicator> createState() =>
      _MorphingLoadingIndicatorState();
}

class _MorphingLoadingIndicatorState extends State<MorphingLoadingIndicator>
    with SingleTickerProviderStateMixin {
  static const _stepMs = 650;
  final _shapes = MShape.loadingCycle;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _stepMs * _shapes.length),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    final reduced = Motion.reduced(context);
    return Semantics(
      label: 'Carregando',
      child: SizedBox.square(
        dimension: widget.size,
        child: reduced
            ? CustomPaint(
                painter: _ShapePainter(MShape.cookie9.radii, 0, color),
              )
            : AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final pos = _c.value * _shapes.length;
                  final i = pos.floor() % _shapes.length;
                  final local = MotionTokens.spatialFast.transform(
                    (pos - pos.floor()).clamp(0, 1),
                  );
                  final radii = lerpRadii(
                    _shapes[i].radii,
                    _shapes[(i + 1) % _shapes.length].radii,
                    local,
                  );
                  // Each step adds a quarter turn, eased by the same spring.
                  final rotation = (pos.floor() + local) * math.pi / 2;
                  return CustomPaint(
                    painter: _ShapePainter(radii, rotation, color),
                  );
                },
              ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.radii, this.rotation, this.color);

  final List<double> radii;
  final double rotation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      polarPath(Offset.zero & size, radii, rotation: rotation),
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.radii != radii || old.rotation != rotation || old.color != color;
}
