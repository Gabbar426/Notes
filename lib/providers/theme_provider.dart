import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/theme_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  factory ThemeProvider({required ThemePreferences preferences}) =>
      ThemeProvider._(preferences);

  ThemeProvider._(this._preferences) {
    unawaited(_load());
  }

  final ThemePreferences _preferences;
  ThemeMode _themeMode = ThemeMode.light;
  String? _errorMessage;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  String? get errorMessage => _errorMessage;

  Future<void> _load() async {
    try {
      _themeMode = await _preferences.loadDarkMode()
          ? ThemeMode.dark
          : ThemeMode.light;
    } catch (error) {
      _errorMessage = 'Could not load the saved theme: $error';
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    await _preferences.saveDarkMode(isDark);
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    _errorMessage = null;
    notifyListeners();
  }
}
