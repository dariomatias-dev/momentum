import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Momentum's expressive shape library.
///
/// Every shape is described as a radius function r(θ) sampled at a fixed
/// number of angles. Because all shapes share the same sampling, any two can
/// be morphed smoothly by interpolating their radii – which is what powers the
/// shape-morphing buttons, checkboxes, progress orbs and loading indicator.
///
/// The catalog is an original implementation inspired by the M3 Expressive
/// shape set (cookies, clovers, bursts…), not a port of the official library.
enum MShape {
  circle(_Spec(lobes: 0, amplitude: 0)),
  square(_Spec(lobes: 0, amplitude: 0, squareness: 4.2)),
  softSquare(_Spec(lobes: 0, amplitude: 0, squareness: 3)),
  triangle(_Spec(lobes: 3, amplitude: 0.16, sharpness: 0.9, rotation: -90)),
  pentagon(_Spec(lobes: 5, amplitude: 0.07, sharpness: 1.4, rotation: -90)),
  gem(_Spec(lobes: 6, amplitude: 0.06, sharpness: 1.6, rotation: -90)),
  cookie4(_Spec(lobes: 4, amplitude: 0.08, sharpness: 0.55, rotation: 45)),
  cookie6(_Spec(lobes: 6, amplitude: 0.07, sharpness: 0.55)),
  cookie9(_Spec(lobes: 9, amplitude: 0.055, sharpness: 0.6)),
  cookie12(_Spec(lobes: 12, amplitude: 0.045, sharpness: 0.6)),
  clover4(_Spec(lobes: 4, amplitude: 0.2, sharpness: 0.45, rotation: 45)),
  clover8(_Spec(lobes: 8, amplitude: 0.12, sharpness: 0.45)),
  flower(_Spec(lobes: 7, amplitude: 0.16, sharpness: 0.5, rotation: -90)),
  sunny(_Spec(lobes: 8, amplitude: 0.06, sharpness: 1.5)),
  burst(_Spec(lobes: 12, amplitude: 0.1, sharpness: 2.2)),
  puffy(_Spec(lobes: 10, amplitude: 0.04, sharpness: 0.35, squareness: 2.6));

  const MShape(this._spec);
  final _Spec _spec;

  /// Shapes that read well as a habit "avatar".
  static const avatarShapes = <MShape>[
    cookie9,
    clover4,
    sunny,
    flower,
    cookie4,
    gem,
    pentagon,
    softSquare,
    burst,
    clover8,
    puffy,
    circle,
  ];

  /// Shape cycle used by the loading indicator.
  static const loadingCycle = <MShape>[
    cookie9,
    pentagon,
    clover4,
    sunny,
    cookie4,
    flower,
    softSquare,
  ];

  List<double> get radii => _cache[this] ??= _spec.sample();
  static final Map<MShape, List<double>> _cache = {};

  /// Whether [radii] is one of the shared, sampled shape tables (identity).
  static bool isCanonical(List<double> radii) {
    for (final r in _cache.values) {
      if (identical(r, radii)) return true;
    }
    return false;
  }

  static MShape byName(String? name, {MShape fallback = MShape.cookie9}) =>
      MShape.values.firstWhere((s) => s.name == name, orElse: () => fallback);
}

const int kShapeSamples = 180;

class _Spec {
  const _Spec({
    required this.lobes,
    required this.amplitude,
    this.sharpness = 1,
    this.squareness = 2,
    this.rotation = 0,
  });

  final int lobes;
  final double amplitude;

  /// <1 → rounded lobes with pinched valleys (cookie), >1 → pointy (burst).
  final double sharpness;

  /// Super-ellipse exponent: 2 = circle, larger = squarer.
  final double squareness;
  final double rotation;

  List<double> sample() {
    final radii = List<double>.filled(kShapeSamples, 1);
    final rot = rotation * math.pi / 180;
    for (var i = 0; i < kShapeSamples; i++) {
      final theta = i / kShapeSamples * 2 * math.pi;
      final t = theta - rot;
      final c = math.cos(t).abs(), s = math.sin(t).abs();
      final p = squareness;
      final base = math.pow(math.pow(c, p) + math.pow(s, p), -1 / p).toDouble();
      var wave = 0.0;
      if (lobes > 0) {
        final u = (math.cos(lobes * t) + 1) / 2;
        wave = 2 * math.pow(u, sharpness).toDouble() - 1;
      }
      radii[i] = base * (1 + amplitude * wave);
    }
    // Normalise so the shape touches its bounding box (|x| or |y| == 1).
    var maxExtent = 0.0;
    for (var i = 0; i < kShapeSamples; i++) {
      final theta = i / kShapeSamples * 2 * math.pi;
      maxExtent = math.max(
        maxExtent,
        math.max(
          (radii[i] * math.cos(theta)).abs(),
          (radii[i] * math.sin(theta)).abs(),
        ),
      );
    }
    return [for (final r in radii) r / maxExtent];
  }
}

List<double> lerpRadii(List<double> a, List<double> b, double t) {
  if (identical(a, b) || t == 0) return a;
  if (t == 1) return b;
  return List<double>.generate(
    kShapeSamples,
    (i) => a[i] + (b[i] - a[i]) * t,
    growable: false,
  );
}

// Unit-circle tables: sampling a shape needs no trig per frame.
final List<double> _cos = List<double>.generate(
  kShapeSamples,
  (i) => math.cos(i / kShapeSamples * 2 * math.pi),
  growable: false,
);
final List<double> _sin = List<double>.generate(
  kShapeSamples,
  (i) => math.sin(i / kShapeSamples * 2 * math.pi),
  growable: false,
);

// Paths for canonical (non-morphing) shapes are reused across paints; a
// lerped radii list is a fresh object each frame and is never cached.
final Map<(Object, Rect, double), Path> _pathCache = {};
const _pathCacheMax = 128;

Path polarPath(Rect rect, List<double> radii, {double rotation = 0}) {
  final canonical = MShape.isCanonical(radii);
  final key = (radii, rect, rotation);
  if (canonical) {
    final hit = _pathCache[key];
    if (hit != null) return hit;
  }
  final path = Path();
  final cx = rect.center.dx, cy = rect.center.dy;
  final hw = rect.width / 2, hh = rect.height / 2;
  final cr = math.cos(rotation), sr = math.sin(rotation);
  for (var i = 0; i < kShapeSamples; i++) {
    // cos/sin(θ + rotation) via the angle-sum identities.
    final c = _cos[i] * cr - _sin[i] * sr;
    final s = _sin[i] * cr + _cos[i] * sr;
    final x = cx + hw * radii[i] * c;
    final y = cy + hh * radii[i] * s;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  if (canonical) {
    if (_pathCache.length >= _pathCacheMax) {
      _pathCache.remove(_pathCache.keys.first);
    }
    _pathCache[key] = path;
  }
  return path;
}

/// A [ShapeBorder] for [MShape]s that morphs when lerped – so [Material],
/// [AnimatedContainer] and [ShapeDecoration] animate between shapes for free.
class PolarShapeBorder extends OutlinedBorder {
  PolarShapeBorder(MShape shape, {this.rotation = 0, super.side})
    : radii = shape.radii;

  const PolarShapeBorder.raw(this.radii, {this.rotation = 0, super.side});

  final List<double> radii;

  /// Rotation in radians.
  final double rotation;

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      PolarShapeBorder.raw(radii, rotation: rotation, side: side ?? this.side);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      polarPath(rect.deflate(side.strokeInset), radii, rotation: rotation);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      polarPath(rect, radii, rotation: rotation);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    final inset = side.strokeInset - side.width / 2;
    final paint = side.toPaint()..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      polarPath(rect.deflate(inset), radii, rotation: rotation),
      paint,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      PolarShapeBorder.raw(radii, rotation: rotation, side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is PolarShapeBorder) return _lerp(a, this, t);
    if (a is CircleBorder) {
      return _lerp(PolarShapeBorder(MShape.circle, side: a.side), this, t);
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is PolarShapeBorder) return _lerp(this, b, t);
    if (b is CircleBorder) {
      return _lerp(this, PolarShapeBorder(MShape.circle, side: b.side), t);
    }
    return super.lerpTo(b, t);
  }

  static PolarShapeBorder _lerp(
    PolarShapeBorder a,
    PolarShapeBorder b,
    double t,
  ) => PolarShapeBorder.raw(
    lerpRadii(a.radii, b.radii, t),
    rotation: ui.lerpDouble(a.rotation, b.rotation, t)!,
    side: BorderSide.lerp(a.side, b.side, t.clamp(0, 1)),
  );

  @override
  bool operator ==(Object other) =>
      other is PolarShapeBorder &&
      identical(other.radii, radii) &&
      other.rotation == rotation &&
      other.side == side;

  @override
  int get hashCode => Object.hash(identityHashCode(radii), rotation, side);
}
