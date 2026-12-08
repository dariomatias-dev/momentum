import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:material_ui/material_ui.dart';

enum ToastTone { neutral, success, destructive }

/// Single entry point for transient feedback. Every toast has an icon,
/// concise copy and, for recoverable actions, an "Undo" – preferred over
/// confirmation dialogs because it doesn't interrupt the flow.
abstract final class AppToast {
  /// True while a toast is on screen; the shell lifts the FAB above it.
  static final visible = ValueNotifier<bool>(false);

  /// Wired into MaterialApp so toasts work from any context – including
  /// callbacks whose originating widget has already been disposed.
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();
  static final navigatorKey = GlobalKey<NavigatorState>();

  static void show(
    BuildContext context,
    String message, {
    IconData? icon,
    ToastTone tone = ToastTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final messenger = messengerKey.currentState;
    // The messenger sits above the app Theme, so resolve styling from a
    // context below it.
    final themeContext = context.mounted
        ? context
        : navigatorKey.currentContext;
    if (messenger == null || themeContext == null) return;
    final cs = Theme.of(themeContext).colorScheme;
    final text = Theme.of(themeContext).textTheme;
    final accent = switch (tone) {
      ToastTone.neutral => cs.inversePrimary,
      ToastTone.success => cs.inversePrimary,
      ToastTone.destructive => cs.errorContainer,
    };

    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        // Short for plain confirmations, a little longer when there is an
        // action to reach. `persist: false` matters: by default a SnackBar
        // with an action never auto-dismisses.
        duration:
            duration ??
            (actionLabel == null
                ? const Duration(milliseconds: 2500)
                : const Duration(seconds: 4)),
        persist: false,
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        content: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              if (icon != null) ...[
                SizedBox.square(
                  dimension: 32,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: accent.withValues(alpha: 0.22),
                      shape: PolarShapeBorder(MShape.cookie9),
                    ),
                    child: Icon(icon, size: 18, color: accent),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  message,
                  style: text.bodyMedium!.copyWith(color: cs.onInverseSurface),
                ),
              ),
            ],
          ),
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                onPressed: () {
                  // The originating widget may be gone (e.g. a dismissed
                  // row), so use the messenger's long-lived context.
                  final ctx = navigatorKey.currentContext;
                  if (ctx != null) ctx.haptic(HapticKind.selection);
                  onAction?.call();
                },
              ),
      ),
    );
    visible.value = true;
    controller.closed.then((_) {
      // Another toast may already have replaced this one.
      if (messenger.mounted) visible.value = false;
    });
  }

  /// Failure that needs no action from the user beyond reading it.
  static void error(BuildContext context, String message) => show(
    context,
    message,
    icon: Icons.error_outline_rounded,
    tone: ToastTone.destructive,
  );

  /// Toast for a recoverable removal.
  static void undoable(
    BuildContext context,
    String message,
    VoidCallback undo, {
    IconData icon = Icons.delete_outline_rounded,
  }) {
    show(
      context,
      message,
      icon: icon,
      tone: ToastTone.destructive,
      actionLabel: 'Desfazer',
      onAction: () {
        undo();
        final ctx = navigatorKey.currentContext;
        if (ctx != null) {
          show(ctx, 'Restaurado', icon: Icons.restore_rounded);
        }
      },
    );
  }
}
