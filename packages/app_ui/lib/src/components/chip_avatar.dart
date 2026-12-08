import 'package:material_ui/material_ui.dart';

/// Chip leading icon that switches to the on-primary colour when its chip
/// is selected (chip icon themes are not state-aware).
class ChipAvatar extends StatelessWidget {
  const ChipAvatar(this.icon, {super.key, required this.selected});

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    color: selected ? Theme.of(context).colorScheme.onPrimary : null,
  );
}
