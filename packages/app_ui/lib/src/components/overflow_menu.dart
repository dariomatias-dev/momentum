import 'package:material_ui/material_ui.dart';

/// One entry of an [OverflowMenuButton].
class OverflowMenuItem {
  const OverflowMenuItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Shown in the error color; destructive actions live here rather than as
  /// loose app bar icons, away from accidental taps.
  final bool destructive;
}

/// "More options" button that opens a Material menu anchored to it.
class OverflowMenuButton extends StatelessWidget {
  const OverflowMenuButton({
    super.key,
    required this.items,
    this.tooltip = 'Mais opções',
  });

  final List<OverflowMenuItem> items;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MenuAnchor(
      alignmentOffset: const Offset(-120, 0),
      menuChildren: [
        for (final item in items)
          MenuItemButton(
            leadingIcon: Icon(
              item.icon,
              color: item.destructive ? cs.error : null,
            ),
            onPressed: item.onPressed,
            child: Text(
              item.label,
              style: item.destructive ? TextStyle(color: cs.error) : null,
            ),
          ),
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: tooltip,
        icon: const Icon(Icons.more_vert_rounded),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
