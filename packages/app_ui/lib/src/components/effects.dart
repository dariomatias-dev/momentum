import 'dart:math' as math;

import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Plays a one-shot "burst" (expanding ring + radiating dots) around its child
/// whenever [active] flips from false to true. Paints outside the child's
/// bounds, so it never affects layout.
class BurstOnActivate extends StatefulWidget {
  const BurstOnActivate({
    super.key,
    required this.active,
    required this.color,
    required this.child,
    this.dots = 8,
    this.spread = 1.0,
  });

  final bool active;
  final Color color;
  final Widget child;
  final int dots;

  /// Relative reach of the burst (1.0 ≈ 70% beyond the child's radius).
  final double spread;

  @override
  State<BurstOnActivate> createState() => _BurstOnActivateState();
}

class _BurstOnActivateState extends State<BurstOnActivate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(BurstOnActivate old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !Motion.reduced(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => CustomPaint(
        foregroundPainter: _c.isAnimating
            ? _BurstPainter(
                t: _c.value,
                color: widget.color,
                dots: widget.dots,
                spread: widget.spread,
              )
            : null,
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.t,
    required this.color,
    required this.dots,
    required this.spread,
  });

  final double t;
  final Color color;
  final int dots;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ease = Curves.easeOutCubic.transform(t);
    final fade = 1 - Curves.easeIn.transform(t);

    // Ring
    canvas.drawCircle(
      c,
      r * (0.9 + 0.55 * spread * ease),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.5, r * 0.18 * (1 - ease))
        ..color = color.withValues(alpha: 0.5 * fade),
    );

    // Dots
    final dotPaint = Paint()..color = color.withValues(alpha: fade);
    for (var i = 0; i < dots; i++) {
      final a = i / dots * 2 * math.pi - math.pi / 2 + (i.isEven ? 0 : 0.2);
      final dist = r * (1.0 + 0.75 * spread * ease) * (i.isEven ? 1 : 0.85);
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * dist,
        r * 0.11 * (1 - ease * 0.7),
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// Confetti made of the app's own shapes. Plays once whenever [play] flips
/// from false to true (not on first build, so it never fires on launch).
class ShapeConfetti extends StatefulWidget {
  const ShapeConfetti({
    super.key,
    required this.play,
    required this.colors,
    required this.child,
    this.count = 36,
  });

  final bool play;
  final List<Color> colors;
  final Widget child;
  final int count;

  @override
  State<ShapeConfetti> createState() => _ShapeConfettiState();
}

class _Particle {
  _Particle(math.Random r, this.color)
    : shape = _shapes[r.nextInt(_shapes.length)],
      angle = -math.pi / 2 + (r.nextDouble() - 0.5) * math.pi * 1.1,
      speed = 0.55 + r.nextDouble() * 0.75,
      size = 6 + r.nextDouble() * 9,
      spin = (r.nextDouble() - 0.5) * 10,
      delay = r.nextDouble() * 0.12;

  static const _shapes = [
    MShape.cookie4,
    MShape.sunny,
    MShape.circle,
    MShape.clover4,
    MShape.triangle,
    MShape.softSquare,
  ];

  final MShape shape;
  final double angle, speed, size, spin, delay;
  final Color color;
}

class _ShapeConfettiState extends State<ShapeConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  List<_Particle> _particles = const [];

  @override
  void didUpdateWidget(ShapeConfetti old) {
    super.didUpdateWidget(old);
    if (widget.play && !old.play && !Motion.reduced(context)) {
      final r = math.Random();
      _particles = [
        for (var i = 0; i < widget.count; i++)
          _Particle(r, widget.colors[i % widget.colors.length]),
      ];
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => CustomPaint(
        foregroundPainter: _c.isAnimating
            ? _ConfettiPainter(_particles, _c.value)
            : null,
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);

  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.75);
    final reach = size.longestSide * 0.9;
    final paint = Paint();
    for (final p in particles) {
      final lt = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (lt <= 0) continue;
      // Ballistic path with drag and gravity, in seconds-ish units.
      final v = p.speed * reach;
      final dx = math.cos(p.angle) * v * lt;
      final dy = math.sin(p.angle) * v * lt + 0.9 * reach * lt * lt;
      final pos = origin + Offset(dx, dy);
      final alpha = lt < 0.7 ? 1.0 : 1 - (lt - 0.7) / 0.3;
      paint.color = p.color.withValues(alpha: alpha.clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(pos.dx, pos.dy)
        ..rotate(p.spin * lt);
      final s = p.size;
      canvas.drawPath(
        polarPath(
          Rect.fromCenter(center: Offset.zero, width: s, height: s),
          p.shape.radii,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Text whose strikethrough is *drawn* left-to-right (and erased in reverse),
/// line by line, instead of popping in.
class StrikeText extends StatelessWidget {
  const StrikeText(
    this.text, {
    super.key,
    required this.style,
    required this.struck,
    required this.lineColor,
    this.maxLines = 2,
  });

  final String text;
  final TextStyle style;
  final bool struck;
  final Color lineColor;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final spec = Motion.effectsSlow(context);
    final dir = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: struck ? 1 : 0),
      duration: spec.duration * 1.4,
      curve: Curves.easeInOutCubic,
      builder: (context, t, child) => CustomPaint(
        foregroundPainter: t == 0
            ? null
            : _StrikePainter(
                text: text,
                style: style,
                maxLines: maxLines,
                t: t,
                color: lineColor,
                direction: dir,
                scaler: scaler,
              ),
        child: child,
      ),
      child: AnimatedDefaultTextStyle(
        duration: spec.duration,
        curve: spec.curve,
        style: style,
        child: Text(text, maxLines: maxLines, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

class _StrikePainter extends CustomPainter {
  _StrikePainter({
    required this.text,
    required this.style,
    required this.maxLines,
    required this.t,
    required this.color,
    required this.direction,
    required this.scaler,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final double t;
  final Color color;
  final TextDirection direction;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      maxLines: maxLines,
      ellipsis: '…',
      textScaler: scaler,
    )..layout(maxWidth: size.width);
    final lines = tp.computeLineMetrics();
    final total = lines.fold<double>(0, (s, l) => s + l.width);
    var remaining = total * t;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final l in lines) {
      if (remaining <= 0) break;
      final w = math.min(remaining, l.width);
      final y = l.baseline - l.ascent * 0.32;
      final x0 = direction == TextDirection.ltr ? l.left : l.left + l.width;
      final x1 = direction == TextDirection.ltr ? x0 + w : x0 - w;
      canvas.drawLine(Offset(x0, y), Offset(x1, y), paint);
      remaining -= w;
    }
    tp.dispose();
  }

  @override
  bool shouldRepaint(_StrikePainter old) =>
      old.t != t || old.text != text || old.color != color;
}

/// Scales its child in with a bouncy spring when first built – used for the
/// selected navigation icon so selection feels physical.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.from = 0.6});

  final Widget child;
  final double from;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: MotionTokens.spatialFast.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else if (_c.value == 0 && !_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.scale(
        scale:
            widget.from +
            (1 - widget.from) * MotionTokens.spatialFast.transform(_c.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Swaps a number/label with a vertical slide + fade when it changes.
class RollingText extends StatelessWidget {
  const RollingText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final spec = Motion.spatial(context);
    return AnimatedSwitcher(
      duration: spec.duration,
      switchInCurve: spec.curve,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, a) {
        final incoming = child.key == ValueKey(text);
        return ClipRect(
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, incoming ? 0.6 : -0.6),
              end: Offset.zero,
            ).animate(a),
            child: FadeTransition(opacity: a, child: child),
          ),
        );
      },
      child: Text(text, key: ValueKey(text), style: style),
    );
  }
}
