import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/app_scope.dart';
import 'package:momentum/data/repositories/habit_repository.dart';
import 'package:momentum/data/repositories/notification_permissions.dart';
import 'package:momentum/data/repositories/settings_repository.dart';
import 'package:momentum/data/repositories/task_repository.dart';
import 'package:momentum/data/services/backup_files.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/data/services/notification_permission_service.dart';
import 'package:momentum/data/services/notification_service.dart';
import 'package:momentum/domain/models/app_settings.dart';
import 'package:momentum/domain/use_cases/data_maintenance.dart';
import 'package:momentum/domain/use_cases/reminder_sync.dart';
import 'package:momentum/ui/achievements/widgets/achievement_watcher.dart';
import 'package:momentum/ui/core/presentation/theme_visuals.dart';
import 'package:momentum/ui/core/widgets/notification_prompt.dart';
import 'package:momentum/ui/shell/widgets/home_shell.dart';
import 'package:momentum/ui/shell/widgets/splash_screen.dart';

class MomentumApp extends StatefulWidget {
  const MomentumApp({
    super.key,
    required this.repository,
    required this.initialSettings,
    this.notifications = const NoopNotificationService(),
    this.backupFiles = const SystemBackupFiles(),
    this.permissions = const UnsupportedNotificationPermissions(),
    this.systemAccent,
  });

  final MomentumStorage repository;
  final AppSettings initialSettings;
  final NotificationService notifications;
  final BackupFiles backupFiles;
  final NotificationPermissionService permissions;

  /// Wallpaper or desktop accent read before launch; used when the user
  /// enables system colors.
  final Color? systemAccent;

  @override
  State<MomentumApp> createState() => _MomentumAppState();
}

class _MomentumAppState extends State<MomentumApp> {
  late final tasks = TaskRepository(widget.repository);
  late final habits = HabitRepository(widget.repository);
  late final settings = SettingsRepository(
    widget.repository,
    widget.initialSettings,
  );
  late final data = DataMaintenance(widget.repository, tasks, habits);
  late final reminders = ReminderSync(
    widget.notifications,
    tasks,
    habits,
    settings,
  );
  late final permissions = NotificationPermissions(widget.permissions);
  late final Future<void> _loading = Future.wait([
    permissions.refresh().catchError((Object _) => permissions.status),
    tasks.load(),
    habits.load(),
    widget.notifications.init().catchError((Object _) {}),
    if (!widget.initialSettings.reduceMotion)
      Future<void>.delayed(const Duration(milliseconds: 750)),
  ]);

  @override
  void initState() {
    super.initState();
    _loading.then((_) {
      if (mounted) reminders.start();
    });
  }

  @override
  void dispose() {
    reminders.dispose();
    permissions.dispose();
    tasks.dispose();
    habits.dispose();
    settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      tasks: tasks,
      habits: habits,
      settings: settings,
      data: data,
      reminders: reminders,
      permissions: permissions,
      backupFiles: widget.backupFiles,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final s = settings.value;
          final accent = s.useDynamicColor ? widget.systemAccent : null;
          ColorScheme schemeFor(Brightness b) => accent != null
              ? AppTheme.scheme(accent, b)
              : AppTheme.scheme(s.seed.color, b, s.paletteStyle.variant);

          return MaterialApp(
            title: 'Momentum',
            scaffoldMessengerKey: AppToast.messengerKey,
            navigatorKey: AppToast.navigatorKey,
            debugShowCheckedModeBanner: false,
            themeMode: s.themeMode.themeMode,
            theme: AppTheme.build(schemeFor(Brightness.light)),
            darkTheme: AppTheme.build(schemeFor(Brightness.dark)),
            themeAnimationDuration: Duration.zero,
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => AppAnimatedTheme(
              data: Theme.of(context),
              child: HapticScope(
                enabled: s.haptics,
                child: MotionScope(
                  reduceMotion: s.reduceMotion,
                  child: KeyboardFocusGuard(child: child!),
                ),
              ),
            ),
            home: FutureBuilder<void>(
              future: _loading,
              builder: (context, snap) => AnimatedSwitcher(
                duration: Durations.long1,
                switchInCurve: Easing.emphasizedDecelerate,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.96, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: snap.connectionState == ConnectionState.done
                    ? const PermissionWatcher(
                        child: AchievementWatcher(child: HomeShell()),
                      )
                    : const SplashScreen(),
              ),
            ),
          );
        },
      ),
    );
  }
}
