import 'package:material_ui/material_ui.dart';

/// Removes focus from the current text field.
void dismissKeyboard([PointerDownEvent? _]) =>
    FocusManager.instance.primaryFocus?.unfocus();

/// Unfocuses the active text field when the system keyboard closes (back
/// gesture, keyboard button), so no field stays focused without a keyboard.
class KeyboardFocusGuard extends StatefulWidget {
  const KeyboardFocusGuard({super.key, required this.child});

  final Widget child;

  @override
  State<KeyboardFocusGuard> createState() => _KeyboardFocusGuardState();
}

class _KeyboardFocusGuardState extends State<KeyboardFocusGuard>
    with WidgetsBindingObserver {
  double _inset = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
    if (view == null) return;
    final inset = view.viewInsets.bottom;
    if (inset == 0 && _inset > 0) {
      final focus = FocusManager.instance.primaryFocus;
      if (focus?.context?.findAncestorStateOfType<EditableTextState>() !=
          null) {
        focus!.unfocus();
      }
    }
    _inset = inset;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Focuses [node] once the enclosing route has finished its entrance, so the
/// keyboard doesn't open while a sheet or page is still animating in (on the
/// first open both compete for the same frames and the entrance is skipped).
void focusAfterEntrance(BuildContext context, FocusNode node) {
  final animation = ModalRoute.of(context)?.animation;
  void focus() {
    if (node.context != null) node.requestFocus();
  }

  if (animation == null || animation.isCompleted) {
    WidgetsBinding.instance.addPostFrameCallback((_) => focus());
    return;
  }
  void listener(AnimationStatus status) {
    if (status.isAnimating) return;
    animation.removeStatusListener(listener);
    if (status.isCompleted) focus();
  }

  animation.addStatusListener(listener);
}
