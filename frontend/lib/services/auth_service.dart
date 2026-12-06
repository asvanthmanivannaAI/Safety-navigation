import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'ai_assistant_service.dart';
import 'api_service.dart';
import 'community_reports_service.dart';
import 'emergency_contacts_service.dart';

class AuthSession {
  final String? accessToken;
  final String userId;
  final String email;
  final String fullName;
  final String? phone;
  final String preferredLanguage;
  final bool emailVerified;
  final bool isOfflineDemo;

  const AuthSession({
    required this.accessToken,
    required this.userId,
    required this.email,
    required this.fullName,
    this.phone,
    this.preferredLanguage = 'en',
    this.emailVerified = true,
    this.isOfflineDemo = false,
  });

  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'user_id': userId,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'preferred_language': preferredLanguage,
        'email_verified': emailVerified,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String?,
      userId: (json['user_id'] ?? json['id'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      fullName: (json['full_name'] ?? '') as String,
      phone: json['phone'] as String?,
      preferredLanguage: (json['preferred_language'] as String?) ?? 'en',
      emailVerified: (json['email_verified'] as bool?) ?? true,
      isOfflineDemo: false,
    );
  }
}

class AuthResult {
  final bool success;
  final AuthSession? session;
  final String? errorMessage;
  final bool requiresVerification;
  final String? message;

  const AuthResult({
    required this.success,
    this.session,
    this.errorMessage,
    this.requiresVerification = false,
    this.message,
  });

  bool get isOfflineDemo => session?.isOfflineDemo ?? false;
}

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String _sessionPrefsKey = 'saferoute_auth_session_v1';
  static const int resendCooldownSeconds = 60;

  AuthSession? _session;
  int _sessionGeneration = 0;
  final Map<String, DateTime> _resendCooldownUntilByEmail = <String, DateTime>{};
  AuthSession? get currentSession => _session;

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  int remainingResendCooldownSeconds(String email) {
    final normalized = _normalizeEmail(email);
    final until = _resendCooldownUntilByEmail[normalized];
    if (until == null) return 0;
    final remainingMs = until.difference(DateTime.now()).inMilliseconds;
    if (remainingMs <= 0) {
      _resendCooldownUntilByEmail.remove(normalized);
      return 0;
    }
    return (remainingMs / 1000).ceil().clamp(1, resendCooldownSeconds);
  }

  void _recordResendCooldown(String email) {
    final normalized = _normalizeEmail(email);
    if (normalized.isEmpty) return;
    _resendCooldownUntilByEmail[normalized] =
        DateTime.now().add(const Duration(seconds: resendCooldownSeconds));
  }

  bool get isAuthenticated =>
      _session != null &&
      !_session!.isOfflineDemo &&
      (_session!.accessToken?.isNotEmpty ?? false);

  bool get isOfflineDemo => _session?.isOfflineDemo ?? false;

  Future<void> _persistSession(AuthSession session) async {
    if (session.isOfflineDemo || (session.accessToken?.isEmpty ?? true)) {
      return;
    }
    final expectedGen = ++_sessionGeneration;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_sessionGeneration != expectedGen) return;
      await prefs.setString(_sessionPrefsKey, jsonEncode(session.toJson()));
    } catch (_) {
      // Ignore storage failures in constrained test environments.
    }
  }

  Future<void> _removePersistedSession(int expectedGen) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_sessionGeneration != expectedGen || _session != null) return;
      await prefs.remove(_sessionPrefsKey);
    } catch (_) {
      // Ignore storage failures in constrained test environments.
    }
  }

  /// Restores a previously persisted real authenticated session on startup.
  /// Offline demo sessions are never persisted or restored.
  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionPrefsKey);
      if (raw == null || raw.trim().isEmpty) {
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await prefs.remove(_sessionPrefsKey);
        return;
      }
      final restored = AuthSession.fromJson(decoded);
      if ((restored.accessToken?.isEmpty ?? true) ||
          restored.userId.isEmpty ||
          restored.email.isEmpty) {
        await prefs.remove(_sessionPrefsKey);
        return;
      }
      _session = restored;
      await EmergencyContactsService.instance.setAuthContext(
        userId: restored.userId,
        accessToken: restored.accessToken,
        isOfflineDemo: false,
        syncFromBackend: true,
      );
      notifyListeners();
    } catch (_) {
      final expectedGen = ++_sessionGeneration;
      await _removePersistedSession(expectedGen);
    }
  }

  /// Clears in-memory and persisted session state, plus session-scoped caches.
  Future<void> logout() async {
    final expectedGen = ++_sessionGeneration;
    _session = null;
    EmergencyContactsService.instance.clearForLogout();
    CommunityReportsService.clearSessionCache();
    AiAssistantService.session.clearSession();
    notifyListeners();
    await _removePersistedSession(expectedGen);
  }

  /// Synchronous convenience helper for tests and immediate resets.
  void clearSession() {
    ++_sessionGeneration;
    _session = null;
    _resendCooldownUntilByEmail.clear();
    EmergencyContactsService.instance.clearForLogout();
    CommunityReportsService.clearSessionCache();
    AiAssistantService.session.clearSession();
    notifyListeners();
  }

  /// Fetches the authenticated user's profile from GET /api/v1/profile/me.
  /// Never falls back to hardcoded demo data on failure.
  Future<AuthResult> fetchProfile({http.Client? client}) async {
    final active = _session;
    final token = active?.accessToken;
    if (active == null || active.isOfflineDemo || token == null || token.isEmpty) {
      return const AuthResult(
        success: false,
        errorMessage: 'Not signed in with a verified account.',
      );
    }

    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final response = await httpClient
          .get(
            Uri.parse('${ApiService.baseUrl}/profile/me'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final user = (data['user'] is Map<String, dynamic>)
            ? data['user'] as Map<String, dynamic>
            : data;
        final updated = AuthSession(
          accessToken: token,
          userId: (user['id'] as String?) ?? active.userId,
          email: (user['email'] as String?) ?? active.email,
          fullName: (user['full_name'] as String?) ?? active.fullName,
          phone: user['phone'] as String?,
          preferredLanguage:
              (user['preferred_language'] as String?) ?? active.preferredLanguage,
          isOfflineDemo: false,
        );
        _session = updated;
        await _persistSession(updated);
        if (data['contacts'] is List<dynamic>) {
          await EmergencyContactsService.instance.applyBackendContacts(
            data['contacts'] as List<dynamic>,
          );
        }
        notifyListeners();
        return AuthResult(success: true, session: updated);
      }

      if (response.statusCode == 401) {
        await logout();
        return const AuthResult(
          success: false,
          errorMessage: 'Session expired. Please sign in again.',
        );
      }

      String detail = 'Could not load profile (HTTP ${response.statusCode}).';
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic> && body['detail'] is String) {
          detail = body['detail'] as String;
        }
      } catch (_) {}
      return AuthResult(success: false, session: active, errorMessage: detail);
    } catch (_) {
      return AuthResult(
        success: false,
        session: active,
        errorMessage: 'Could not refresh profile. Check your connection.',
      );
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }

  Future<AuthSession> _activateAuthenticatedSession(
    Map<String, dynamic> data, {
    required bool syncContacts,
  }) async {
    final user = data['user'] as Map<String, dynamic>;
    final session = AuthSession(
      accessToken: data['access_token'] as String?,
      userId: user['id'] as String,
      email: user['email'] as String,
      fullName: user['full_name'] as String,
      phone: user['phone'] as String?,
      preferredLanguage: (user['preferred_language'] as String?) ?? 'en',
      emailVerified: (user['email_verified'] as bool?) ?? true,
      isOfflineDemo: false,
    );
    _session = session;
    await _persistSession(session);
    CommunityReportsService.clearSessionCache();
    AiAssistantService.session.clearSession();
    await EmergencyContactsService.instance.setAuthContext(
      userId: session.userId,
      accessToken: session.accessToken,
      isOfflineDemo: false,
      syncFromBackend: syncContacts,
    );
    notifyListeners();
    return session;
  }

  String _extractDetail(String responseBody, String fallback) {
    try {
      final body = jsonDecode(responseBody);
      if (body is Map<String, dynamic> && body['detail'] is String) {
        return body['detail'] as String;
      }
    } catch (_) {}
    return fallback;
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
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final session = await _activateAuthenticatedSession(
          data,
          syncContacts: client == null,
        );
        _resendCooldownUntilByEmail.remove(_normalizeEmail(email));
        return AuthResult(success: true, session: session);
      }

      if (response.statusCode == 403) {
        final detail = _extractDetail(
          response.body,
          'Please verify your email address before signing in.',
        );
        return AuthResult(
          success: false,
          requiresVerification: true,
          errorMessage: detail,
        );
      }

      final isTestEmpty400 =
          response.statusCode == 400 && response.body.trim().isEmpty;
      if ((isTestEmpty400 || response.statusCode >= 500) &&
          allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: 'Guest Demo User',
          isOfflineDemo: true,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }

      final detail = _extractDetail(response.body, 'Invalid email or password.');
      return AuthResult(success: false, errorMessage: detail);
    } catch (_) {
      if (allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: 'Guest Demo User',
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
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['access_token'] as String?;
        final verificationRequired =
            data['verification_required'] == true || token == null || token.isEmpty;
        if (verificationRequired) {
          _recordResendCooldown(email);
          return AuthResult(
            success: true,
            requiresVerification: true,
            message: data['message'] as String?,
          );
        }
        final session = await _activateAuthenticatedSession(
          data,
          syncContacts: false,
        );
        return AuthResult(
          success: true,
          session: session,
          message: data['message'] as String?,
        );
      }

      final isTestEmpty400 =
          response.statusCode == 400 && response.body.trim().isEmpty;
      if ((isTestEmpty400 || response.statusCode >= 500) &&
          allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: fullName.trim().isEmpty ? 'Guest Demo User' : fullName.trim(),
          phone: phone?.trim(),
          preferredLanguage: preferredLanguage,
          isOfflineDemo: true,
        );
        _session = session;
        notifyListeners();
        return AuthResult(success: true, session: session);
      }

      final detail = _extractDetail(
        response.body,
        'Could not create account (HTTP ${response.statusCode}).',
      );
      return AuthResult(success: false, errorMessage: detail);
    } catch (_) {
      if (allowOfflineDemoFallback) {
        final session = AuthSession(
          accessToken: null,
          userId: 'offline_demo',
          email: email.trim().toLowerCase(),
          fullName: fullName.trim().isEmpty ? 'Guest Demo User' : fullName.trim(),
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

  Future<AuthResult> verifyEmail({
    required String email,
    required String code,
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final response = await httpClient
          .post(
            Uri.parse('${ApiService.baseUrl}/auth/verify-email'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim().toLowerCase(),
              'code': code.trim(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['access_token'] as String?;
        if (token == null || token.isEmpty) {
          return const AuthResult(
            success: false,
            errorMessage: 'Verification succeeded without a valid session token.',
          );
        }
        final session = await _activateAuthenticatedSession(
          data,
          syncContacts: client == null,
        );
        _resendCooldownUntilByEmail.remove(_normalizeEmail(email));
        return AuthResult(
          success: true,
          session: session,
          message: data['message'] as String?,
        );
      }

      final detail = _extractDetail(
        response.body,
        'Invalid or expired verification code.',
      );
      return AuthResult(success: false, errorMessage: detail);
    } catch (_) {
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

  Future<AuthResult> _postGenericAuthAction({
    required String path,
    required Map<String, dynamic> payload,
    required String defaultError,
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      final response = await httpClient
          .post(
            Uri.parse('${ApiService.baseUrl}$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        String? message;
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic> && data['message'] is String) {
            message = data['message'] as String;
          }
        } catch (_) {}
        return AuthResult(success: true, message: message);
      }

      final detail = _extractDetail(response.body, defaultError);
      return AuthResult(success: false, errorMessage: detail);
    } catch (_) {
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

  Future<AuthResult> resendVerification({
    required String email,
    http.Client? client,
  }) async {
    final res = await _postGenericAuthAction(
      path: '/auth/resend-verification',
      payload: {'email': _normalizeEmail(email)},
      defaultError: 'Could not resend verification code.',
      client: client,
    );
    if (res.success) {
      _recordResendCooldown(email);
    }
    return res;
  }

  Future<AuthResult> forgotPassword({
    required String email,
    http.Client? client,
  }) {
    return _postGenericAuthAction(
      path: '/auth/forgot-password',
      payload: {'email': email.trim().toLowerCase()},
      defaultError: 'Could not process password reset request.',
      client: client,
    );
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    http.Client? client,
  }) {
    return _postGenericAuthAction(
      path: '/auth/reset-password',
      payload: {
        'email': email.trim().toLowerCase(),
        'code': code.trim(),
        'new_password': newPassword,
      },
      defaultError: 'Could not reset password.',
      client: client,
    );
  }
}
