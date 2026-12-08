import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:momentum/data/services/momentum_storage.dart';
import 'package:momentum/domain/models/app_settings.dart';

/// Source of truth for user preferences.
class SettingsRepository extends ChangeNotifier {
  SettingsRepository(this._storage, this._settings);

  final MomentumStorage _storage;
  AppSettings _settings;

  AppSettings get value => _settings;

  void update(AppSettings Function(AppSettings s) change) {
    _settings = change(_settings);
    notifyListeners();
    unawaited(_storage.saveSettings(_settings));
  }
}
