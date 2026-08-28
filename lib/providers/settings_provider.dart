import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../core/database/db_helper.dart';

class SettingsProvider extends ChangeNotifier {
  AppSettings _settings = AppSettings();
  bool _isLoading = true;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    _settings = await DBHelper().getSettings();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    await DBHelper().saveSettings(newSettings);
    notifyListeners();
  }

  Future<int> consumeNextDocNumber() async {
    final current = _settings.nextDocumentNumber;
    if (_settings.autoIncrementNumber) {
      final updated = _settings.copyWith(nextDocumentNumber: current + 1);
      await updateSettings(updated);
    }
    return current;
  }
}
