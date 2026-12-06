import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class PreferencesStore {
  ThemeMode getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);
  bool get hasSeededStarterTasks;
  Future<void> setHasSeededStarterTasks(bool value);
}

class PreferencesService implements PreferencesStore {
  static const _themeModeKey = 'theme_mode';
  static const _seededKey = 'seeded_starter_tasks_v2';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  @override
  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(_themeModeKey, value);
  }

  @override
  bool get hasSeededStarterTasks => _prefs.getBool(_seededKey) ?? false;

  @override
  Future<void> setHasSeededStarterTasks(bool value) async {
    await _prefs.setBool(_seededKey, value);
  }
}
