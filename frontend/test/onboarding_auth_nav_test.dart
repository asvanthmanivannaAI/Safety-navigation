// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute_app/screens/auth/login_screen.dart';
import 'package:saferoute_app/screens/auth/register_screen.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/welcome_screen.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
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

  testWidgets('LoginScreen displays Demo Mode disclosure and preserves email/password validation', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );

    expect(find.text('DEMO MODE AUTH'), findsOneWidget);
    expect(find.text('Local Demo Authentication'), findsOneWidget);

    // Invalid email + short password trigger validation errors
    await tester.enterText(find.byKey(const ValueKey('login_email_field')), 'invalid-email');
    await tester.enterText(find.byKey(const ValueKey('login_password_field')), '123');
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pump();

    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // Valid inputs navigate to MainNavigation after simulated 600ms delay
    await tester.enterText(find.byKey(const ValueKey('login_email_field')), 'ananya@example.com');
    await tester.enterText(find.byKey(const ValueKey('login_password_field')), 'password123');
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(MainNavigation), findsOneWidget);
  });

  testWidgets('RegisterScreen displays Demo Mode disclosure, enforces validation & terms, and navigates', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const RegisterScreen(),
      ),
    );

    expect(find.text('DEMO MODE REGISTRATION'), findsOneWidget);
    expect(find.text('Local Demo Mode'), findsOneWidget);

    // Uncheck Terms & attempt submit -> shows SnackBar and stays on RegisterScreen
    await tester.ensureVisible(find.byKey(const ValueKey('register_terms_checkbox')));
    await tester.tap(find.byKey(const ValueKey('register_terms_checkbox')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('register_submit_btn')));
    await tester.pump();

    expect(find.text('Please accept the Terms of Service to continue.'), findsOneWidget);
    expect(find.byType(RegisterScreen), findsOneWidget);

    // Re-check Terms & fill valid fields
    await tester.tap(find.byKey(const ValueKey('register_terms_checkbox')));
    await tester.enterText(find.byKey(const ValueKey('register_name_field')), 'Ananya Sharma');
    await tester.enterText(find.byKey(const ValueKey('register_email_field')), 'ananya@example.com');
    await tester.enterText(find.byKey(const ValueKey('register_phone_field')), '+91 98765 43210');
    await tester.enterText(find.byKey(const ValueKey('register_password_field')), 'password123');
    await tester.tap(find.byKey(const ValueKey('register_submit_btn')));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(MainNavigation), findsOneWidget);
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
