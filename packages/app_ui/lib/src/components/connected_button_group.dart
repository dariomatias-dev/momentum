import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class ButtonGroupItem<T> {
  const ButtonGroupItem({
    required this.value,
    required this.label,
    this.icon,
    this.tooltip,
  });

  final T value;
  final String label;
  final Widget? icon;
  final String? tooltip;
}

/// M3 Expressive *connected button group* (single select).
///
/// Segments share small inner corners; the selected segment becomes fully
/// rounded, and the pressed segment briefly widens while its neighbours
/// yield space. Flutter has no native widget for this yet, so it's custom –
/// semantics mirror a radio group.
class ConnectedButtonGroup<T> extends StatefulWidget {
  const ConnectedButtonGroup({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.height = 52,
    this.selectedColor,
    this.onSelectedColor,
  });

  final List<ButtonGroupItem<T>> items;
  final T selected;

  /// Null disables the whole group (Material disabled opacity).
  final ValueChanged<T>? onChanged;
  final double height;
  final Color? selectedColor;
  final Color? onSelectedColor;

  @override
  State<ConnectedButtonGroup<T>> createState() =>
      _ConnectedButtonGroupState<T>();
}

class _ConnectedButtonGroupState<T> extends State<ConnectedButtonGroup<T>> {
  int? _pressed;
  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    final n = widget.items.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - _gap * (n - 1);
        final base = available / n;
        double widthOf(int i) {
          if (_pressed == null || n == 1) return base;
          const grow = 0.14;
          if (i == _pressed) return base * (1 + grow);
          return base - base * grow / (n - 1);
        }

        final group = Semantics(
          container: true,
          child: Row(
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0) const SizedBox(width: _gap),
                _Segment<T>(
                  item: widget.items[i],
                  selected: widget.items[i].value == widget.selected,
                  pressed: _pressed == i,
                  first: i == 0,
                  last: i == n - 1,
                  width: widthOf(i),
                  height: widget.height,
                  selectedColor: widget.selectedColor,
                  onSelectedColor: widget.onSelectedColor,
                  onPressChanged: widget.onChanged == null
                      ? null
                      : (down) => setState(() => _pressed = down ? i : null),
                  onSelected: widget.onChanged,
                ),
              ],
            ],
          ),
        );
        return widget.onChanged == null
            ? Opacity(opacity: 0.38, child: group)
            : group;
      },
    );
  }
}

/// One button of a [ConnectedButtonGroup]. Selected and outer edges are
/// fully round; inner edges tighten while pressed.
class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.item,
    required this.selected,
    required this.pressed,
    required this.first,
    required this.last,
    required this.width,
    required this.height,
    required this.selectedColor,
    required this.onSelectedColor,
    required this.onPressChanged,
    required this.onSelected,
  });

  final ButtonGroupItem<T> item;
  final bool selected, pressed, first, last;
  final double width, height;
  final Color? selectedColor, onSelectedColor;
  final ValueChanged<bool>? onPressChanged;

  /// Null disables the segment.
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final spatial = Motion.spatialFast(context);
    final effects = Motion.effects(context);
    final full = height / 2;
    final enabled = onSelected != null;

    Radius corner(bool outer) => Radius.circular(
      selected || outer ? full : (pressed ? AppShapes.small : AppShapes.inner),
    );
    final radius = BorderRadius.horizontal(
      left: corner(first),
      right: corner(last),
    );

    final bg = selected
        ? (selectedColor ?? cs.primary)
        : cs.surfaceContainerHighest;
    final fg = selected
        ? (onSelectedColor ?? cs.onPrimary)
        : cs.onSurfaceVariant;

    Widget content = AnimatedDefaultTextStyle(
      duration: effects.duration,
      curve: effects.curve,
      style: text.labelLarge!.copyWith(color: fg),
      child: IconTheme.merge(
        data: IconThemeData(color: fg, size: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.icon != null) ...[
              item.icon!,
              if (item.label.isNotEmpty) const SizedBox(width: 6),
            ],
            if (item.label.isNotEmpty)
              Flexible(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                ),
              ),
          ],
        ),
      ),
    );
    if (item.tooltip != null) {
      content = Tooltip(message: item.tooltip!, child: content);
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      enabled: enabled,
      label: item.tooltip == null
          ? item.label
          : '${item.label}, ${item.tooltip}',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: spatial.duration,
        curve: spatial.curve,
        width: width,
        height: height,
        // Ink is clipped by this container's *animating* outline, so the
        // press feedback always matches the segment's current shape/width.
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: bg, borderRadius: radius),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTapDown: enabled ? (_) => onPressChanged?.call(true) : null,
            onTapCancel: () => onPressChanged?.call(false),
            onTap: enabled
                ? () {
                    onPressChanged?.call(false);
                    if (!selected) {
                      context.haptic(HapticKind.selection);
                      onSelected!(item.value);
                    }
                  }
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
