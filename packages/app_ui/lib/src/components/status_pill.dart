import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

enum PillSize {
  /// Inline metadata inside list rows (priority tags, counters).
  small,

  /// Standalone status on cards and heroes.
  medium,
}

/// Compact capsule that reports a status or a count (streak, progress,
/// priority), shaped like a Material 3 badge: always a full pill. It is not
/// interactive: use a chip (8 dp corners) when the user can act on it.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    this.label,
    this.child,
    this.icon,
    required this.foreground,
    this.background,
    this.size = PillSize.medium,
    this.emphasized = false,
    this.semanticsLabel,
  }) : assert(label != null || child != null);

  final String? label;

  /// Replaces [label], e.g. with an animated number.
  final Widget? child;
  final IconData? icon;
  final Color foreground;

  /// Defaults to a light tint of [foreground].
  final Color? background;
  final PillSize size;

  /// Heavier label, for numbers that carry the meaning.
  final bool emphasized;

  /// Replaces the visual content for screen readers.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final small = size == PillSize.small;
    final base = small ? text.labelSmall! : text.labelLarge!;
    final style = base.copyWith(
      color: foreground,
      fontWeight: emphasized || small ? FontWeight.w800 : null,
    );
    final content = DefaultTextStyle.merge(
      style: style,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      child: child ?? Text(label!),
    );
    Widget pill = Container(
      padding: small
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
          : EdgeInsets.fromLTRB(icon == null ? 12 : 10, 6, 12, 6),
      decoration: BoxDecoration(
        color: background ?? foreground.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppShapes.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: small ? 14 : 18, color: foreground),
            SizedBox(width: small ? 2 : 6),
          ],
          Flexible(child: content),
        ],
      ),
    );
    if (semanticsLabel != null) {
      pill = Semantics(
        label: semanticsLabel,
        excludeSemantics: true,
        child: pill,
      );
    }
    return pill;
  }
}

/// Icon followed by text: inline metadata ([dense]) or a one-line insight
/// that wraps to the available width.
class IconLabel extends StatelessWidget {
  const IconLabel({
    super.key,
    required this.icon,
    required this.text,
    this.color,
    this.style,
    this.dense = false,
  });

  final IconData icon;
  final String text;

  /// Icon color; defaults to primary (insight) or the text color (dense).
  final Color? color;
  final TextStyle? style;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (dense) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color ?? style?.color),
          const SizedBox(width: 4),
          Text(text, style: style),
        ],
      );
    }
    return Row(
      children: [
        Icon(icon, color: color ?? theme.colorScheme.primary, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style ?? theme.textTheme.bodyMedium)),
      ],
    );
  }
}
