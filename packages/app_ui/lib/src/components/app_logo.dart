import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:material_ui/material_ui.dart';

/// The app mark (launcher icon) drawn in Flutter. [progress] draws the check
/// stroke from 0 to 1.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.progress = 1, this.color});

  final double size;
  final double progress;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Momentum',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: color ?? cs.primary,
            shape: PolarShapeBorder(MShape.cookie9),
          ),
          child: CustomPaint(painter: _CheckPainter(progress, cs.onPrimary)),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final s = size.width;
    Offset p(double x, double y) =>
        Offset((x - 28) / 53 * s, (y - 28) / 53 * s);
    final path = Path()
      ..moveTo(p(43, 55).dx, p(43, 55).dy)
      ..lineTo(p(51, 63).dx, p(51, 63).dy)
      ..lineTo(p(66, 47).dx, p(66, 47).dy);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress || old.color != color;
}
