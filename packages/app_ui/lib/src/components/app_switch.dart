import 'package:app_ui/src/components/shapes.dart';
import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Expressive switch: a small round thumb when off that slides and morphs
/// into a cookie with a check when on, over a track that fills with the
/// brand colour.
class AppSwitch extends StatefulWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  State<AppSwitch> createState() => _AppSwitchState();
}

class _AppSwitchState extends State<AppSwitch> {
  bool _pressed = false;

  void _press(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  void _toggle() {
    context.haptic(HapticKind.selection);
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = widget.value;
    final enabled = widget.onChanged != null;
    final spatial = Motion.spatial(context);
    final effects = Motion.effects(context);
    final fast = Motion.spatialFast(context);

    final thumb = _pressed ? 28.0 : (on ? 24.0 : 18.0);
    final trackColor = on ? cs.primary : cs.recessed;
    final thumbColor = on ? cs.onPrimary : cs.outline;

    return Semantics(
      toggled: on,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _press(true) : null,
        onTapUp: enabled ? (_) => _press(false) : null,
        onTapCancel: enabled ? () => _press(false) : null,
        onTap: enabled ? _toggle : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.38,
          child: SizedBox(
            width: 56,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: effects.duration,
                curve: effects.curve,
                width: 56,
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: ShapeDecoration(
                  color: trackColor,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: on ? trackColor : cs.outlineVariant,
                      width: 2,
                    ),
                  ),
                ),
                child: AnimatedAlign(
                  duration: spatial.duration,
                  curve: spatial.curve,
                  alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                  child: SizedBox.square(
                    dimension: 28,
                    child: Center(
                      child: AnimatedScale(
                        scale: _pressed ? 0.96 : 1,
                        duration: fast.duration,
                        curve: fast.curve,
                        child: AnimatedShape(
                          shape: on ? MShape.cookie9 : MShape.circle,
                          color: thumbColor,
                          size: thumb,
                          rotation: on ? 0.1 : 0,
                          child: AnimatedOpacity(
                            opacity: on ? 1 : 0,
                            duration: effects.duration,
                            curve: effects.curve,
                            child: Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: cs.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// List row with an [AppSwitch]; the whole row toggles.
class SwitchTile extends StatelessWidget {
  const SwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ListTile(
        leading: icon == null ? null : Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: AppSwitch(value: value, onChanged: onChanged),
        enabled: onChanged != null,
        onTap: onChanged == null
            ? null
            : () {
                context.haptic(HapticKind.selection);
                onChanged!(!value);
              },
      ),
    );
  }
}
