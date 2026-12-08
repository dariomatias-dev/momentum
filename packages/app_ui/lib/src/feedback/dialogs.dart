import 'package:app_ui/src/components/shapes.dart';
import 'package:app_ui/src/components/status_pill.dart';
import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/shapes/polar_shape.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Visual weight of a confirmation.
enum ConfirmTone {
  /// Reversible or neutral choice (open settings, discard a draft).
  neutral,

  /// Loses data: error colors on the icon and the confirming action.
  destructive,
}

/// One consequence listed in a confirmation, e.g. "12 dias de histórico".
typedef ConfirmDetail = ({IconData icon, String text});

/// Material 3 confirmation dialog: hero icon, centered headline, supporting
/// text, an optional list of what is affected and two actions (dismiss as
/// text, confirm as filled). Returns true when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required IconData icon,
  String cancelLabel = 'Cancelar',
  ConfirmTone tone = ConfirmTone.neutral,
  List<ConfirmDetail> details = const [],
  IconData? confirmIcon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialog) {
      final cs = Theme.of(dialog).colorScheme;
      final text = Theme.of(dialog).textTheme;
      final destructive = tone == ConfirmTone.destructive;
      return AlertDialog(
        icon: Center(
          child: ShapeIcon(
            shape: destructive ? MShape.burst : MShape.cookie9,
            color: destructive ? cs.errorContainer : cs.secondaryContainer,
            icon: icon,
            iconColor: destructive
                ? cs.onErrorContainer
                : cs.onSecondaryContainer,
            size: 64,
          ),
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppShapes.large),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      for (final (i, d) in details.indexed) ...[
                        if (i > 0) const SizedBox(height: 8),
                        IconLabel(
                          icon: d.icon,
                          text: d.text,
                          color: destructive ? cs.error : cs.primary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        actionsAlignment: MainAxisAlignment.end,
        actions: [
          TextButton(
            clipBehavior: Clip.antiAlias,
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(cancelLabel),
          ),
          FilledButton.icon(
            clipBehavior: Clip.antiAlias,
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: cs.error,
                    foregroundColor: cs.onError,
                  )
                : null,
            onPressed: () {
              dialog.haptic(
                destructive ? HapticKind.heavy : HapticKind.selection,
              );
              Navigator.pop(dialog, true);
            },
            icon: Icon(
              confirmIcon ?? (destructive ? icon : Icons.check_rounded),
            ),
            label: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Asks before discarding unsaved edits. Returns true when it's OK to leave.
Future<bool> confirmDiscard(BuildContext context) => showConfirmDialog(
  context,
  title: 'Descartar alterações?',
  message: 'O que você digitou não será salvo.',
  confirmLabel: 'Descartar',
  cancelLabel: 'Continuar editando',
  icon: Icons.edit_off_rounded,
  confirmIcon: Icons.close_rounded,
);

/// Destructive confirmation used for irreversible actions.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  IconData icon = Icons.delete_forever_rounded,
  List<ConfirmDetail> details = const [],
}) => showConfirmDialog(
  context,
  title: title,
  message: message,
  confirmLabel: confirmLabel,
  icon: icon,
  details: details,
  tone: ConfirmTone.destructive,
);
