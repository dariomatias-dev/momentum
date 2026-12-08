import 'dart:math' as math;

import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:material_ui/material_ui.dart';

class FabMenuItem {
  const FabMenuItem({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// M3 Expressive *FAB menu*: the FAB morphs into a round close button and
/// fans out a stack of pill-shaped actions over a scrim.
///
/// Place it as the top layer of a [Stack] that covers the whole screen so the
/// scrim can dim everything behind it.
class FabMenu extends StatefulWidget {
  const FabMenu({
    super.key,
    required this.items,
    required this.visible,
    this.margin = const EdgeInsets.all(16),
    this.tooltip = 'Criar',
  });

  final List<FabMenuItem> items;
  final bool visible;
  final EdgeInsets margin;
  final String tooltip;

  @override
  State<FabMenu> createState() => _FabMenuState();
}

class _FabMenuState extends State<FabMenu> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: MotionTokens.spatialDefault.duration,
    reverseDuration: Durations.short4,
  );
  bool get _open => _c.status.isForwardOrCompleted;

  @override
  void didUpdateWidget(FabMenu old) {
    super.didUpdateWidget(old);
    if (!widget.visible && _open) _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _toggle() {
    context.haptic(HapticKind.medium);
    setState(() {
      if (_open) {
        _c.reverse();
      } else {
        Motion.reduced(context) ? _c.value = 1 : _c.forward();
      }
    });
  }

  void _close() {
    if (Motion.reduced(context)) {
      _c.value = 0;
    } else {
      _c.reverse();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spec = Motion.spatial(context);

    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Stack(
        children: [
          // Scrim
          // Always positioned: a non-positioned child would collapse the
          // Stack to its own size and hide the FAB.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => IgnorePointer(
                ignoring: _c.value == 0,
                child: GestureDetector(
                  onTap: _close,
                  child: ColoredBox(
                    color: cs.scrim.withValues(
                      alpha: 0.32 * _c.value.clamp(0, 1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: Motion.spatial(context).duration,
            curve: Motion.spatial(context).curve,
            right: widget.margin.right,
            bottom: widget.margin.bottom,
            child: AnimatedScale(
              scale: widget.visible ? 1 : 0,
              duration: spec.duration,
              curve: spec.curve,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < widget.items.length; i++)
                    _FabMenuEntry(
                      item: widget.items[i],
                      progress: _c,
                      order: widget.items.length - 1 - i,
                      onPressed: () {
                        _close();
                        widget.items[i].onPressed();
                      },
                    ),
                  const SizedBox(height: 8),
                  _FabToggle(
                    progress: _c,
                    tooltip: widget.tooltip,
                    onPressed: _toggle,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One labelled action of a [FabMenu]. Items closest to the FAB appear
/// first, staggered by [order].
class _FabMenuEntry extends StatefulWidget {
  const _FabMenuEntry({
    required this.item,
    required this.progress,
    required this.order,
    required this.onPressed,
  });

  final FabMenuItem item;
  final Animation<double> progress;
  final int order;
  final VoidCallback onPressed;

  @override
  State<_FabMenuEntry> createState() => _FabMenuEntryState();
}

class _FabMenuEntryState extends State<_FabMenuEntry> {
  late CurvedAnimation _anim = _curve();

  CurvedAnimation _curve() => CurvedAnimation(
    parent: widget.progress,
    curve: Interval(
      widget.order * 0.12,
      math.min(1, 0.55 + widget.order * 0.12),
    ),
  );

  @override
  void didUpdateWidget(_FabMenuEntry old) {
    super.didUpdateWidget(old);
    if (old.order != widget.order || old.progress != widget.progress) {
      _anim.dispose();
      _anim = _curve();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final item = widget.item;
    final anim = _anim;
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) {
        final v = anim.value;
        if (v == 0) return const SizedBox.shrink();
        final t = MotionTokens.spatialFast.transform(v);
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Opacity(
            opacity: v.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 24),
              child: Transform.scale(
                scale: 0.6 + 0.4 * t,
                alignment: Alignment.centerRight,
                child: child,
              ),
            ),
          ),
        );
      },
      child: Material(
        color: cs.primaryContainer,
        shape: const StadiumBorder(),
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 24, 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, color: cs.onPrimaryContainer),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: text.titleMedium!.copyWith(
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Main button of a [FabMenu]: rounds out and turns the plus into a close
/// icon as the menu opens.
class _FabToggle extends StatelessWidget {
  const _FabToggle({
    required this.progress,
    required this.tooltip,
    required this.onPressed,
  });

  final AnimationController progress;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final open = progress.status.isForwardOrCompleted;
        final t = MotionTokens.spatialFast.transform(progress.value);
        final radius = 20 + (28 - 20) * t;
        return Tooltip(
          message: open ? 'Fechar' : tooltip,
          child: Semantics(
            button: true,
            expanded: open,
            label: open ? 'Fechar menu' : tooltip,
            excludeSemantics: true,
            child: Material(
              color: Color.lerp(cs.primaryContainer, cs.primary, t),
              elevation: 3,
              // Shape is driven per frame by `progress`; no implicit lag, and the
              // ink is clipped by the live shape rather than a stale one.
              animationDuration: Duration.zero,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius),
              ),
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: 56 + 8 * (1 - t),
                  child: Transform.rotate(
                    angle: t * math.pi * 3 / 4,
                    child: Icon(
                      Icons.add_rounded,
                      size: 28,
                      color: Color.lerp(cs.onPrimaryContainer, cs.onPrimary, t),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
