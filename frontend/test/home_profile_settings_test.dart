// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute_app/screens/home_screen.dart';
import 'package:saferoute_app/screens/profile_screen.dart';
import 'package:saferoute_app/screens/settings_screen.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  testWidgets(
      'HomeScreen displays live API pill, honest sample overview, and navigation triggers without overflow',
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

    expect(find.text('Hello, Ananya 👋'), findsOneWidget);
    expect(find.text('API Connected'), findsOneWidget);
    expect(find.text('SAMPLE / MODEL INFO'), findsOneWidget);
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

    expect(find.text('DEMO PROFILE'), findsOneWidget);
    expect(find.text('Ananya Sharma'), findsOneWidget);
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
    expect(find.text('OFFLINE / LOCAL'), findsOneWidget);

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
  });
}
