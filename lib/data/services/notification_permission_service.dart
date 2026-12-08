import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// Where the OS stands on letting the app post notifications.
enum NotificationPermission {
  /// Allowed.
  granted,

  /// Not allowed yet, but the system prompt can still be shown.
  denied,

  /// Blocked: only the system settings screen can change it.
  permanentlyDenied,

  /// The platform has no such permission (tests, desktop).
  notApplicable;

  /// Notifications can be delivered.
  bool get allowed => this == granted || this == notApplicable;
}

/// Reads, requests and resolves the notification permission.
abstract interface class NotificationPermissionService {
  /// Current status, without prompting.
  Future<NotificationPermission> check();

  /// Shows the system prompt when it still can; otherwise returns the
  /// current status untouched.
  Future<NotificationPermission> request();

  /// Opens the app's page in the system settings.
  Future<void> openSystemSettings();
}

/// For tests and platforms without a notification permission.
class UnsupportedNotificationPermissions
    implements NotificationPermissionService {
  const UnsupportedNotificationPermissions();

  @override
  Future<NotificationPermission> check() async =>
      NotificationPermission.notApplicable;

  @override
  Future<NotificationPermission> request() async =>
      NotificationPermission.notApplicable;

  @override
  Future<void> openSystemSettings() async {}
}

/// [NotificationPermissionService] backed by `permission_handler`, on
/// Android 13+ and iOS. Older Android versions report the app-level switch.
class SystemNotificationPermissions implements NotificationPermissionService {
  const SystemNotificationPermissions();

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<NotificationPermission> check() async {
    if (!_supported) return NotificationPermission.notApplicable;
    return _map(await Permission.notification.status);
  }

  @override
  Future<NotificationPermission> request() async {
    final current = await check();
    if (current != NotificationPermission.denied) return current;
    return _map(await Permission.notification.request());
  }

  @override
  Future<void> openSystemSettings() async {
    await openAppSettings();
  }

  static NotificationPermission _map(PermissionStatus s) {
    if (s.isGranted || s.isLimited || s.isProvisional) {
      return NotificationPermission.granted;
    }
    if (s.isPermanentlyDenied || s.isRestricted) {
      return NotificationPermission.permanentlyDenied;
    }
    return NotificationPermission.denied;
  }
}
