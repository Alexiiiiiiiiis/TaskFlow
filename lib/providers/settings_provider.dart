import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _key = 'themeMode';
  ThemeMode _themeMode = ThemeMode.system; // système par défaut

  ThemeMode get themeMode => _themeMode;

  /// Recharge le thème choisi au dernier lancement.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? name = prefs.getString(_key);
    if (name == null) return; // premier lancement
    _themeMode = ThemeMode.values.byName(name);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}
