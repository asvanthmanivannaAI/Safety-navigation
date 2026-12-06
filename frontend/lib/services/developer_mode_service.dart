import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists hidden Developer Mode state across app restarts.
class DeveloperModeService extends ChangeNotifier {
  DeveloperModeService._();
  static final DeveloperModeService instance = DeveloperModeService._();

  static const String _prefsKey = 'saferoute_developer_mode_enabled_v1';

  bool _isEnabled = false;
  bool get isEnabled => _isEnabled;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isEnabled = prefs.getBool(_prefsKey) ?? false;
      notifyListeners();
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (enabled) {
        await prefs.setBool(_prefsKey, true);
      } else {
        await prefs.remove(_prefsKey);
      }
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  @visibleForTesting
  void resetForTest() {
    _isEnabled = false;
    notifyListeners();
  }
}
