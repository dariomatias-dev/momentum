import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum HapticKind { selection, light, medium, heavy }

/// Turns haptic feedback on or off for the subtree (user preference).
class HapticScope extends InheritedWidget {
  const HapticScope({super.key, required this.enabled, required super.child});

  final bool enabled;

  @override
  bool updateShouldNotify(HapticScope old) => enabled != old.enabled;
}

extension HapticContext on BuildContext {
  /// Haptic feedback, silent when the nearest [HapticScope] disables it.
  void haptic([HapticKind kind = HapticKind.light]) {
    final scope = getInheritedWidgetOfExactType<HapticScope>();
    if (!(scope?.enabled ?? true)) return;
    switch (kind) {
      case HapticKind.selection:
        HapticFeedback.selectionClick();
      case HapticKind.light:
        HapticFeedback.lightImpact();
      case HapticKind.medium:
        HapticFeedback.mediumImpact();
      case HapticKind.heavy:
        HapticFeedback.heavyImpact();
    }
  }
}
