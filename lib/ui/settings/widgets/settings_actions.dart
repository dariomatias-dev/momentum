import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/domain/backup.dart';
import 'package:momentum/ui/core/widgets/notification_prompt.dart';
import 'package:momentum/utils/dates.dart';

/// Saves a backup file and reports the outcome.
Future<void> exportBackup(BuildContext context) async {
  final scope = context.scope;
  try {
    final saved = await scope.backupFiles.save(
      scope.data.backupFileName(),
      scope.data.exportBackup(),
    );
    if (!saved || !context.mounted) return;
    AppToast.show(
      context,
      'Backup salvo',
      icon: Icons.cloud_done_rounded,
      tone: ToastTone.success,
    );
  } on Object {
    if (!context.mounted) return;
    AppToast.error(context, 'Não foi possível salvar o backup');
  }
}

/// Reads a backup file, confirms what it replaces and restores it.
Future<void> importBackup(BuildContext context) async {
  final scope = context.scope;
  BackupData data;
  try {
    final source = await scope.backupFiles.open();
    if (source == null) return;
    data = BackupCodec.decode(source);
  } on FormatException catch (e) {
    if (!context.mounted) return;
    AppToast.error(context, e.message);
    return;
  } on Object {
    if (!context.mounted) return;
    AppToast.error(context, 'Não foi possível abrir o arquivo');
    return;
  }
  if (!context.mounted) return;
  final ok = await confirmDestructive(
    context,
    title: 'Restaurar backup?',
    message:
        'O backup de ${Dates.dayMonth(data.exportedAt)} substitui os '
        'dados atuais.',
    confirmLabel: 'Restaurar',
    icon: Icons.settings_backup_restore_rounded,
    details: [
      (icon: Icons.task_alt_rounded, text: '${data.tasks.length} tarefas'),
      (
        icon: Icons.self_improvement_rounded,
        text: '${data.habits.length} hábitos',
      ),
    ],
  );
  if (!ok || !context.mounted) return;
  scope.data.restore(data);
  context.haptic(HapticKind.medium);
  AppToast.show(
    context,
    'Backup restaurado',
    icon: Icons.settings_backup_restore_rounded,
    tone: ToastTone.success,
  );
}

/// Turns reminders on (through the permission flow) or off.
Future<void> toggleNotifications(BuildContext context, bool on) async {
  if (on) {
    await ensureNotifications(context);
    return;
  }
  context.settings.update((s) => s.copyWith(notifications: false));
  context.haptic(HapticKind.selection);
}

/// Erases every task and habit after a destructive confirmation.
Future<void> confirmEraseAll(BuildContext context) async {
  final ok = await confirmDestructive(
    context,
    title: 'Apagar todos os dados?',
    message: 'Tudo é removido deste aparelho. Essa ação não pode ser desfeita.',
    confirmLabel: 'Apagar tudo',
    icon: Icons.warning_amber_rounded,
    details: [
      (
        icon: Icons.task_alt_rounded,
        text: '${context.tasks.tasks.length} tarefas',
      ),
      (
        icon: Icons.self_improvement_rounded,
        text: '${context.habits.habits.length} hábitos e o histórico',
      ),
    ],
  );
  if (!ok || !context.mounted) return;
  context.haptic(HapticKind.heavy);
  await context.scope.data.eraseAll();
  if (!context.mounted) return;
  AppToast.show(
    context,
    'Todos os dados foram apagados',
    icon: Icons.delete_sweep_rounded,
    tone: ToastTone.destructive,
  );
}
