import 'package:app_ui/src/components/shapes.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Single choice among colors or shapes. Selection morphs the swatch into a
/// cookie and shows a check, so the state never depends on color alone.
class SwatchButton extends StatelessWidget {
  const SwatchButton({
    super.key,
    required this.color,
    required this.onColor,
    required this.selected,
    required this.onTap,
    required this.label,
    this.shape,
    this.caption,
    this.size = 48,
  });

  final Color color;

  /// Check and pressed-state color on top of [color].
  final Color onColor;
  final bool selected;
  final VoidCallback onTap;

  /// Accessible name, e.g. "Cor Azul".
  final String label;

  /// Fixed shape (shape pickers); the check is then omitted, since the
  /// selected shape is already shown filled.
  final MShape? shape;

  /// Visible name under the swatch.
  final String? caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    final spec = Motion.spatialFast(context);
    final swatch = ShapeButton(
      shape: shape ?? (selected ? MShape.cookie9 : MShape.circle),
      rotation: selected && shape == null ? 0.1 : 0,
      color: color,
      size: size,
      hitSize: size,
      stateLayerColor: onColor,
      onTap: onTap,
      child: shape != null
          ? null
          : AnimatedScale(
              scale: selected ? 1 : 0,
              duration: spec.duration,
              curve: spec.curve,
              child: Icon(Icons.check_rounded, color: onColor),
            ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: caption == null
          ? swatch
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SizedBox(
                width: size + 8,
                child: Column(
                  children: [
                    swatch,
                    const SizedBox(height: 6),
                    Text(
                      caption!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
