import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

class NavDestination {
  const NavDestination(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Material 3 navigation bar (80 dp, flat `surfaceContainer`, 64 x 32
/// indicator). The indicator follows the page [position], so it tracks
/// swipes 1:1 and stretches between destinations.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.position,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<NavDestination> destinations;

  /// Current page position (fractional during a swipe).
  final ValueListenable<double> position;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double height = 80;

  /// Vertical space the bar takes from the bottom edge of the screen.
  static double extent(BuildContext context) =>
      height + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return RepaintBoundary(
      child: ColoredBox(
        color: cs.surfaceContainer,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, c) {
                final slot = c.maxWidth / destinations.length;
                return ValueListenableBuilder<double>(
                  valueListenable: position,
                  builder: (context, pos, _) => Stack(
                    children: [
                      _Indicator(
                        pos: pos,
                        slot: slot,
                        color: cs.secondaryContainer,
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < destinations.length; i++)
                            Expanded(
                              child: _Item(
                                destination: destinations[i],
                                emphasis: (1 - (pos - i).abs()).clamp(0.0, 1.0),
                                selected: i == selectedIndex,
                                onTap: () => onSelected(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.pos,
    required this.slot,
    required this.color,
  });

  final double pos, slot;
  final Color color;

  static const double _w = 64, _h = 32, _top = 12;

  @override
  Widget build(BuildContext context) {
    final t = pos - pos.floorToDouble();
    final w = _w + math.sin(t * math.pi) * slot * 0.3;
    return Positioned(
      left: pos * slot + (slot - w) / 2,
      top: _top,
      width: w,
      height: _h,
      child: DecoratedBox(
        decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.emphasis,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final double emphasis;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final iconColor = Color.lerp(
      cs.onSurfaceVariant,
      cs.onSecondaryContainer,
      emphasis,
    )!;
    final labelColor = Color.lerp(cs.onSurfaceVariant, cs.onSurface, emphasis)!;

    final icon = Icon(
      emphasis >= 0.5 ? destination.selectedIcon : destination.icon,
      color: iconColor,
    );
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 12),
            // State layer lives on the indicator, as in Material 3.
            SizedBox(
              width: 64,
              height: 32,
              child: Material(
                type: MaterialType.transparency,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  overlayColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.pressed)
                        ? cs.onSecondaryContainer.withValues(alpha: 0.1)
                        : s.contains(WidgetState.hovered) ||
                              s.contains(WidgetState.focused)
                        ? cs.onSurface.withValues(alpha: 0.08)
                        : null,
                  ),
                  child: Center(child: icon),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium!.copyWith(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
