// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

import 'package:saferoute_app/screens/sos_screen.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  testWidgets(
      'SosScreen Clean & Premium layout handles text scaling, siren indicator, and empty-contact guard without requesting GPS',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final contactsService = EmergencyContactsService.forTest();
    // Unselect all contacts
    for (final c in contactsService.contacts) {
      if (c.isSelected) {
        contactsService.toggleSelection(c.id);
      }
    }

    bool gpsCalled = false;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: SosScreen(
            contactsService: contactsService,
            locationFetcher: () async {
              gpsCalled = true;
              return LocationResult.failure(
                'Denied',
                LocationErrorType.permissionDenied,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Emergency SOS Center'), findsOneWidget);
    expect(find.text('READY'), findsOneWidget);

    // Tapping SOS with zero contacts selected blocks before GPS acquisition
    await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
    await tester.pump();
    expect(gpsCalled, isFalse);
    expect(
      find.textContaining('Select or add at least 1 trusted emergency contact'),
      findsOneWidget,
    );

    // Toggle siren deterrent switch shows armed pill honestly
    await tester.ensureVisible(find.byKey(const ValueKey('sos_siren_switch')));
    await tester.tap(find.byKey(const ValueKey('sos_siren_switch')));
    await tester.pump();
    expect(find.text('SIREN INDICATOR ARMED'), findsOneWidget);
  });

  testWidgets(
      'Confirm Emergency SOS dialog allows excluding GPS coordinates and confirms hotline dialer explicitly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    final contactsService = EmergencyContactsService.forTest();
    String? dialedNumber;

    final mockClient = MockClient((request) async {
      final decoded = jsonDecode(request.body) as Map<String, dynamic>;
      expect(decoded['include_location'], false);
      expect(decoded['explicit_consent_confirmed'], true);
      return http.Response(
        jsonEncode({
          'alert_id': 'sos-noloc',
          'status': 'demo_only',
          'status_label': 'Demo Only (Without GPS)',
          'is_demo_mode': true,
          'emergency_services_notified': false,
          'google_maps_link': null,
          'prepared_message': 'EMERGENCY SOS from Ananya Sharma (GPS withheld)',
          'contact_statuses': const [],
          'honest_notice': 'Demo Only: Press Send in Device SMS.',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SosScreen(
          contactsService: contactsService,
          locationFetcher: () async => LocationResult(
            success: true,
            position: const LatLng(13.0827, 80.2707),
            accuracy: 8.0,
          ),
          httpClient: mockClient,
          dialerLauncher: (phoneNumber) async {
            dialedNumber = phoneNumber;
            return true;
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
    await tester.pumpAndSettle();

    // Uncheck GPS location checkbox inside consent dialog
    await tester.ensureVisible(
      find.byKey(const ValueKey('sos_include_location_checkbox')),
    );
    await tester.tap(find.byKey(const ValueKey('sos_include_location_checkbox')));
    await tester.pump();
    expect(
      find.text('GPS link will NOT be attached unless checked below.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('sos_explicit_consent_checkbox')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('sos_confirm_send_btn')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sos_active_status_card')), findsOneWidget);
    expect(find.textContaining('GPS withheld'), findsOneWidget);

    // Tap 112 hotline -> requires confirmation before calling dialerLauncher
    await tester.ensureVisible(find.text('112'));
    await tester.tap(find.text('112'));
    await tester.pumpAndSettle();
    expect(dialedNumber, isNull);
    expect(find.text('Call National Emergency (112)?'), findsOneWidget);

    await tester.tap(find.text('Open Dialer'));
    await tester.pumpAndSettle();
    expect(dialedNumber, '112');
  });
}
