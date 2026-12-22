import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ClockWiseController extends ChangeNotifier {
  bool _loaded = false;
  ThemeMode _themeMode = ThemeMode.system;

  bool get loaded => _loaded;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    // Phase 5 will load persisted settings/progress from shared_preferences.
    _loaded = true;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }
}
