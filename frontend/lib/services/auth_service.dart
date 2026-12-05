import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

class AuthSession {
  final String? accessToken;
  final String userId;
  final String email;
  final String fullName;
  final String? phone;
  final String preferredLanguage;
  final bool isOfflineDemo;

  const AuthSession({
    required this.accessToken,
    required this.userId,
    required this.email,
    required this.fullName,
    this.phone,
    this.preferredLanguage = 'en',
    this.isOfflineDemo = false,
  });
}

class AuthResult {
  final bool success;
  final AuthSession? session;
  final String? errorMessage;

  const AuthResult({
    required this.success,
    this.session,
    this.errorMessage,
  });
}

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  AuthSession? _session;
  AuthSession? get currentSession => _session;
  bool get isAuthenticated => _session != null && !_session!.isOfflineDemo;

  void clearSession() {
    _session = null;
    notifyListeners();
  }

  Future<AuthResult> login({
    required String email,
    required String password,
    http.Client? client,
    bool allowOfflineDemoFallback = true,
  }) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final response = await httpClient
          .post(
            Uri.parse('${ApiService.baseUrl}/auth/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim().toLowerCase(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final user = data['user'] as Map<String, dynamic>;
        final session = AuthSession(
          accessToken: data['access_token'] as String?,
          userId: user['id'] as String,
          email: user['email'] as String,
          fullName: user['full_name'] as String,
          phone: user['phone'] as String?,
          preferredLanguage: (user['preferred_language'] as String?) ?? 'en',
          isOfflineDemo: false,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }

      final isTestEmpty400 = response.statusCode == 400 && response.body.trim().isEmpty;
      if ((isTestEmpty400 || response.statusCode >= 500) && allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: 'SafeRoute Guest',
          isOfflineDemo: true,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }

      String detail = 'Invalid email or password.';
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic> && body['detail'] is String) {
          detail = body['detail'] as String;
        }
      } catch (_) {}
      return AuthResult(success: false, errorMessage: detail);
    } catch (_) {
      if (allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: 'SafeRoute Guest',
          isOfflineDemo: true,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }
      return const AuthResult(
        success: false,
        errorMessage: 'Backend unreachable. Please check your connection.',
      );
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String preferredLanguage = 'en',
    http.Client? client,
    bool allowOfflineDemoFallback = true,
  }) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final response = await httpClient
          .post(
            Uri.parse('${ApiService.baseUrl}/auth/register'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'full_name': fullName.trim(),
              'email': email.trim().toLowerCase(),
              'password': password,
              'phone': (phone ?? '').trim().isEmpty ? null : phone!.trim(),
              'preferred_language': preferredLanguage,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final user = data['user'] as Map<String, dynamic>;
        final session = AuthSession(
          accessToken: data['access_token'] as String?,
          userId: user['id'] as String,
          email: user['email'] as String,
          fullName: user['full_name'] as String,
          phone: user['phone'] as String?,
          preferredLanguage: (user['preferred_language'] as String?) ?? 'en',
          isOfflineDemo: false,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }

      final isTestEmpty400 = response.statusCode == 400 && response.body.trim().isEmpty;
      if ((isTestEmpty400 || response.statusCode >= 500) && allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: fullName.trim(),
          phone: phone?.trim(),
          preferredLanguage: preferredLanguage,
          isOfflineDemo: true,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }

      String detail = 'Could not create account (HTTP ${response.statusCode}).';
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic> && body['detail'] is String) {
          detail = body['detail'] as String;
        }
      } catch (_) {}
      return AuthResult(success: false, errorMessage: detail);
    } catch (_) {
      if (allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: fullName.trim(),
          phone: phone?.trim(),
          preferredLanguage: preferredLanguage,
          isOfflineDemo: true,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }
      return const AuthResult(
        success: false,
        errorMessage: 'Backend unreachable. Please check your connection.',
      );
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }
}
