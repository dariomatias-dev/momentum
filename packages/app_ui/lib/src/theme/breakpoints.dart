import 'package:flutter/widgets.dart';

/// Material 3 window size classes.
enum WindowClass {
  /// Phones in portrait (< 600).
  compact,

  /// Small tablets, foldables, phones in landscape (600–839).
  medium,

  /// Tablets in landscape, desktops (>= 840).
  expanded;

  static WindowClass of(double width) => width >= Breakpoints.expanded
      ? expanded
      : width >= Breakpoints.medium
      ? medium
      : compact;

  bool get isCompact => this == compact;
}

abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  /// Comfortable reading width for a single column of content.
  static const double readable = 720;

  /// Widest a multi-column page grows before centering.
  static const double page = 1200;

  /// Width at which a page splits its content into two columns.
  static const double twoColumns = 880;
}

extension WindowClassContext on BuildContext {
  /// Size class of the whole window.
  WindowClass get windowClass => WindowClass.of(MediaQuery.sizeOf(this).width);
}

/// Centers [child] and caps its width, e.g. for full-screen routes that
/// would otherwise stretch edge to edge on tablets.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.readable,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
