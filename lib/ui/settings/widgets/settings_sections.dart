import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/data/services/notification_permission_service.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/ui/core/presentation/theme_visuals.dart';
import 'package:momentum/ui/core/widgets/notification_prompt.dart';
import 'package:momentum/ui/settings/widgets/settings_actions.dart';

/// Theme mode, accent color and palette style.
class AppearanceSettings extends StatelessWidget {
  const AppearanceSettings({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final controller = context.settings;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Tema'),
        ConnectedButtonGroup<ThemePreference>(
          selected: s.themeMode,
          onChanged: (m) => controller.update((s) => s.copyWith(themeMode: m)),
          items: const [
            ButtonGroupItem(
              value: ThemePreference.system,
              label: 'Sistema',
              icon: Icon(Icons.brightness_auto_rounded),
            ),
            ButtonGroupItem(
              value: ThemePreference.light,
              label: 'Claro',
              icon: Icon(Icons.light_mode_rounded),
            ),
            ButtonGroupItem(
              value: ThemePreference.dark,
              label: 'Escuro',
              icon: Icon(Icons.dark_mode_rounded),
            ),
          ],
        ),
        const SectionHeader('Cor de destaque'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    for (final seed in SeedPalette.values)
                      SwatchButton(
                        color: AppTheme.scheme(
                          seed.color,
                          Theme.of(context).brightness,
                        ).primary,
                        onColor: AppTheme.scheme(
                          seed.color,
                          Theme.of(context).brightness,
                        ).onPrimary,
                        label: 'Cor ${seed.label}',
                        caption: seed.label,
                        selected: !s.useDynamicColor && s.seed == seed,
                        onTap: () => controller.update(
                          (s) => s.copyWith(seed: seed, useDynamicColor: false),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Estilo da paleta', style: text.titleSmall),
                const SizedBox(height: 8),
                ConnectedButtonGroup<PaletteStyle>(
                  height: 44,
                  selected: s.paletteStyle,
                  onChanged: s.useDynamicColor
                      ? null
                      : (p) => controller.update(
                          (s) => s.copyWith(paletteStyle: p),
                        ),
                  items: [
                    for (final p in PaletteStyle.values)
                      ButtonGroupItem(
                        value: p,
                        label: p.label,
                        tooltip: p.description,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        SegmentedGroup(
          children: [
            SwitchTile(
              icon: Icons.wallpaper_rounded,
              title: 'Cores do sistema',
              subtitle:
                  'Usa o papel de parede (Android 12+), quando '
                  'disponível',
              value: s.useDynamicColor,
              onChanged: (v) =>
                  controller.update((s) => s.copyWith(useDynamicColor: v)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Reduced motion and haptics.
class MotionSettings extends StatelessWidget {
  const MotionSettings({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final controller = context.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Movimento e toque'),
        SegmentedGroup(
          children: [
            SwitchTile(
              icon: Icons.animation_rounded,
              title: 'Reduzir animações',
              subtitle:
                  'Troca molas e transformações de forma por '
                  'mudanças diretas',
              value: s.reduceMotion,
              onChanged: (v) =>
                  controller.update((s) => s.copyWith(reduceMotion: v)),
            ),
            SwitchTile(
              icon: Icons.vibration_rounded,
              title: 'Feedback háptico',
              subtitle: 'Vibrações sutis ao concluir itens',
              value: s.haptics,
              onChanged: (v) =>
                  controller.update((s) => s.copyWith(haptics: v)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Reminders, weekly summary and the blocked-permission notice.
class NotificationSettings extends StatelessWidget {
  const NotificationSettings({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final controller = context.settings;
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Notificações'),
        ListenableBuilder(
          listenable: context.scope.permissions,
          builder: (context, _) {
            final status = context.scope.permissions.status;
            final blocked = s.notifications && !status.allowed;
            return SegmentedGroup(
              children: [
                SwitchTile(
                  icon: Icons.notifications_rounded,
                  title: 'Lembretes',
                  subtitle:
                      'Avisos de hábitos e tarefas nos horários '
                      'definidos',
                  value: s.notifications,
                  onChanged: (v) => toggleNotifications(context, v),
                ),
                SwitchTile(
                  icon: Icons.auto_graph_rounded,
                  title: 'Resumo semanal',
                  subtitle: 'Domingo às 19:00, com sua semana',
                  value: s.weeklySummary,
                  onChanged: s.notifications
                      ? (v) => controller.update(
                          (s) => s.copyWith(weeklySummary: v),
                        )
                      : null,
                ),
                if (blocked)
                  ListTile(
                    leading: Icon(
                      Icons.notifications_off_rounded,
                      color: cs.error,
                    ),
                    title: Text(
                      'Notificações bloqueadas no sistema',
                      style: TextStyle(color: cs.error),
                    ),
                    subtitle: Text(
                      status == NotificationPermission.permanentlyDenied
                          ? 'Os lembretes não aparecem. Toque '
                                'para abrir as configurações.'
                          : 'Os lembretes não aparecem. Toque '
                                'para permitir.',
                    ),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => ensureNotifications(context),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Backup, sample data and erasing everything.
class DataSettings extends StatelessWidget {
  const DataSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Backup'),
        SegmentedGroup(
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: const Text('Exportar backup'),
              subtitle: const Text(
                'Salva tarefas e hábitos em um arquivo JSON',
              ),
              onTap: () => exportBackup(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore_rounded),
              title: const Text('Importar backup'),
              subtitle: const Text(
                'Substitui os dados atuais pelos do arquivo',
              ),
              onTap: () => importBackup(context),
            ),
          ],
        ),
        const SectionHeader('Dados'),
        SegmentedGroup(
          children: [
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: const Text('Carregar dados de exemplo'),
              subtitle: const Text('Adiciona tarefas e hábitos com histórico'),
              onTap: () {
                context.scope.data.loadSample();
                context.haptic(HapticKind.medium);
                AppToast.show(
                  context,
                  'Dados de exemplo adicionados',
                  icon: Icons.auto_awesome_rounded,
                  tone: ToastTone.success,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_forever_rounded, color: cs.error),
              title: Text(
                'Apagar todos os dados',
                style: TextStyle(color: cs.error),
              ),
              subtitle: const Text('Remove tarefas, hábitos e histórico'),
              onTap: () => confirmEraseAll(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// App mark and the on-device storage note.
class SettingsFooter extends StatelessWidget {
  const SettingsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        Center(
          child: Column(
            children: [
              const AppLogo(size: 48),
              const SizedBox(height: 12),
              Text('Momentum 1.0', style: text.titleSmall),
              Text(
                'Dados salvos apenas neste dispositivo',
                style: text.bodySmall!.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
