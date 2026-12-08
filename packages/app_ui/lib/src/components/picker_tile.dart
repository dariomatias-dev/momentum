import 'package:material_ui/material_ui.dart';

/// A row that opens a picker (date, time, repeat…). Shows the current value
/// on the trailing side and a chevron, so it reads as "opens something",
/// unlike a chip, which reads as "select this". When [onClear] is set and a
/// value is present, a clear button replaces the chevron.
class PickerTile extends StatelessWidget {
  const PickerTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.isSet = false,
    this.onClear,
    this.clearTooltip = 'Remover',
    this.subtitle,
  });

  final IconData icon;
  final String title;

  /// Current value, or a placeholder such as "Não repete".
  final String value;

  /// [value] is a real choice (highlighted) rather than a placeholder.
  final bool isSet;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final String clearTooltip;

  /// Shown under the title, e.g. why the row is disabled.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final enabled = onTap != null;
    final valueColor = !enabled
        ? cs.onSurface.withValues(alpha: 0.38)
        : isSet
        ? cs.primary
        : cs.onSurfaceVariant;
    return MergeSemantics(
      child: ListTile(
        enabled: enabled,
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelLarge!.copyWith(
                  color: valueColor,
                  fontWeight: isSet ? FontWeight.w700 : null,
                ),
              ),
            ),
            if (isSet && onClear != null && enabled)
              IconButton(
                tooltip: clearTooltip,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: onClear,
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: enabled
                      ? cs.onSurfaceVariant
                      : cs.onSurface.withValues(alpha: 0.38),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
