import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saferoute_app/services/api_service.dart';
import 'package:saferoute_app/services/auth_service.dart';

void main() {
  tearDown(() {
    ApiService.setBaseUrlOverride(null);
    AuthService.instance.clearSession();
  });

  test('ApiService respects runtime baseUrl override and strips trailing slashes', () {
    ApiService.setBaseUrlOverride('https://api.saferoute.example/api/v1///');
    expect(ApiService.baseUrl, 'https://api.saferoute.example/api/v1');

    ApiService.setBaseUrlOverride(null);
    expect(ApiService.baseUrl.endsWith('/api/v1'), isTrue);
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
}
