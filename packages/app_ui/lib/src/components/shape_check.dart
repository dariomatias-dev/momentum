import 'package:app_ui/src/components/shapes.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Checkbox whose outline shape encodes priority. Checking it morphs the
/// shape into a filled cookie with a springy check mark.
class ShapeCheck extends StatelessWidget {
  const ShapeCheck({
    super.key,
    required this.checked,
    required this.shape,
    required this.color,
    required this.onChanged,
    this.size = 28,
    this.semanticLabel,
  });

  final bool checked;
  final MShape shape;
  final Color color;
  final ValueChanged<bool> onChanged;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spatial = Motion.spatialFast(context);
    return ShapeButton(
      shape: checked ? MShape.cookie9 : shape,
      rotation: checked ? 0.1 : 0,
      color: checked ? cs.primary : color.withValues(alpha: 0.12),
      side: checked ? BorderSide.none : BorderSide(color: color, width: 2.2),
      size: size,
      pressedScale: 0.86,
      stateLayerColor: checked ? cs.onPrimary : color,
      semanticLabel: semanticLabel,
      checked: checked,
      onTap: () => onChanged(!checked),
      child: AnimatedScale(
        scale: checked ? 1 : 0,
        duration: spatial.duration,
        curve: spatial.curve,
        child: Icon(
          Icons.check_rounded,
          size: size * 0.66,
          color: cs.onPrimary,
        ),
      ),
    );
  }
}
