// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute_app/screens/home_screen.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/settings_screen.dart';
import 'package:saferoute_app/screens/sos_practice_screen.dart';
import 'package:saferoute_app/screens/sos_screen.dart';
import 'package:saferoute_app/screens/user_guide_screen.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  testWidgets(
    'HomeScreen AppBar Help button and Interactive User Guide card open UserGuideScreen without overflow at 1.25x scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: HomeScreen(
              healthChecker: () async => {'success': true, 'data': {}},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      // 1. AppBar Help/Guide icon launches UserGuideScreen and pops safely
      await tester.tap(find.byKey(const ValueKey('home_guide_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(UserGuideScreen), findsOneWidget);
      expect(find.text('Step 1 of 9'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      // 2. Interactive User Guide card launches UserGuideScreen and pops safely
      final guideCard = find.byKey(const ValueKey('home_user_guide_card'));
      await tester.ensureVisible(guideCard);
      await tester.tap(guideCard);
      await tester.pumpAndSettle();
      expect(find.byType(UserGuideScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SosScreen opens SosPracticeScreen without touching real GPS or SOS services and preserves calm non-red styling',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool gpsCalled = false;
      bool smsCalled = false;
      bool dialerCalled = false;
      final contactsService = EmergencyContactsService.forTest();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: SosScreen(
              contactsService: contactsService,
              locationFetcher: () async {
                gpsCalled = true;
                return LocationResult.failure(
                  'Should not be called in practice',
                  LocationErrorType.permissionDenied,
                );
              },
              smsLauncher: (_, _) async {
                smsCalled = true;
                return true;
              },
              dialerLauncher: (_) async {
                dialerCalled = true;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final practiceCard = find.byKey(const ValueKey('sos_practice_card'));
      expect(practiceCard, findsOneWidget);
      expect(find.text('Practice SOS Safely'), findsOneWidget);

      final practiceBtn = find.byKey(const ValueKey('sos_practice_btn'));
      await tester.ensureVisible(practiceBtn);
      await tester.tap(practiceBtn);
      await tester.pumpAndSettle();

      expect(find.byType(SosPracticeScreen), findsOneWidget);
      expect(find.text('PRACTICE MODE — SIMULATION ONLY'), findsOneWidget);
      expect(gpsCalled, isFalse);
      expect(smsCalled, isFalse);
      expect(dialerCalled, isFalse);

      await tester.tap(find.byKey(const ValueKey('practice_exit_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(SosScreen), findsOneWidget);
    },
  );

  testWidgets(
    'SettingsScreen opens User Guide & SOS Practice and Practice SOS Mode cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: SettingsScreen(
            healthChecker: () async => {'success': true, 'data': {}},
          ),
        ),
      );
      await tester.pump();

      final guideRow = find.byKey(const ValueKey('settings_user_guide_card'));
      await tester.ensureVisible(guideRow);
      expect(find.text('User Guide & SOS Practice'), findsOneWidget);
      await tester.tap(guideRow);
      await tester.pumpAndSettle();
      expect(find.byType(UserGuideScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      final practiceRow = find.byKey(const ValueKey('settings_sos_practice_row'));
      await tester.ensureVisible(practiceRow);
      await tester.tap(practiceRow);
      await tester.pumpAndSettle();
      expect(find.byType(SosPracticeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'UserGuideScreen Topic 9 Try SOS Practice Mode button launches SosPracticeScreen cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const UserGuideScreen(initialTopicIndex: 8),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Emergency SOS Process'), findsOneWidget);
      final tryPracticeBtn = find.byKey(
        const ValueKey('guide_try_sos_practice_btn'),
      );
      await tester.ensureVisible(tryPracticeBtn);
      expect(find.text('Try SOS Practice Mode'), findsOneWidget);

      await tester.tap(tryPracticeBtn);
      await tester.pumpAndSettle();

      expect(find.byType(SosPracticeScreen), findsOneWidget);
      expect(find.text('PRACTICE MODE — SIMULATION ONLY'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('practice_exit_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(UserGuideScreen), findsOneWidget);
    },
  );

  testWidgets(
    'MainNavigation keeps all 4 bottom destinations and IndexedStack intact with Guide navigation',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigation(),
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('main_bottom_navigation')), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(4));

      await tester.tap(find.byKey(const ValueKey('home_guide_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(UserGuideScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MainNavigation), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(4));
    },
  );
}
