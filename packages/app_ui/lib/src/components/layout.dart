import 'package:app_ui/src/components/motion_widgets.dart';
import 'package:app_ui/src/components/shapes.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// M3 Expressive grouped list: items are separated by small gaps, with large
/// outer corners on the group and small inner corners between items.
///
/// Children are diffed by key: new items grow + fade in, removed items
/// collapse + fade out, and neighbours' corners re-shape smoothly (Material
/// animates shape changes).
class SegmentedGroup extends StatefulWidget {
  const SegmentedGroup({
    super.key,
    required this.children,
    this.color,
    this.outer = AppShapes.largeIncreased,
    this.inner = AppShapes.inner,
    this.gap = 2,
  });

  final List<Widget> children;
  final Color? color;
  final double outer;
  final double inner;
  final double gap;

  static BorderRadius radiusFor(
    int index,
    int count, {
    double outer = AppShapes.largeIncreased,
    double inner = AppShapes.inner,
  }) {
    final top = Radius.circular(index == 0 ? outer : inner);
    final bottom = Radius.circular(index == count - 1 ? outer : inner);
    return BorderRadius.vertical(top: top, bottom: bottom);
  }

  @override
  State<SegmentedGroup> createState() => _SegmentedGroupState();
}

class _SegItem {
  _SegItem(this.key, this.child, this.controller)
    : size = CurvedAnimation(
        parent: controller,
        curve: Easing.emphasizedDecelerate,
        reverseCurve: Easing.emphasizedAccelerate,
      ),
      opacity = CurvedAnimation(
        parent: controller,
        curve: const Interval(0.2, 1),
      );

  final Key key;
  Widget child;
  final AnimationController controller;

  /// Curves built once per item, not per frame.
  final CurvedAnimation size, opacity;
  bool exiting = false;
  BorderRadius? lastRadius;

  void dispose() {
    size.dispose();
    opacity.dispose();
    controller.dispose();
  }
}

class _SegmentedGroupState extends State<SegmentedGroup>
    with TickerProviderStateMixin {
  final List<_SegItem> _items = [];

  Key _keyOf(Widget w, int i) => w.key ?? ValueKey<int>(i);

  Duration get _enterDuration => Motion.reduced(context)
      ? Duration.zero
      : MotionTokens.spatialDefault.duration;
  static const _exitDuration = Durations.medium1;

  AnimationController _controller({required bool visible}) =>
      AnimationController(
        vsync: this,
        duration: Durations.medium4,
        reverseDuration: _exitDuration,
        value: visible ? 1 : 0,
      );

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.children.length; i++) {
      final c = widget.children[i];
      _items.add(_SegItem(_keyOf(c, i), c, _controller(visible: true)));
    }
  }

  @override
  void didUpdateWidget(SegmentedGroup old) {
    super.didUpdateWidget(old);
    final reduced = Motion.reduced(context);
    final next = <Key, Widget>{
      for (var i = 0; i < widget.children.length; i++)
        _keyOf(widget.children[i], i): widget.children[i],
    };
    final previous = {for (final it in _items) it.key: it};

    final result = <_SegItem>[];
    for (final e in next.entries) {
      final existing = previous[e.key];
      if (existing != null) {
        existing.child = e.value;
        if (existing.exiting) {
          existing.exiting = false;
          existing.controller.forward();
        }
        result.add(existing);
      } else {
        final item = _SegItem(e.key, e.value, _controller(visible: reduced));
        if (!reduced) {
          item.controller.duration = _enterDuration;
          item.controller.forward();
        }
        result.add(item);
      }
    }
    // Keep removed items at their old position while they animate out.
    for (var i = 0; i < _items.length; i++) {
      final it = _items[i];
      if (next.containsKey(it.key)) continue;
      if (reduced) {
        it.dispose();
        continue;
      }
      if (!it.exiting) {
        it.exiting = true;
        it.controller.reverse().whenComplete(() {
          if (!mounted) return;
          setState(() {
            _items.remove(it);
            it.dispose();
          });
        });
      }
      result.insert(i.clamp(0, result.length), it);
    }
    _items
      ..clear()
      ..addAll(result);
  }

  @override
  void dispose() {
    for (final it in _items) {
      it.dispose();
    }
    super.dispose();
  }

  /// Exiting items keep the radius they had, so they don't reshape while
  /// they collapse.
  BorderRadius _radiusOf(_SegItem it, List<_SegItem> live) {
    final radius = it.exiting
        ? (it.lastRadius ?? BorderRadius.circular(widget.inner))
        : SegmentedGroup.radiusFor(
            live.indexOf(it),
            live.length,
            outer: widget.outer,
            inner: widget.inner,
          );
    return it.lastRadius = radius;
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.color ?? Theme.of(context).colorScheme.card;
    final live = _items.where((it) => !it.exiting).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, it) in _items.indexed)
          KeyedSubtree(
            key: it.key,
            child: _SegmentTile(
              item: it,
              radius: _radiusOf(it, live),
              color: bg,
              gap: i == 0 ? 0 : widget.gap,
            ),
          ),
      ],
    );
  }
}

/// One item of a [SegmentedGroup]: grows and fades in or out, with the
/// corner radius of its position in the group.
class _SegmentTile extends StatelessWidget {
  const _SegmentTile({
    required this.item,
    required this.radius,
    required this.color,
    required this.gap,
  });

  final _SegItem item;
  final BorderRadius radius;
  final Color color;
  final double gap;

  @override
  Widget build(BuildContext context) => SizeTransition(
    sizeFactor: item.size,
    alignment: Alignment.topCenter,
    child: FadeTransition(
      opacity: item.opacity,
      child: Padding(
        padding: EdgeInsets.only(top: gap),
        child: Material(
          color: color,
          clipBehavior: Clip.antiAlias,
          animationDuration: Durations.medium1,
          shape: RoundedRectangleBorder(borderRadius: radius),
          child: item.child,
        ),
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.trailing,
    this.color,
    this.padding = const EdgeInsets.fromLTRB(4, 28, 4, 12),
  });

  /// Tighter variant for sections inside sheets and editors.
  const SectionHeader.compact(
    this.title, {
    super.key,
    this.trailing,
    this.color,
  }) : padding = const EdgeInsets.fromLTRB(4, 24, 4, 12);

  final String title;
  final Widget? trailing;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: t.textTheme.titleMedium!.copyWith(
                  color: color ?? t.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Empty state with a composed shape illustration instead of stock art.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.shape = MShape.clover4,
    this.graphic,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final MShape shape;

  /// Replaces the spinning [shape] in the centre of the illustration.
  final Widget? graphic;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Entrance(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 168,
              height: 140,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 8,
                    child: ShapeBlob(
                      shape: MShape.cookie9,
                      color: cs.secondaryContainer,
                      size: 72,
                    ),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 0,
                    child: ShapeBlob(
                      shape: MShape.sunny,
                      color: cs.surfaceContainerHighest,
                      size: 56,
                    ),
                  ),
                  Align(
                    child:
                        graphic ??
                        SpinningShape(
                          shape: shape,
                          color: cs.primaryContainer,
                          size: 96,
                          child: Icon(
                            icon,
                            size: 40,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              style: text.bodyLarge!.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
