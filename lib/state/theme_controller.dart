import 'package:flutter/material.dart';
import '../data/services/preferences_service.dart';

class ThemeController extends ChangeNotifier {
  final PreferencesStore _prefs;
  ThemeMode _themeMode;

  ThemeController(this._prefs) : _themeMode = _prefs.getThemeMode();

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs.setThemeMode(mode);
  }

  Future<void> cycleTheme(BuildContext context) async {
    final isCurrentlyDark = Theme.of(context).brightness == Brightness.dark;
    await setThemeMode(isCurrentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}
