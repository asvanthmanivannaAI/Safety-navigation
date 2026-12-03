// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute_app/screens/sos_practice_screen.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  test('SosPracticeScreen is strictly isolated from real SOS, GPS, HTTP, and launch services', () {
    final source = File('lib/screens/sos_practice_screen.dart').readAsStringSync();
    expect(source.contains('sos_service.dart'), isFalse);
    expect(source.contains('location_service.dart'), isFalse);
    expect(source.contains('api_service.dart'), isFalse);
    expect(source.contains('emergency_contacts_service.dart'), isFalse);
    expect(source.contains('package:http/'), isFalse);
    expect(source.contains('url_launcher'), isFalse);
  });

  testWidgets(
    'SosPracticeScreen walks through all 5 steps safely, validates guards, and resets cleanly',
    (WidgetTester tester) async {
      final realContacts = EmergencyContactsService.forTest();
      final initialRealCount = realContacts.contacts.length;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SosPracticeScreen(),
        ),
      );
      await tester.pump();

      // Persistent PRACTICE MODE banner on Step 1
      expect(find.text('PRACTICE MODE — SIMULATION ONLY'), findsOneWidget);
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(find.text('Practice Readiness & Contact Preview'), findsOneWidget);

      // Uncheck both sample contacts to verify empty-contact guard stays local
      await tester.tap(find.byKey(const ValueKey('practice_contact_checkbox_0')));
      await tester.tap(find.byKey(const ValueKey('practice_contact_checkbox_1')));
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_start_sos_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_start_sos_btn')));
      await tester.pump();
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(
        find.textContaining('Select at least 1 sample contact'),
        findsOneWidget,
      );

      // Re-select 1 sample contact and advance to Step 2
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_contact_checkbox_0')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_contact_checkbox_0')));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_start_sos_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_start_sos_btn')));
      await tester.pumpAndSettle();

      // Step 2: Simulated GPS Location Preview
      expect(find.text('PRACTICE MODE — SIMULATION ONLY'), findsOneWidget);
      expect(find.text('Step 2 of 5'), findsOneWidget);
      expect(find.text('Simulated GPS Location Preview'), findsOneWidget);
      expect(find.text('12.971600, 77.594600'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_step2_next_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_step2_next_btn')));
      await tester.pumpAndSettle();

      // Step 3: Simulated Consent Review
      expect(find.text('Step 3 of 5'), findsOneWidget);
      expect(find.text('Simulated Consent Review'), findsOneWidget);

      final prepareDisabled = tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('practice_prepare_btn')),
      );
      expect(prepareDisabled.onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('practice_note_field')),
        'Safe station drill',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_include_gps_checkbox')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_include_gps_checkbox')));
      await tester.pump();
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_consent_checkbox')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_consent_checkbox')));
      await tester.pump();

      final prepareEnabled = tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('practice_prepare_btn')),
      );
      expect(prepareEnabled.onPressed, isNotNull);

      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_prepare_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_prepare_btn')));
      await tester.pumpAndSettle();

      // Step 4: Simulated Alert Preparation
      expect(find.text('Step 4 of 5'), findsOneWidget);
      expect(find.text('PRACTICE ONLY — NOT SENT'), findsOneWidget);
      expect(
        find.textContaining('Sample GPS withheld by your practice choice'),
        findsOneWidget,
      );
      expect(find.textContaining('Safe station drill'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_mock_handoff_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_mock_handoff_btn')));
      await tester.pump();
      expect(
        find.textContaining('Nothing was opened or sent here'),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_complete_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_complete_btn')));
      await tester.pumpAndSettle();

      // Step 5: Practice Summary & Reset
      expect(find.text('Step 5 of 5'), findsOneWidget);
      expect(find.text('Practice Simulation Complete'), findsOneWidget);
      expect(find.text('0 messages sent'), findsOneWidget);
      expect(find.text('0 calls placed'), findsOneWidget);
      expect(
        find.textContaining('Practice Mode does not contact emergency services'),
        findsOneWidget,
      );

      // Restart Practice resets cleanly back to Step 1
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_restart_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_restart_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 5'), findsOneWidget);
      expect(realContacts.contacts.length, initialRealCount);
    },
  );

  testWidgets(
    'SosPracticeScreen supports Cancel Practice and Exit Practice safely under 1.25x text scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool exited = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      await Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const SosPracticeScreen(),
                        ),
                      );
                      exited = true;
                    },
                    child: const Text('Start Practice'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Start Practice'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Advance to Step 3 and type note to test FocusScope unfocus / controller safety on cancel & exit
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_start_sos_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_start_sos_btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_step2_next_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_step2_next_btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.enterText(
        find.byKey(const ValueKey('practice_note_field')),
        'Draft note',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('practice_cancel_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('practice_cancel_btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.byKey(const ValueKey('practice_cancelled_card')), findsOneWidget);
      expect(find.text('0 messages sent • 0 calls placed'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('practice_cancelled_exit_btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(exited, isTrue);
    },
  );
}
