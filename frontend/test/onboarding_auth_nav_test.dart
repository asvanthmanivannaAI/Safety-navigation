// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/screens/auth/login_screen.dart';
import 'package:saferoute_app/screens/auth/register_screen.dart';
import 'package:saferoute_app/screens/auth/verify_email_screen.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/welcome_screen.dart';
import 'package:saferoute_app/services/auth_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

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
  testWidgets('WelcomeScreen renders Clean & Premium layout, language slot, and Explore as Guest', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const WelcomeScreen(),
      ),
    );

    expect(find.byKey(const ValueKey('welcome_language_slot')), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('SafeRoute'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
    expect(find.text('Explore as Guest →'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('welcome_guest_btn')));
    await tester.tap(find.byKey(const ValueKey('welcome_guest_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(MainNavigation), findsOneWidget);
    expect(find.byKey(const ValueKey('main_bottom_navigation')), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('LoginScreen shows live backend status, validates inputs, authenticates online, and blocks offline fallback', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final onlineClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'access_token': 'jwt.login.ok',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'user': {
            'id': 'usr_login_1',
            'email': 'karthik@example.com',
            'full_name': 'Karthik R',
            'preferred_language': 'en',
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(
          httpClient: onlineClient,
          healthChecker: () async => {'success': true, 'data': {}},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('DEMO MODE AUTH'), findsNothing);
    expect(find.text('Local Demo Authentication'), findsNothing);

    // Invalid email + short password trigger validation errors
    await tester.enterText(find.byKey(const ValueKey('login_email_field')), 'invalid-email');
    await tester.enterText(find.byKey(const ValueKey('login_password_field')), '123');
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pump();

    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // Valid inputs authenticate and navigate to MainNavigation
    await tester.enterText(find.byKey(const ValueKey('login_email_field')), 'karthik@example.com');
    await tester.enterText(find.byKey(const ValueKey('login_password_field')), 'password123');
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(MainNavigation), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isTrue);
  });

  testWidgets('LoginScreen offline shows Backend Connection Required, blocks silent fallback, and offers Guest Mode', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final offlineClient = MockClient((_) async => throw const SocketException('offline'));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(
          httpClient: offlineClient,
          healthChecker: () async => {'success': false, 'error': 'offline'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login_offline_banner')), findsOneWidget);
    expect(find.text('Backend Connection Required'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('login_email_field')), 'karthik@example.com');
    await tester.enterText(find.byKey(const ValueKey('login_password_field')), 'password123');
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isFalse);

    ScaffoldMessenger.of(tester.element(find.byType(LoginScreen)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('login_guest_btn')));
    await tester.tap(find.byKey(const ValueKey('login_guest_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(MainNavigation), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isFalse);
  });

  testWidgets('RegisterScreen shows live backend status, enforces validation & terms, registers online, and supports Guest Mode offline', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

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
              'id': 'usr_reg_1',
              'email': 'asvanth@example.com',
              'full_name': 'Asvanth K',
              'phone': '+91 98765 43210',
              'preferred_language': 'en',
              'email_verified': false,
              'created_at': '2026-12-05T00:00:00Z',
            },
          }),
          201,
        );
      }
      return http.Response(
        jsonEncode({
          'access_token': 'jwt.reg.ok',
          'token_type': 'bearer',
          'expires_in_seconds': 3600,
          'verification_required': false,
          'user': {
            'id': 'usr_reg_1',
            'email': 'asvanth@example.com',
            'full_name': 'Asvanth K',
            'phone': '+91 98765 43210',
            'preferred_language': 'en',
            'email_verified': true,
            'created_at': '2026-12-05T00:00:00Z',
          },
        }),
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: RegisterScreen(
          httpClient: registerClient,
          healthChecker: () async => {'success': true, 'data': {}},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('DEMO MODE REGISTRATION'), findsNothing);
    expect(find.text('Local Demo Mode'), findsNothing);

    // Uncheck Terms & attempt submit -> shows SnackBar and stays on RegisterScreen
    await tester.ensureVisible(find.byKey(const ValueKey('register_terms_checkbox')));
    await tester.tap(find.byKey(const ValueKey('register_terms_checkbox')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('register_submit_btn')));
    await tester.pump();

    expect(find.text('Please accept the Terms of Service to continue.'), findsOneWidget);
    expect(find.byType(RegisterScreen), findsOneWidget);

    // Re-check Terms & fill valid fields -> navigates to VerifyEmailScreen without creating session
    await tester.tap(find.byKey(const ValueKey('register_terms_checkbox')));
    await tester.enterText(find.byKey(const ValueKey('register_name_field')), 'Asvanth K');
    await tester.enterText(find.byKey(const ValueKey('register_email_field')), 'asvanth@example.com');
    await tester.enterText(find.byKey(const ValueKey('register_phone_field')), '+91 98765 43210');
    await tester.enterText(find.byKey(const ValueKey('register_password_field')), 'password123');
    await tester.tap(find.byKey(const ValueKey('register_submit_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isFalse);

    // Enter 6-digit verification code -> authenticates and navigates to MainNavigation
    await tester.enterText(find.byKey(const ValueKey('verify_email_code_field')), '123456');
    await tester.tap(find.byKey(const ValueKey('verify_email_submit_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(MainNavigation), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isTrue);
  });

  testWidgets('RegisterScreen offline shows Backend Connection Required and supports Guest Mode', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final offlineClient = MockClient((_) async => throw const SocketException('offline'));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: RegisterScreen(
          httpClient: offlineClient,
          healthChecker: () async => {'success': false, 'error': 'offline'},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('register_offline_banner')), findsOneWidget);
    expect(find.text('Backend Connection Required'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('register_guest_btn')));
    await tester.tap(find.byKey(const ValueKey('register_guest_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(MainNavigation), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isFalse);
  });

  testWidgets('MainNavigation preserves IndexedStack and switches between all 4 destinations', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MainNavigation(),
      ),
    );

    final indexedStack = tester.widget<IndexedStack>(find.byType(IndexedStack));
    expect(indexedStack.index, 0);
    expect(indexedStack.children.length, 4);

    // Switch to SOS tab
    await tester.tap(find.text('SOS'));
    await tester.pump();
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 2);

    // Switch to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 3);
  });
}
