import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ThemePreferences {
  Future<bool> loadDarkMode();
  Future<void> saveDarkMode(bool isDark);
}

class SharedPreferencesTheme implements ThemePreferences {
  static const _key = 'is_dark_mode';

  @override
  Future<bool> loadDarkMode() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_key) ?? false;
  }

  @override
  Future<void> saveDarkMode(bool isDark) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setBool(_key, isDark);
    if (!saved) {
      throw StateError('The theme preference could not be saved.');
    }
  }
}
