// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/screens/developer_settings_screen.dart';
import 'package:saferoute_app/screens/home_screen.dart';
import 'package:saferoute_app/screens/profile_screen.dart';
import 'package:saferoute_app/screens/settings_screen.dart';
import 'package:saferoute_app/services/api_service.dart';
import 'package:saferoute_app/services/auth_service.dart';
import 'package:saferoute_app/services/developer_mode_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.clearSession();
    DeveloperModeService.instance.resetForTest();
    ApiService.setBaseUrlOverride(null);
  });

  tearDown(() {
    AuthService.instance.clearSession();
    DeveloperModeService.instance.resetForTest();
    ApiService.setBaseUrlOverride(null);
  });

  testWidgets(
      'HomeScreen displays live API pill, guest greeting when unauthenticated, and navigation triggers without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    int? selectedTab;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: HomeScreen(
            onNavigateToTab: (idx) => selectedTab = idx,
            healthChecker: () async => {'success': true, 'data': {}},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Hello, Guest 👋'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('SAFETY OVERVIEW'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.text('Search safe destination...'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home_sos_banner')));
    await tester.pump();
    expect(selectedTab, 2);

    await tester.tap(find.byKey(const ValueKey('home_search_card')));
    await tester.pump();
    expect(selectedTab, 1);

    await tester.tap(find.byKey(const ValueKey('home_settings_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets(
      'ProfileScreen identifies demo profile, manages trusted contacts, and opens SettingsScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final contactsService = EmergencyContactsService.forTest();
    final initialCount = contactsService.contacts.length;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ProfileScreen(contactsService: contactsService),
      ),
    );
    await tester.pump();

    expect(find.text('GUEST MODE'), findsOneWidget);
    expect(find.text('Guest User'), findsOneWidget);
    expect(find.text('Trusted Emergency Contacts'), findsOneWidget);

    // Add a trusted contact using existing AddTrustedContactDialog ValueKeys
    await tester.tap(find.text('Add Contact'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('sos_add_contact_name')),
      'Sister Priya',
    );
    await tester.enterText(
      find.byKey(const ValueKey('sos_add_contact_phone')),
      '+91 98765 33333',
    );
    await tester.tap(find.byKey(const ValueKey('sos_add_contact_save')));
    await tester.pumpAndSettle();

    expect(contactsService.contacts.length, initialCount + 1);
    expect(find.text('Sister Priya'), findsOneWidget);

    // Delete the newly added contact
    final added = contactsService.contacts.last;
    await tester.ensureVisible(
      find.byKey(ValueKey('profile_contact_delete_${added.id}')),
    );
    await tester.tap(
      find.byKey(ValueKey('profile_contact_delete_${added.id}')),
    );
    await tester.pump();
    expect(contactsService.contacts.length, initialCount);

    // Open Settings screen
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_open_settings_card')),
    );
    await tester.tap(
      find.byKey(const ValueKey('profile_open_settings_card')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets(
      'SettingsScreen displays language slot, honest preference scope, backend status, and Satellite PoC entry',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SettingsScreen(
          healthChecker: () async => {'success': false, 'error': 'Offline'},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Language & Region'), findsOneWidget);
    expect(find.text('App Language'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('Preference Scope Disclosure'), findsOneWidget);
    expect(find.text('OFFLINE'), findsOneWidget);

    // Tapping language entry opens the interactive language selector sheet
    await tester.tap(find.byKey(const ValueKey('settings_language_card')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('language_selector_sheet')),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Toggle preview switch
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_shake_switch')),
    );
    await tester.tap(find.byKey(const ValueKey('settings_shake_switch')));
    await tester.pump();
    expect(SettingsPreviewState.shakeShortcutPreview, isTrue);

    // Isolated Satellite PoC launcher remains accessible
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_open_satellite_poc_btn')),
    );
    expect(
      find.byKey(const ValueKey('settings_open_satellite_poc_btn')),
      findsOneWidget,
    );

    // Normal users cannot see backend URL configuration or Developer Settings
    expect(find.byKey(const ValueKey('dev_backend_url_field')), findsNothing);
    expect(
      find.byKey(const ValueKey('settings_developer_options_tile')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('settings_test_connection_btn')),
      findsOneWidget,
    );
    expect(find.text('OFFLINE'), findsOneWidget);

    // Seven taps on App Version activate Developer Mode
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_app_version_tile')),
    );
    for (int i = 0; i < 7; i++) {
      await tester.tap(find.byKey(const ValueKey('settings_app_version_tile')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(DeveloperModeService.instance.isEnabled, isTrue);

    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_developer_options_tile')),
    );
    expect(
      find.byKey(const ValueKey('settings_developer_options_tile')),
      findsOneWidget,
    );

    // Open Developer Settings, change and reset backend URL
    await tester.tap(
      find.byKey(const ValueKey('settings_developer_options_tile')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DeveloperSettingsScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('dev_backend_url_field')),
      'http://192.168.23.5:8000/api/v1',
    );
    await tester.tap(find.byKey(const ValueKey('dev_save_backend_url_btn')));
    await tester.pumpAndSettle();
    expect(ApiService.baseUrl, 'http://192.168.23.5:8000/api/v1');

    await tester.tap(find.byKey(const ValueKey('dev_reset_backend_url_btn')));
    await tester.pumpAndSettle();
    expect(
      ApiService.baseUrl,
      'https://saferoute-backend-0bz1.onrender.com/api/v1',
    );
  });

  testWidgets(
      'HomeScreen and ProfileScreen display authenticated user details, AUTHENTICATED badge, and clear session on logout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final loginClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'real.jwt.token',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_karthik',
            'email': 'karthik@example.com',
            'full_name': 'Karthik Subramanian',
            'phone': '+91 91234 56789',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });

    await AuthService.instance.login(
      email: 'karthik@example.com',
      password: 'Password123',
      client: loginClient,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: HomeScreen(
          healthChecker: () async => {'success': true, 'data': {}},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Hello, Karthik 👋'), findsOneWidget);
    expect(find.text('Hello, Ananya 👋'), findsNothing);

    final profileClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'user': {
            'id': 'usr_karthik',
            'email': 'karthik@example.com',
            'full_name': 'Karthik Subramanian',
            'phone': null,
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
          'contacts': [],
          'preferences': {},
          'route_history': [],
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
    await tester.pumpAndSettle();

    expect(find.text('AUTHENTICATED'), findsOneWidget);
    expect(find.text('KS'), findsOneWidget);
    expect(find.text('Karthik Subramanian'), findsOneWidget);
    expect(find.text('karthik@example.com'), findsOneWidget);
    expect(find.text('No phone number added'), findsOneWidget);
    expect(find.text('Ananya Sharma'), findsNothing);

    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_logout_btn')),
    );
    await tester.tap(find.byKey(const ValueKey('profile_logout_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(AuthService.instance.isAuthenticated, isFalse);
    expect(AuthService.instance.currentSession, isNull);
  });
}
