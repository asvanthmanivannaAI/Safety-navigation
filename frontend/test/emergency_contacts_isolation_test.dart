import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/services/auth_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.clearSession();
    EmergencyContactsService.instance.clearForLogout();
  });

  tearDown(() {
    AuthService.instance.clearSession();
    EmergencyContactsService.instance.clearForLogout();
  });

  test('New authenticated account starts with empty emergency contact list (no Mom or Priya)', () async {
    final registerClient = MockClient((request) async {
      expect(request.url.path, endsWith('/auth/register'));
      return http.Response(
        jsonEncode({
          'access_token': 'token_new_user',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_new_01',
            'email': 'newuser@example.com',
            'full_name': 'New User',
            'phone': '+91 90000 00001',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        201,
      );
    });

    final reg = await AuthService.instance.register(
      fullName: 'New User',
      email: 'newuser@example.com',
      password: 'Password123',
      client: registerClient,
    );

    expect(reg.success, isTrue);
    expect(EmergencyContactsService.instance.isAuthenticatedMode, isTrue);
    expect(EmergencyContactsService.instance.scopeKey, 'user_usr_new_01');
    expect(EmergencyContactsService.instance.contacts, isEmpty);
  });

  test('Existing authenticated account loads only its own contacts from GET /profile/me', () async {
    final loginClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'token_existing',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_existing_01',
            'email': 'existing@example.com',
            'full_name': 'Existing User',
            'phone': '+91 90000 00002',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });

    await AuthService.instance.login(
      email: 'existing@example.com',
      password: 'Password123',
      client: loginClient,
    );

    final profileClient = MockClient((request) async {
      expect(request.url.path, endsWith('/profile/me'));
      expect(request.headers['Authorization'], 'Bearer token_existing');
      return http.Response(
        jsonEncode({
          'user': {
            'id': 'usr_existing_01',
            'email': 'existing@example.com',
            'full_name': 'Existing User',
            'phone': '+91 90000 00002',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
          'contacts': [
            {
              'id': 'cnt_1',
              'name': 'Brother Arjun',
              'phone': '+91 98888 77777',
              'relation': 'Brother',
              'is_primary': true,
              'created_at': '2026-12-05T00:00:00Z',
            },
          ],
          'preferences': {},
          'route_history': [],
        }),
        200,
      );
    });

    final profileRes =
        await AuthService.instance.fetchProfile(client: profileClient);
    expect(profileRes.success, isTrue);
    expect(EmergencyContactsService.instance.contacts.length, 1);
    expect(EmergencyContactsService.instance.contacts.first.name, 'Brother Arjun');
  });

  test('Guest mode has separate demo contacts that never enter authenticated accounts', () async {
    await EmergencyContactsService.instance.setAuthContext(
      userId: null,
      isOfflineDemo: false,
      syncFromBackend: false,
    );
    expect(EmergencyContactsService.instance.isAuthenticatedMode, isFalse);
    expect(EmergencyContactsService.instance.scopeKey, 'guest');
    expect(
      EmergencyContactsService.instance.contacts.map((c) => c.name),
      containsAll(['Mom (Rajeshwari)', 'Priya (Best Friend)']),
    );

    final loginClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'token_real_user',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_real_99',
            'email': 'real@example.com',
            'full_name': 'Real User',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });
    await AuthService.instance.login(
      email: 'real@example.com',
      password: 'Password123',
      client: loginClient,
    );

    expect(EmergencyContactsService.instance.isAuthenticatedMode, isTrue);
    expect(EmergencyContactsService.instance.contacts, isEmpty);
  });

  test('Logout clears active user contact data from memory and switching users isolates contacts', () async {
    final svc = EmergencyContactsService.forTest(
      userId: 'usr_A',
      accessToken: 'tok_A',
      initialContacts: const [
        EmergencyContact(
          id: 'c_a1',
          name: 'User A Contact',
          phone: '+91 91111 11111',
        ),
      ],
    );
    expect(svc.contacts.single.name, 'User A Contact');

    svc.clearForLogout();
    expect(svc.contacts, isEmpty);
    expect(svc.isAuthenticatedMode, isFalse);

    final userBClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer tok_B');
      return http.Response(
        jsonEncode({
          'user': {
            'id': 'usr_B',
            'email': 'b@example.com',
            'full_name': 'User B',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
          'contacts': [
            {
              'id': 'c_b1',
              'name': 'User B Contact',
              'phone': '+91 92222 22222',
              'relation': 'Friend',
              'is_primary': true,
              'created_at': '2026-12-05T00:00:00Z',
            },
          ],
          'preferences': {},
          'route_history': [],
        }),
        200,
      );
    });

    await svc.setAuthContext(
      userId: 'usr_B',
      accessToken: 'tok_B',
      syncFromBackend: true,
      client: userBClient,
    );
    expect(svc.contacts.length, 1);
    expect(svc.contacts.single.name, 'User B Contact');
  });

  test('Authenticated addContact syncs via PUT /profile/contacts and preserves local contact on network failure', () async {
    int putCalls = 0;
    final syncClient = MockClient((request) async {
      if (request.method == 'PUT' && request.url.path.endsWith('/profile/contacts')) {
        putCalls++;
        expect(request.headers['Authorization'], 'Bearer tok_sync');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final items = body['contacts'] as List<dynamic>;
        expect(items.length, 1);
        expect((items.first as Map<String, dynamic>)['name'], 'Dad');
        return http.Response(
          jsonEncode([
            {
              'id': 'srv_dad_1',
              'name': 'Dad',
              'phone': '+91 93333 33333',
              'relation': 'Parent',
              'is_primary': true,
              'created_at': '2026-12-05T00:00:00Z',
            },
          ]),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final svc = EmergencyContactsService.forTest(
      userId: 'usr_sync',
      accessToken: 'tok_sync',
      client: syncClient,
    );
    await svc.addContact(
      name: 'Dad',
      phone: '+91 93333 33333',
      relation: 'Parent',
    );
    expect(putCalls, 1);
    expect(svc.hasPendingSync, isFalse);
    expect(svc.contacts.single.id, 'srv_dad_1');

    // Offline / 500 failure must keep local contact without silently overwriting
    final failingClient = MockClient((_) async => http.Response('Server error', 500));
    await svc.addContact(
      name: 'Sister',
      phone: '+91 94444 44444',
      client: failingClient,
    );
    expect(svc.hasPendingSync, isTrue);
    expect(svc.contacts.length, 2);
    expect(svc.contacts.last.name, 'Sister');

    // Subsequent backend GET /profile/me must NOT overwrite pending local contact
    await svc.applyBackendContacts([
      {
        'id': 'srv_dad_1',
        'name': 'Dad',
        'phone': '+91 93333 33333',
        'relation': 'Parent',
      },
    ]);
    expect(svc.contacts.length, 2);
  });
}
