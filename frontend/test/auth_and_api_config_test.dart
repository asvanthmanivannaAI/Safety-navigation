import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saferoute_app/services/api_service.dart';
import 'package:saferoute_app/services/auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.clearSession();
  });

  tearDown(() {
    ApiService.setBaseUrlOverride(null);
    AuthService.instance.clearSession();
  });

  test('ApiService respects runtime baseUrl override and strips trailing slashes', () {
    ApiService.setBaseUrlOverride('https://api.saferoute.example/api/v1///');
    expect(ApiService.baseUrl, 'https://api.saferoute.example/api/v1');

    ApiService.setBaseUrlOverride(null);
    expect(
      ApiService.baseUrl,
      'https://saferoute-backend-0bz1.onrender.com/api/v1',
    );
  });

  test('ApiService persists and restores runtime baseUrl override via SharedPreferences', () async {
    await ApiService.saveBaseUrlOverride('http://192.168.23.5:8000/api/v1///');
    expect(ApiService.baseUrl, 'http://192.168.23.5:8000/api/v1');

    ApiService.setBaseUrlOverride(null);
    await ApiService.loadSavedBaseUrlOverride();
    expect(ApiService.baseUrl, 'http://192.168.23.5:8000/api/v1');

    await ApiService.saveBaseUrlOverride(null);
    expect(ApiService.baseUrl, ApiService.defaultBaseUrl);
  });

  test('AuthService.login stores JWT session on 200 and rejects 401 honestly', () async {
    final okClient = MockClient((request) async {
      expect(request.url.path, endsWith('/auth/login'));
      return http.Response(
        jsonEncode({
          'access_token': 'jwt.token.value',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_123',
            'email': 'ananya@example.com',
            'full_name': 'Ananya Krishnan',
            'phone': '+919876543210',
            'preferred_language': 'ta',
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });

    final ok = await AuthService.instance.login(
      email: 'ananya@example.com',
      password: 'password123',
      client: okClient,
    );
    expect(ok.success, isTrue);
    expect(ok.session?.isOfflineDemo, isFalse);
    expect(ok.session?.accessToken, 'jwt.token.value');
    expect(AuthService.instance.isAuthenticated, isTrue);

    final badClient = MockClient((_) async {
      return http.Response(
        jsonEncode({'detail': 'Invalid email or password.'}),
        401,
      );
    });
    final bad = await AuthService.instance.login(
      email: 'ananya@example.com',
      password: 'wrong',
      client: badClient,
    );
    expect(bad.success, isFalse);
    expect(bad.errorMessage, 'Invalid email or password.');
  });

  test('AuthService.register handles 409 duplicate email without falling back', () async {
    final conflictClient = MockClient((_) async {
      return http.Response(
        jsonEncode({'detail': 'An account with this email already exists.'}),
        409,
      );
    });
    final res = await AuthService.instance.register(
      fullName: 'Ananya',
      email: 'ananya@example.com',
      password: 'StrongPassword123',
      client: conflictClient,
    );
    expect(res.success, isFalse);
    expect(res.errorMessage, contains('already exists'));
  });

  test('AuthService.register requiring verification does not create a session until verifyEmail succeeds, restoreSession loads it, fetchProfile updates it, and logout clears it', () async {
    final registerClient = MockClient((request) async {
      if (request.url.path.endsWith('/auth/register')) {
        return http.Response(
          jsonEncode({
            'access_token': null,
            'token_type': 'bearer',
            'expires_in_seconds': 0,
            'verification_required': true,
            'email_sent': true,
            'message': 'Account created. Check your email for the 6-digit verification code.',
            'user': {
              'id': 'usr_asvanth',
              'email': 'asvanth@example.com',
              'full_name': 'Asvanth Kumar',
              'phone': '+91 90000 12345',
              'preferred_language': 'en',
              'email_verified': false,
              'created_at': '2026-12-05T00:00:00Z',
            },
          }),
          201,
        );
      }
      expect(request.url.path, endsWith('/auth/verify-email'));
      return http.Response(
        jsonEncode({
          'access_token': 'reg.jwt.token',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'verification_required': false,
          'user': {
            'id': 'usr_asvanth',
            'email': 'asvanth@example.com',
            'full_name': 'Asvanth Kumar',
            'phone': '+91 90000 12345',
            'preferred_language': 'en',
            'email_verified': true,
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });

    final reg = await AuthService.instance.register(
      fullName: 'Asvanth Kumar',
      email: 'asvanth@example.com',
      phone: '+91 90000 12345',
      password: 'SuperSecretPassword123',
      client: registerClient,
    );
    expect(reg.success, isTrue);
    expect(reg.requiresVerification, isTrue);
    expect(reg.session, isNull);
    expect(AuthService.instance.isAuthenticated, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('saferoute_auth_session_v1'), isNull);

    final verified = await AuthService.instance.verifyEmail(
      email: 'asvanth@example.com',
      code: '123456',
      client: registerClient,
    );
    expect(verified.success, isTrue);
    expect(verified.isOfflineDemo, isFalse);
    expect(AuthService.instance.isAuthenticated, isTrue);
    expect(AuthService.instance.currentSession?.fullName, 'Asvanth Kumar');
    expect(AuthService.instance.currentSession?.firstName, 'Asvanth');
    expect(AuthService.instance.currentSession?.initials, 'AK');

    final storedRaw = prefs.getString('saferoute_auth_session_v1');
    expect(storedRaw, isNotNull);
    expect(storedRaw, contains('Asvanth Kumar'));
    expect(storedRaw, isNot(contains('SuperSecretPassword123')));

    // Clear memory & simulate fresh startup by re-seeding prefs and calling restoreSession
    await AuthService.instance.logout();
    await prefs.setString('saferoute_auth_session_v1', storedRaw!);
    await AuthService.instance.restoreSession();
    expect(AuthService.instance.isAuthenticated, isTrue);
    expect(AuthService.instance.currentSession?.email, 'asvanth@example.com');
    expect(AuthService.instance.currentSession?.fullName, 'Asvanth Kumar');

    // fetchProfile updates session from GET /profile/me
    final profileClient = MockClient((request) async {
      expect(request.url.path, endsWith('/profile/me'));
      expect(request.headers['Authorization'], 'Bearer reg.jwt.token');
      return http.Response(
        jsonEncode({
          'user': {
            'id': 'usr_asvanth',
            'email': 'asvanth@example.com',
            'full_name': 'Asvanth K.',
            'phone': null,
            'preferred_language': 'ta',
            'created_at': '2026-12-05T00:00:00Z',
          },
          'contacts': [],
          'preferences': {},
          'route_history': [],
        }),
        200,
      );
    });

    final fetched = await AuthService.instance.fetchProfile(client: profileClient);
    expect(fetched.success, isTrue);
    expect(AuthService.instance.currentSession?.fullName, 'Asvanth K.');
    expect(AuthService.instance.currentSession?.phone, isNull);

    // 401 logs out cleanly
    final expiredClient = MockClient((_) async => http.Response('{"detail":"Expired"}', 401));
    final expired = await AuthService.instance.fetchProfile(client: expiredClient);
    expect(expired.success, isFalse);
    expect(AuthService.instance.isAuthenticated, isFalse);
    expect(AuthService.instance.currentSession, isNull);
    expect(prefs.getString('saferoute_auth_session_v1'), isNull);
  });
}
