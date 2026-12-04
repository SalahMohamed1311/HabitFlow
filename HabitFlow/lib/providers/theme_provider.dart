import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._preferences) {
    _mode = ThemeMode.values.firstWhere(
      (mode) => mode.name == _preferences.theme,
      orElse: () => ThemeMode.system,
    );
  }
  final PreferencesService _preferences;
  late ThemeMode _mode;
  ThemeMode get mode => _mode;

  Future<void> setMode(ThemeMode value) async {
    await _preferences.setTheme(value.name);
    _mode = value;
    notifyListeners();
  }
}
