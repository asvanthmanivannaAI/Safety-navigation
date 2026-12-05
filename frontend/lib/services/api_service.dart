import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  static const String _envBaseUrl = String.fromEnvironment(
    'SAFEROUTE_API_BASE_URL',
    defaultValue: '',
  );
  static String? _runtimeBaseUrlOverride;

  /// Optional runtime override for physical devices or custom hackathon endpoints.
  static void setBaseUrlOverride(String? url) {
    final trimmed = (url ?? '').trim().replaceAll(RegExp(r'/+$'), '');
    _runtimeBaseUrlOverride = trimmed.isEmpty ? null : trimmed;
  }

  /// Resolves the backend API base URL in priority order:
  /// 1. Runtime override (e.g., Settings / test override)
  /// 2. Compile-time `--dart-define=SAFEROUTE_API_BASE_URL=...`
  /// 3. Platform default (10.0.2.2 for Android emulator, 127.0.0.1 otherwise)
  static String get baseUrl {
    if (_runtimeBaseUrlOverride != null) {
      return _runtimeBaseUrlOverride!;
    }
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
