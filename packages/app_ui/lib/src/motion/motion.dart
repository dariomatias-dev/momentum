import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// A [Curve] driven by a damped spring simulation.
///
/// Flutter's Material library does not (yet) expose the M3 Expressive motion
/// scheme, so Momentum defines its own spring tokens. The stiffness / damping
/// pairs below are app tokens *inspired by* the expressive motion scheme, not
/// official Material values.
class SpringCurve extends Curve {
  SpringCurve({required double stiffness, required double dampingRatio})
    : _spring = SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: stiffness,
        ratio: dampingRatio,
      ),
      settleSeconds = _settleTime(stiffness, dampingRatio);

  final SpringDescription _spring;

  /// Time (seconds) the spring takes to settle within 0.5% of its target.
  final double settleSeconds;

  late final SpringSimulation _sim = SpringSimulation(_spring, 0, 1, 0);

  Duration get duration =>
      Duration(microseconds: (settleSeconds * 1e6).round());

  static double _settleTime(double stiffness, double ratio) {
    final omega = math.sqrt(stiffness);
    // -ln(0.005) ≈ 5.3. Critically damped springs need a little extra time.
    final decay = ratio >= 1 ? omega * 0.75 : ratio * omega;
    // Settle to 0.5%: the tail beyond that is invisible but kept frames
    // ticking and made chained animations feel late.
    return (5.3 / decay).clamp(0.12, 1.0);
  }

  @override
  double transformInternal(double t) => _sim.x(t * settleSeconds);
}

/// A spring paired with its natural duration, ready for implicit animations.
@immutable
class SpringSpec {
  const SpringSpec(this.curve, this.duration);

  final Curve curve;
  final Duration duration;

  static const instant = SpringSpec(Curves.linear, Duration.zero);
}

/// Motion tokens. *Spatial* springs may overshoot (position, size, shape),
/// *effects* springs never do (color, opacity).
abstract final class MotionTokens {
  // Tuned for a calm, premium feel: a hint of overshoot on spatial moves
  // (damping 0.78–0.85) instead of a visible wobble.
  static final SpringCurve spatialFast = SpringCurve(
    stiffness: 900,
    dampingRatio: 0.78,
  );
  static final SpringCurve spatialDefault = SpringCurve(
    stiffness: 420,
    dampingRatio: 0.84,
  );
  static final SpringCurve spatialSlow = SpringCurve(
    stiffness: 220,
    dampingRatio: 0.88,
  );
  static final SpringCurve effectsFast = SpringCurve(
    stiffness: 3800,
    dampingRatio: 1,
  );
  static final SpringCurve effectsDefault = SpringCurve(
    stiffness: 1600,
    dampingRatio: 1,
  );
  static final SpringCurve effectsSlow = SpringCurve(
    stiffness: 800,
    dampingRatio: 1,
  );
}

/// Exposes motion preferences (system "remove animations" + in-app toggle).
class MotionScope extends InheritedWidget {
  const MotionScope({
    super.key,
    required this.reduceMotion,
    required super.child,
  });

  final bool reduceMotion;

  static bool reducedOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    return (scope?.reduceMotion ?? false) ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
  }

  @override
  bool updateShouldNotify(MotionScope oldWidget) =>
      reduceMotion != oldWidget.reduceMotion;
}

/// Convenience accessors that collapse to instant changes under reduced motion.
abstract final class Motion {
  static SpringSpec _spec(BuildContext context, SpringCurve curve) =>
      MotionScope.reducedOf(context)
      ? SpringSpec.instant
      : SpringSpec(curve, curve.duration);

  static SpringSpec spatialFast(BuildContext c) =>
      _spec(c, MotionTokens.spatialFast);
  static SpringSpec spatial(BuildContext c) =>
      _spec(c, MotionTokens.spatialDefault);
  static SpringSpec spatialSlow(BuildContext c) =>
      _spec(c, MotionTokens.spatialSlow);
  static SpringSpec effectsFast(BuildContext c) =>
      _spec(c, MotionTokens.effectsFast);
  static SpringSpec effects(BuildContext c) =>
      _spec(c, MotionTokens.effectsDefault);
  static SpringSpec effectsSlow(BuildContext c) =>
      _spec(c, MotionTokens.effectsSlow);

  static bool reduced(BuildContext c) => MotionScope.reducedOf(c);
}
