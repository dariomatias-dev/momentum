import 'package:flutter/foundation.dart';
import 'package:momentum/data/services/notification_permission_service.dart';

/// Last known notification permission, refreshed on demand (app start,
/// return from background, before setting a reminder).
class NotificationPermissions extends ChangeNotifier {
  NotificationPermissions(this._service);

  final NotificationPermissionService _service;
  NotificationPermission _status = NotificationPermission.notApplicable;
  bool _awaitingSettings = false;

  NotificationPermission get status => _status;

  /// The user was sent to the system settings to unblock notifications and
  /// hasn't come back yet.
  bool get awaitingSettings => _awaitingSettings;

  Future<NotificationPermission> refresh() async {
    _set(await _service.check());
    return _status;
  }

  Future<NotificationPermission> request() async {
    _set(await _service.request());
    return _status;
  }

  Future<void> openSystemSettings() async {
    _awaitingSettings = true;
    await _service.openSystemSettings();
  }

  /// Ends the settings round trip; returns whether it was in progress.
  bool consumeSettingsReturn() {
    final was = _awaitingSettings;
    _awaitingSettings = false;
    return was;
  }

  void _set(NotificationPermission s) {
    if (s == _status) return;
    _status = s;
    notifyListeners();
  }
}
