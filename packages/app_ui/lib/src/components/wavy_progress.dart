import 'dart:math' as math;

import 'package:app_ui/src/motion/motion.dart';
import 'package:material_ui/material_ui.dart';

/// Shared "crawling wave" phase for wavy indicators.
mixin _WavePhase<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  /// Current progress; the wave only crawls while there is a partial
  /// active track to show (no idle 60 fps ticking at 0 % or 100 %).
  double get waveValue;

  void syncPhase() {
    final v = waveValue;
    final active = !Motion.reduced(context) && v > 0 && v < 1;
    if (!active) {
      if (phase.isAnimating) phase.stop();
    } else if (!phase.isAnimating) {
      phase.repeat();
    }
  }

  @override
  void dispose() {
    phase.dispose();
    super.dispose();
  }
}

/// Circular progress with an expressive wavy active track, a gap, and a
/// flat inactive track. Value changes animate with a spring.
class WavyCircularProgress extends StatefulWidget {
  const WavyCircularProgress({
    super.key,
    required this.value,
    this.size = 200,
    this.strokeWidth = 10,
    this.color,
    this.trackColor,
    this.waves = 12,
    this.amplitude = 4,
    this.child,
    this.semanticsLabel,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final int waves;
  final double amplitude;
  final Widget? child;
  final String? semanticsLabel;

  @override
  State<WavyCircularProgress> createState() => _WavyCircularProgressState();
}

class _WavyCircularProgressState extends State<WavyCircularProgress>
    with SingleTickerProviderStateMixin, _WavePhase {
  @override
  double get waveValue => widget.value;

  @override
  Widget build(BuildContext context) {
    syncPhase();
    final cs = Theme.of(context).colorScheme;
    final spec = Motion.spatialSlow(context);
    return Semantics(
      label: widget.semanticsLabel,
      value: '${(widget.value * 100).round()}%',
      child: SizedBox.square(
        dimension: widget.size,
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.value.clamp(0, 1)),
            duration: spec.duration,
            curve: spec.curve,
            builder: (context, v, child) => AnimatedBuilder(
              animation: phase,
              builder: (context, child) => CustomPaint(
                painter: _CircularWavePainter(
                  value: v,
                  phase: phase.value,
                  color: widget.color ?? cs.primary,
                  track: widget.trackColor ?? cs.secondaryContainer,
                  stroke: widget.strokeWidth,
                  waves: widget.waves,
                  amplitude: widget.amplitude,
                ),
                child: child,
              ),
              child: child,
            ),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}

class _CircularWavePainter extends CustomPainter {
  _CircularWavePainter({
    required this.value,
    required this.phase,
    required this.color,
    required this.track,
    required this.stroke,
    required this.waves,
    required this.amplitude,
  });

  final double value, phase, stroke, amplitude;
  final Color color, track;
  final int waves;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - stroke / 2 - amplitude;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final v = value.clamp(0.0, 1.0);
    // Gap between active and inactive track, in radians.
    final gap = (stroke * 1.6) / r;
    const start = -math.pi / 2;
    final sweep = 2 * math.pi * v;

    if (v < 1) {
      final trackStart = start + sweep + (v > 0 ? gap : 0);
      final trackSweep = 2 * math.pi - sweep - (v > 0 ? 2 * gap : 0);
      if (trackSweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r),
          trackStart,
          trackSweep,
          false,
          paint..color = track,
        );
      }
    }
    if (v <= 0) return;

    final path = Path();
    final steps = math.max(8, (sweep * r / 2).ceil());
    // Fade amplitude in at the ends so the cap stays round.
    for (var i = 0; i <= steps; i++) {
      final a = start + sweep * i / steps;
      // Taper the wave at both ends and on short arcs so the cap stays
      // attached to the track.
      final edge =
          math.min(1.0, math.min(i, steps - i) / (steps * 0.15 + 1)) *
          math.min(1.0, sweep / math.pi);
      final rr =
          r +
          amplitude *
              edge *
              math.sin(waves * (a - start) + phase * 2 * math.pi);
      final p = c + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint..color = color);
  }

  @override
  bool shouldRepaint(_CircularWavePainter old) =>
      old.value != value ||
      old.phase != phase ||
      old.color != color ||
      old.track != track;
}

/// Linear wavy progress (M3 Expressive style) with spring-animated value.
class WavyLinearProgress extends StatefulWidget {
  const WavyLinearProgress({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.height = 14,
    this.strokeWidth = 5,
    this.wavelength = 26,
    this.semanticsLabel,
  });

  final double value;
  final Color? color;
  final Color? trackColor;
  final double height;
  final double strokeWidth;
  final double wavelength;
  final String? semanticsLabel;

  @override
  State<WavyLinearProgress> createState() => _WavyLinearProgressState();
}

class _WavyLinearProgressState extends State<WavyLinearProgress>
    with SingleTickerProviderStateMixin, _WavePhase {
  @override
  double get waveValue => widget.value;

  @override
  Widget build(BuildContext context) {
    syncPhase();
    final cs = Theme.of(context).colorScheme;
    final spec = Motion.spatialSlow(context);
    return Semantics(
      label: widget.semanticsLabel,
      value: '${(widget.value * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: widget.value.clamp(0, 1)),
            duration: spec.duration,
            curve: spec.curve,
            builder: (context, v, _) => AnimatedBuilder(
              animation: phase,
              builder: (context, _) => CustomPaint(
                painter: _LinearWavePainter(
                  value: v,
                  phase: phase.value,
                  color: widget.color ?? cs.primary,
                  track: widget.trackColor ?? cs.secondaryContainer,
                  stroke: widget.strokeWidth,
                  wavelength: widget.wavelength,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinearWavePainter extends CustomPainter {
  _LinearWavePainter({
    required this.value,
    required this.phase,
    required this.color,
    required this.track,
    required this.stroke,
    required this.wavelength,
  });

  final double value, phase, stroke, wavelength;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final v = value.clamp(0.0, 1.0);
    final cy = size.height / 2;
    final amp = (size.height - stroke) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final left = stroke / 2, right = size.width - stroke / 2;
    final end = left + (right - left) * v;
    final gap = stroke * 1.5;

    // Inactive track + stop indicator.
    if (v < 1) {
      final trackStart = v > 0 ? end + gap : left;
      if (trackStart < right) {
        canvas.drawLine(
          Offset(trackStart, cy),
          Offset(right, cy),
          paint..color = track,
        );
      }
      canvas.drawCircle(
        Offset(right, cy),
        stroke / 2.6,
        Paint()..color = color,
      );
    }
    if (v <= 0) return;

    final path = Path()..moveTo(left, cy);
    for (var x = left; x <= end; x += 1.5) {
      final edge = math.min(1.0, math.min(x - left, end - x) / 10);
      final y =
          cy + amp * edge * math.sin((x / wavelength - phase) * 2 * math.pi);
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint..color = color);
  }

  @override
  bool shouldRepaint(_LinearWavePainter old) =>
      old.value != value ||
      old.phase != phase ||
      old.color != color ||
      old.track != track;
}
