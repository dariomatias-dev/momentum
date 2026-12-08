import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/data/services/notification_permission_service.dart';

/// Makes sure reminders can be delivered before one is set, walking the user
/// through every permission state:
///
/// * allowed: turns the reminders setting on;
/// * not asked yet / denied once: explains why, then shows the system prompt;
/// * blocked: offers to open the app's system settings; coming back with the
///   permission granted finishes the job ([PermissionWatcher]).
///
/// Returns whether reminders can be delivered right now.
Future<bool> ensureNotifications(BuildContext context) async {
  final permissions = context.scope.permissions;
  var status = await permissions.refresh();
  if (!context.mounted) return false;

  if (status == NotificationPermission.denied) {
    if (!await _explain(context)) return false;
    status = await permissions.request();
    if (!context.mounted) return false;
  }

  switch (status) {
    case NotificationPermission.granted:
    case NotificationPermission.notApplicable:
      _enable(context);
      return true;
    case NotificationPermission.denied:
      AppToast.show(
        context,
        'Sem permissão, os lembretes não serão exibidos',
        icon: Icons.notifications_off_rounded,
        actionLabel: 'Tentar de novo',
        onAction: () {
          final ctx = AppToast.navigatorKey.currentContext;
          if (ctx != null) ensureNotifications(ctx);
        },
      );
      return false;
    case NotificationPermission.permanentlyDenied:
      await showBlockedNotificationsDialog(context);
      return false;
  }
}

/// Turns reminders on (with a toast only when it was off).
void _enable(BuildContext context) {
  final settings = context.settings;
  if (settings.value.notifications) return;
  settings.update((s) => s.copyWith(notifications: true));
  AppToast.show(
    context,
    'Notificações ativadas',
    icon: Icons.notifications_active_rounded,
    tone: ToastTone.success,
  );
}

/// Pre-prompt shown before the system dialog, so the request has context.
Future<bool> _explain(BuildContext context) async {
  final cs = Theme.of(context).colorScheme;
  final text = Theme.of(context).textTheme;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, sheetBottomGap(sheet)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShapeIcon(
            shape: MShape.cookie9,
            color: cs.primaryContainer,
            icon: Icons.notifications_active_rounded,
            iconColor: cs.onPrimaryContainer,
            size: 72,
          ),
          const SizedBox(height: 16),
          Text(
            'Receber lembretes?',
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'O Momentum avisa no horário dos seus hábitos, no prazo das '
            'tarefas e com o resumo da semana. Nada é enviado para fora do '
            'aparelho.',
            style: text.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  clipBehavior: Clip.antiAlias,
                  onPressed: () => Navigator.pop(sheet, false),
                  child: const Text('Agora não'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  clipBehavior: Clip.antiAlias,
                  onPressed: () => Navigator.pop(sheet, true),
                  child: const Text('Continuar'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  return ok ?? false;
}

/// Explains that notifications are blocked and offers the system settings.
Future<void> showBlockedNotificationsDialog(BuildContext context) async {
  final permissions = context.scope.permissions;
  final open = await showConfirmDialog(
    context,
    title: 'Notificações bloqueadas',
    message:
        'Para receber lembretes, permita as notificações nas configurações '
        'do app. Ao voltar, os lembretes são ativados.',
    confirmLabel: 'Abrir configurações',
    confirmIcon: Icons.open_in_new_rounded,
    icon: Icons.notifications_off_rounded,
  );
  if (open) await permissions.openSystemSettings();
}

/// Re-checks the permission whenever the app returns to the foreground.
/// After a trip to the system settings it reports the outcome and turns
/// reminders on when the permission was granted.
class PermissionWatcher extends StatefulWidget {
  const PermissionWatcher({super.key, required this.child});

  final Widget child;

  @override
  State<PermissionWatcher> createState() => _PermissionWatcherState();
}

class _PermissionWatcherState extends State<PermissionWatcher>
    with WidgetsBindingObserver {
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }

  Future<void> _onResume() async {
    final permissions = context.scope.permissions;
    final status = await permissions.refresh();
    if (!mounted || !permissions.consumeSettingsReturn()) return;
    if (status.allowed) {
      _enable(context);
    } else {
      AppToast.show(
        context,
        'Notificações continuam bloqueadas',
        icon: Icons.notifications_off_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Time picker returning minutes after midnight.
Future<int?> pickMinutes(BuildContext context, int? initial) async {
  final m = initial ?? 9 * 60;
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    helpText: 'Escolha o horário',
  );
  return t == null ? null : t.hour * 60 + t.minute;
}
