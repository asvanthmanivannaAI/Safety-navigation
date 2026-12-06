// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/screens/auth/forgot_password_screen.dart';
import 'package:saferoute_app/screens/auth/login_screen.dart';
import 'package:saferoute_app/screens/auth/verify_email_screen.dart';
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

  testWidgets('VerifyEmailScreen shows error on failed verification and enforces 60s resend cooldown', (WidgetTester tester) async {
    int resendCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/verify-email')) {
        return http.Response(
          jsonEncode({'detail': 'Invalid or expired verification code.'}),
          400,
        );
      }
      if (request.url.path.endsWith('/auth/resend-verification')) {
        resendCalls += 1;
        return http.Response(
          jsonEncode({
            'message':
                'If an unverified account exists for this email, a new verification code has been sent.',
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: VerifyEmailScreen(
          email: 'ananya@example.com',
          httpClient: client,
          initialCooldownSeconds: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Failed verification does not authenticate
    await tester.enterText(find.byKey(const ValueKey('verify_email_code_field')), '000000');
    await tester.tap(find.byKey(const ValueKey('verify_email_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('verify_email_status_banner')), findsOneWidget);
    expect(find.text('Invalid or expired verification code.'), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isFalse);

    // Resend starts 60s cooldown and blocks duplicate taps
    await tester.tap(find.byKey(const ValueKey('verify_email_resend_btn')));
    await tester.pump();
    expect(resendCalls, 1);
    expect(find.text('Resend in 60s'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verify_email_resend_btn')));
    await tester.pump(const Duration(seconds: 2));
    expect(resendCalls, 1);
    expect(find.text('Resend in 58s'), findsOneWidget);
  });

  testWidgets('LoginScreen handles HTTP 403 unverified account with Verify Email action', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final client = MockClient((request) async {
      expect(request.url.path, endsWith('/auth/login'));
      return http.Response(
        jsonEncode({'detail': 'Please verify your email address before signing in.'}),
        403,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(
          httpClient: client,
          healthChecker: () async => {'success': true, 'data': {}},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('login_email_field')), 'unverified@example.com');
    await tester.enterText(find.byKey(const ValueKey('login_password_field')), 'password123');
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Please verify your email address before signing in.'), findsOneWidget);
    expect(find.text('Verify Email'), findsOneWidget);

    await tester.tap(find.text('Verify Email'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(AuthService.instance.isAuthenticated, isFalse);
  });

  testWidgets('ForgotPasswordScreen calls forgot-password, enforces 8-char password, resets password, and returns to LoginScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final List<String> pathsCalled = [];
    final client = MockClient((request) async {
      pathsCalled.add(request.url.path);
      if (request.url.path.endsWith('/auth/forgot-password')) {
        return http.Response(
          jsonEncode({
            'message':
                'If an account exists for this email, a password reset code has been sent.',
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/reset-password')) {
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['email'], 'priya@example.com');
        expect(payload['code'], '654321');
        expect(payload['new_password'], 'NewStrongPass123!');
        return http.Response(
          jsonEncode({
            'message':
                'Password has been reset successfully. Please sign in with your new password.',
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(
          httpClient: client,
          healthChecker: () async => {'success': true, 'data': {}},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate from LoginScreen -> ForgotPasswordScreen
    await tester.tap(find.byKey(const ValueKey('login_forgot_password_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);

    // Step 1: request reset code
    await tester.enterText(find.byKey(const ValueKey('forgot_password_email_field')), 'priya@example.com');
    await tester.tap(find.byKey(const ValueKey('forgot_password_send_btn')));
    await tester.pumpAndSettle();

    expect(pathsCalled.last, endsWith('/auth/forgot-password'));
    expect(find.byKey(const ValueKey('reset_code_field')), findsOneWidget);

    // Step 2: short password (< 8 chars) is rejected client-side
    await tester.enterText(find.byKey(const ValueKey('reset_code_field')), '654321');
    await tester.enterText(find.byKey(const ValueKey('reset_new_password_field')), 'short7');
    await tester.enterText(find.byKey(const ValueKey('reset_confirm_password_field')), 'short7');
    await tester.tap(find.byKey(const ValueKey('reset_submit_btn')));
    await tester.pump();

    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    expect(pathsCalled.where((p) => p.endsWith('/auth/reset-password')), isEmpty);

    // Valid 8+ char password submits reset and returns to LoginScreen
    await tester.enterText(find.byKey(const ValueKey('reset_new_password_field')), 'NewStrongPass123!');
    await tester.enterText(find.byKey(const ValueKey('reset_confirm_password_field')), 'NewStrongPass123!');
    await tester.tap(find.byKey(const ValueKey('reset_submit_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(pathsCalled.last, endsWith('/auth/reset-password'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('AuthService tracks independent per-email resend cooldowns on register and resend', () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/register')) {
        return http.Response(
          jsonEncode({
            'access_token': null,
            'verification_required': true,
            'message': 'Check your email.',
            'user': {
              'id': 'usr_1',
              'email': 'first@example.com',
              'full_name': 'First User',
              'preferred_language': 'en',
              'email_verified': false,
            },
          }),
          201,
        );
      }
      if (request.url.path.endsWith('/auth/resend-verification')) {
        return http.Response(
          jsonEncode({'message': 'If an unverified account exists...'}),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    expect(
      AuthService.instance.remainingResendCooldownSeconds('first@example.com'),
      0,
    );

    final reg = await AuthService.instance.register(
      fullName: 'First User',
      email: 'First@Example.com',
      password: 'StrongPassword123!',
      client: client,
    );
    expect(reg.requiresVerification, isTrue);
    expect(
      AuthService.instance.remainingResendCooldownSeconds('  first@example.com '),
      inInclusiveRange(55, 60),
    );
    // Different email remains unaffected
    expect(
      AuthService.instance.remainingResendCooldownSeconds('second@example.com'),
      0,
    );

    final resent = await AuthService.instance.resendVerification(
      email: 'Second@Example.com',
      client: client,
    );
    expect(resent.success, isTrue);
    expect(
      AuthService.instance.remainingResendCooldownSeconds('second@example.com'),
      inInclusiveRange(55, 60),
    );
  });

  testWidgets('Reopening VerifyEmailScreen within 60s retains remaining cooldown', (WidgetTester tester) async {
    int resendCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/resend-verification')) {
        resendCalls += 1;
        return http.Response(
          jsonEncode({'message': 'Sent if eligible.'}),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: VerifyEmailScreen(
          email: 'reopen@example.com',
          httpClient: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('verify_email_resend_btn')));
    await tester.pump();
    expect(resendCalls, 1);
    expect(find.textContaining('Resend in '), findsOneWidget);

    // Recreate VerifyEmailScreen from scratch (e.g., user navigated back and reopened)
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: VerifyEmailScreen(
          email: '  REOPEN@example.com ',
          httpClient: client,
          initialCooldownSeconds: 0,
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Resend in '), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('verify_email_resend_btn')));
    await tester.pump();
    expect(resendCalls, 1);
  });

  testWidgets('ForgotPasswordScreen prevents reset API call when passwords do not match', (WidgetTester tester) async {
    int resetApiCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/forgot-password')) {
        return http.Response(jsonEncode({'message': 'Generic message.'}), 200);
      }
      if (request.url.path.endsWith('/auth/reset-password')) {
        resetApiCalls += 1;
        return http.Response(jsonEncode({'message': 'Done.'}), 200);
      }
      return http.Response('{}', 404);
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ForgotPasswordScreen(
          initialEmail: 'mismatch@example.com',
          httpClient: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('forgot_password_send_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('reset_code_field')), '123456');
    await tester.enterText(find.byKey(const ValueKey('reset_new_password_field')), 'ValidPass123!');
    await tester.enterText(find.byKey(const ValueKey('reset_confirm_password_field')), 'DifferentPass123!');
    await tester.tap(find.byKey(const ValueKey('reset_submit_btn')));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(resetApiCalls, 0);
  });

  testWidgets('Duplicate verify and reset submissions are blocked while request is pending', (WidgetTester tester) async {
    final verifyCompleter = Completer<http.Response>();
    int verifyCalls = 0;
    final verifyClient = MockClient((request) async {
      verifyCalls += 1;
      return verifyCompleter.future;
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: VerifyEmailScreen(
          email: 'dup@example.com',
          httpClient: verifyClient,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('verify_email_code_field')), '123456');
    await tester.tap(find.byKey(const ValueKey('verify_email_submit_btn')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('verify_email_submit_btn')));
    await tester.pump();

    expect(verifyCalls, 1);
    verifyCompleter.complete(
      http.Response(jsonEncode({'detail': 'Invalid code.'}), 400),
    );
    await tester.pumpAndSettle();

    final resetCompleter = Completer<http.Response>();
    int resetCalls = 0;
    final resetClient = MockClient((request) async {
      if (request.url.path.endsWith('/auth/forgot-password')) {
        return http.Response(jsonEncode({'message': 'Sent.'}), 200);
      }
      resetCalls += 1;
      return resetCompleter.future;
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ForgotPasswordScreen(
          initialEmail: 'dup@example.com',
          httpClient: resetClient,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('forgot_password_send_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('reset_code_field')), '123456');
    await tester.enterText(find.byKey(const ValueKey('reset_new_password_field')), 'StrongPass123!');
    await tester.enterText(find.byKey(const ValueKey('reset_confirm_password_field')), 'StrongPass123!');
    await tester.tap(find.byKey(const ValueKey('reset_submit_btn')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('reset_submit_btn')));
    await tester.pump();

    expect(resetCalls, 1);
    resetCompleter.complete(
      http.Response(jsonEncode({'detail': 'Expired.'}), 400),
    );
    await tester.pumpAndSettle();
  });
}
