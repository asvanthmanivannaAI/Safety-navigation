import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/main.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/profile_screen.dart';
import 'package:saferoute_app/screens/welcome_screen.dart';
import 'package:saferoute_app/services/ai_assistant_service.dart';
import 'package:saferoute_app/services/auth_service.dart';
import 'package:saferoute_app/services/community_reports_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/services/sos_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.clearSession();
    EmergencyContactsService.instance.clearForLogout();
    CommunityReportsService.clearSessionCache();
    AiAssistantService.session.clearSession();
  });

  tearDown(() {
    AuthService.instance.clearSession();
    EmergencyContactsService.instance.clearForLogout();
    CommunityReportsService.clearSessionCache();
    AiAssistantService.session.clearSession();
  });

  test('Guest -> Account A -> Logout -> Account B -> Logout -> Guest preserves Mom & Priya in Guest and isolates accounts & caches', () async {
    // 1. Start in Guest Mode
    await EmergencyContactsService.instance.setAuthContext(
      userId: null,
      isOfflineDemo: false,
      syncFromBackend: false,
    );
    expect(
      EmergencyContactsService.instance.contacts.map((c) => c.name),
      containsAll(['Mom (Rajeshwari)', 'Priya (Best Friend)']),
    );

    // Populate guest AI session consent + history and guest report cache
    AiAssistantService.session.setNearbyHelpOptIn(
      enabled: true,
      consentConfirmed: true,
    );
    await AiAssistantService.session.sendMessage('Guest question');
    expect(AiAssistantService.session.history, isNotEmpty);
    CommunityReportsService.resetLocalStore(includeDemo: true);

    // 2. Log in as Account A
    final loginAClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'token_user_A',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_A',
            'email': 'a@example.com',
            'full_name': 'Alice A',
            'phone': '+91 91111 00001',
            'preferred_language': 'en',
            'created_at': '2026-12-06T00:00:00Z',
          },
        }),
        200,
      );
    });
    final resA = await AuthService.instance.login(
      email: 'a@example.com',
      password: 'Password123',
      client: loginAClient,
    );
    expect(resA.success, isTrue);

    // Account A must NOT inherit guest Mom/Priya, AI history, or consent
    expect(EmergencyContactsService.instance.contacts, isEmpty);
    expect(AiAssistantService.session.history, isEmpty);
    expect(AiAssistantService.session.includeNearbyHelp, isFalse);

    // Load Account A's backend contacts via fetchProfile
    final profileAClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer token_user_A');
      return http.Response(
        jsonEncode({
          'user': {
            'id': 'usr_A',
            'email': 'a@example.com',
            'full_name': 'Alice A',
            'phone': '+91 91111 00001',
            'preferred_language': 'en',
            'created_at': '2026-12-06T00:00:00Z',
          },
          'contacts': [
            {
              'id': 'cnt_a1',
              'name': 'Alice Contact',
              'phone': '+91 90001 11111',
              'relation': 'Sister',
              'is_primary': true,
              'created_at': '2026-12-06T00:00:00Z',
            },
          ],
          'preferences': {},
          'route_history': [],
        }),
        200,
      );
    });
    await AuthService.instance.fetchProfile(client: profileAClient);
    expect(EmergencyContactsService.instance.contacts.single.name, 'Alice Contact');

    // 3. Logout -> Account B
    await AuthService.instance.logout();
    expect(EmergencyContactsService.instance.contacts, isEmpty);

    final loginBClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'token_user_B',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_B',
            'email': 'b@example.com',
            'full_name': 'Bhavna B',
            'preferred_language': 'en',
            'created_at': '2026-12-06T00:00:00Z',
          },
        }),
        200,
      );
    });
    await AuthService.instance.login(
      email: 'b@example.com',
      password: 'Password123',
      client: loginBClient,
    );
    expect(EmergencyContactsService.instance.contacts, isEmpty);

    // 4. Logout -> Guest: Mom & Priya remain intact in Guest Mode
    await AuthService.instance.logout();
    await EmergencyContactsService.instance.setAuthContext(
      userId: null,
      isOfflineDemo: false,
      syncFromBackend: false,
    );
    expect(
      EmergencyContactsService.instance.contacts.map((c) => c.name),
      containsAll(['Mom (Rajeshwari)', 'Priya (Best Friend)']),
    );
  });

  test('SOS requests include Bearer token when authenticated and omit it in Guest Mode', () async {
    final capturedAuthHeaders = <String?>[];
    final sosClient = MockClient((request) async {
      capturedAuthHeaders.add(request.headers['Authorization']);
      if (request.url.path.endsWith('/sos/trigger')) {
        return http.Response(
          jsonEncode({
            'alert_id': 'sos-test-1',
            'status': 'demo_only',
            'status_label': 'Demo Only',
            'is_demo_mode': true,
            'emergency_services_notified': false,
            'include_location': false,
            'prepared_message': 'Help',
            'contact_statuses': [],
            'honest_notice': 'Notice',
            'created_at': '2026-12-06T00:00:00Z',
            'updated_at': '2026-12-06T00:00:00Z',
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'status': 'ok'}), 200);
    });

    const contact = EmergencyContact(
      id: 'c1',
      name: 'Trusted',
      phone: '+91 98765 00000',
    );

    // Guest SOS -> no Authorization header
    final guestState = await SosService.triggerSosAlert(
      userName: 'SafeRoute User',
      location: const LatLng(12.9716, 77.5946),
      includeLocation: false,
      contacts: const [contact],
      explicitConsentConfirmed: true,
      client: sosClient,
    );
    expect(capturedAuthHeaders.last, isNull);

    // Authenticated SOS -> includes Bearer token across trigger, handoff, and cancel/stop
    final loginClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'sos.jwt.token',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_sos',
            'email': 'sos@example.com',
            'full_name': 'SOS User',
            'preferred_language': 'en',
            'created_at': '2026-12-06T00:00:00Z',
          },
        }),
        200,
      );
    });
    await AuthService.instance.login(
      email: 'sos@example.com',
      password: 'Password123',
      client: loginClient,
    );

    final authState = await SosService.triggerSosAlert(
      userName: 'SOS User',
      location: const LatLng(12.9716, 77.5946),
      includeLocation: false,
      contacts: const [contact],
      explicitConsentConfirmed: true,
      client: sosClient,
    );
    expect(capturedAuthHeaders.last, 'Bearer sos.jwt.token');

    await SosService.recordDeviceHandoff(
      current: authState.copyWith(alertId: guestState.alertId),
      channel: 'device_sms',
      client: sosClient,
    );
    expect(capturedAuthHeaders.last, 'Bearer sos.jwt.token');

    await SosService.cancelOrStopAlert(
      current: authState.copyWith(alertId: guestState.alertId),
      stop: true,
      client: sosClient,
    );
    expect(capturedAuthHeaders.last, 'Bearer sos.jwt.token');
  });

  testWidgets('Restored authenticated session opens MainNavigation directly and Welcome Guest clears any active session', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'saferoute_auth_session_v1',
      jsonEncode({
        'access_token': 'restored.jwt.token',
        'user_id': 'usr_restored',
        'email': 'restored@example.com',
        'full_name': 'Restored User',
        'phone': '+91 99999 88888',
        'preferred_language': 'en',
      }),
    );

    await AuthService.instance.restoreSession();
    expect(AuthService.instance.isAuthenticated, isTrue);

    await tester.pumpWidget(const SafeRouteApp());
    await tester.pump();
    expect(find.byType(MainNavigation), findsOneWidget);

    // If WelcomeScreen is shown while a session exists, Explore as Guest clears it
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const WelcomeScreen(),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('welcome_guest_btn')));
    await tester.tap(find.byKey(const ValueKey('welcome_guest_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(AuthService.instance.isAuthenticated, isFalse);
    expect(AuthService.instance.currentSession, isNull);
    expect(find.byType(MainNavigation), findsOneWidget);
  });

  testWidgets('ProfileScreen offers Sign In in Guest Mode and refreshes profile automatically on login', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final profileClient = MockClient((request) async {
      if (request.url.path.endsWith('/profile/me')) {
        return http.Response(
          jsonEncode({
            'user': {
              'id': 'usr_prof',
              'email': 'prof@example.com',
              'full_name': 'Priya R',
              'phone': '+91 98765 44444',
              'preferred_language': 'en',
              'created_at': '2026-12-06T00:00:00Z',
            },
            'contacts': [],
            'preferences': {},
            'route_history': [],
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'access_token': 'prof.jwt.token',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_prof',
            'email': 'prof@example.com',
            'full_name': 'Priya R',
            'phone': '+91 98765 44444',
            'preferred_language': 'en',
            'created_at': '2026-12-06T00:00:00Z',
          },
        }),
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ProfileScreen(
          contactsService: EmergencyContactsService.forTest(),
          httpClient: profileClient,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('GUEST MODE'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_guest_signin_btn')), findsOneWidget);

    await AuthService.instance.login(
      email: 'prof@example.com',
      password: 'Password123',
      client: profileClient,
    );
    await tester.pumpAndSettle();

    expect(find.text('AUTHENTICATED'), findsOneWidget);
    expect(find.text('Priya R'), findsOneWidget);
    expect(find.text('prof@example.com'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile_guest_signin_btn')), findsNothing);
  });
}
