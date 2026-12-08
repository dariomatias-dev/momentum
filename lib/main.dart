import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/app/momentum_app.dart';
import 'package:momentum/data/services/key_value_store.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/data/services/notification_permission_service.dart';
import 'package:momentum/data/services/notification_service.dart';
import 'package:momentum/data/services/system_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'pt_BR';
  await initializeDateFormatting('pt_BR');

  final repository = MomentumStorage(SharedPrefsStore());
  // Settings are loaded up-front so the first frame already uses the
  // user's theme (no light→dark flash).
  final (settings, accent) = await (
    repository.loadSettings(),
    loadSystemAccent(),
  ).wait;

  runApp(
    MomentumApp(
      repository: repository,
      initialSettings: settings,
      notifications: LocalNotificationService(),
      permissions: const SystemNotificationPermissions(),
      systemAccent: accent,
    ),
  );
}
