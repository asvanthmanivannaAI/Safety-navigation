import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _prefsKey = 'saferoute_api_base_url_override_v1';
  static const String _envBaseUrl = String.fromEnvironment(
    'SAFEROUTE_API_BASE_URL',
    defaultValue: '',
  );
  static String? _runtimeBaseUrlOverride;

  /// Optional runtime override for physical devices or custom endpoints.
  static void setBaseUrlOverride(String? url) {
    final trimmed = (url ?? '').trim().replaceAll(RegExp(r'/+$'), '');
    _runtimeBaseUrlOverride = trimmed.isEmpty ? null : trimmed;
  }

  /// Loads any user-saved backend URL override from local storage.
  static Future<void> loadSavedBaseUrlOverride() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setBaseUrlOverride(prefs.getString(_prefsKey));
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  /// Saves or clears a custom backend URL override and applies it immediately.
  static Future<void> saveBaseUrlOverride(String? url) async {
    setBaseUrlOverride(url);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_runtimeBaseUrlOverride == null) {
        await prefs.remove(_prefsKey);
      } else {
        await prefs.setString(_prefsKey, _runtimeBaseUrlOverride!);
      }
    } catch (_) {
      // Ignore storage failures in constrained environments.
    }
  }

  /// Resolves the build/platform default URL without any runtime override.
  static String get defaultBaseUrl {
    if (_envBaseUrl.trim().isNotEmpty) {
      return _envBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/v1';
      }
    } catch (_) {
      // In case Platform check is unsupported
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  /// Resolves the backend API base URL in priority order:
  /// 1. Runtime override (e.g., Settings / test override)
  /// 2. Compile-time `--dart-define=SAFEROUTE_API_BASE_URL=...`
  /// 3. Platform default (10.0.2.2 for Android emulator, 127.0.0.1 otherwise)
  static String get baseUrl {
    if (_runtimeBaseUrlOverride != null) {
      return _runtimeBaseUrlOverride!;
    }
    return defaultBaseUrl;
  }

  /// Checks backend health status
  static Future<Map<String, dynamic>> checkHealth() async {
    final uri = Uri.parse('$baseUrl/health/');
    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: 4),
      );
      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'error': 'Server responded with status code: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Could not connect to backend ($e)',
      };
    }
  }
}
