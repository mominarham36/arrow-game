import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'feedback_service.dart';

class SettingsController extends ChangeNotifier implements FeedbackSettings {
  SettingsController._();

  static final SettingsController instance = SettingsController._();

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _darkMode = false;

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  bool get vibrationEnabled => _vibrationEnabled;
  bool get darkMode => _darkMode;

  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    _soundEnabled = await _prefs.getBool('sound_enabled') ?? true;

    _vibrationEnabled = await _prefs.getBool('vibration_enabled') ?? true;

    _darkMode = await _prefs.getBool('dark_mode') ?? false;

    notifyListeners();
  }

  Future<void> setSound(bool value) async {
    await _prefs.setBool('sound_enabled', value);
    _soundEnabled = value;
    notifyListeners();
  }

  Future<void> setVibration(bool value) async {
    await _prefs.setBool('vibration_enabled', value);
    _vibrationEnabled = value;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool('dark_mode', value);
    _darkMode = value;
    notifyListeners();
  }
}
