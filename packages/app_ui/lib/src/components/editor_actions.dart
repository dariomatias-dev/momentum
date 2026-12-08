import 'package:material_ui/material_ui.dart';

/// Bottom action bar shared by every editor sheet.
///
/// One height, one shape family and one type style for all actions: the
/// primary action fills the remaining width; an optional destructive action
/// sits on the leading side as a tonal error button of the same height.
class EditorActions extends StatelessWidget {
  const EditorActions({
    super.key,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    this.onDelete,
    this.deleteLabel = 'Excluir',
  });

  final String primaryLabel;
  final IconData primaryIcon;

  /// Null disables the primary action.
  final VoidCallback? onPrimary;
  final VoidCallback? onDelete;
  final String deleteLabel;

  static const height = 56.0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = Theme.of(context).textTheme.titleSmall;

    return Row(
      children: [
        if (onDelete != null) ...[
          FilledButton.tonalIcon(
            clipBehavior: Clip.antiAlias,
            onPressed: onDelete,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, height),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              backgroundColor: cs.errorContainer,
              foregroundColor: cs.onErrorContainer,
              textStyle: label,
            ),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(deleteLabel),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: FilledButton.icon(
            clipBehavior: Clip.antiAlias,
            onPressed: onPrimary,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, height),
              textStyle: label,
            ),
            icon: Icon(primaryIcon),
            label: Text(primaryLabel),
          ),
        ),
      ],
    );
  }
}
