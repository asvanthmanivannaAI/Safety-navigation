// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/l10n/app_localizations.dart';
import 'package:saferoute_app/l10n/l10n_helpers.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/map_screen.dart';
import 'package:saferoute_app/screens/sos_practice_screen.dart';
import 'package:saferoute_app/screens/sos_screen.dart';
import 'package:saferoute_app/screens/user_guide_screen.dart';
import 'package:saferoute_app/services/community_reports_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/services/help_points_service.dart';
import 'package:saferoute_app/services/language_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/services/safety_service.dart';
import 'package:saferoute_app/services/sos_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';
import 'package:saferoute_app/widgets/report_hazard_dialog.dart';
import 'package:saferoute_app/widgets/stage9_map_sheets.dart';

Widget _buildLocalizedApp({
  required Locale locale,
  required Widget home,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    locale: locale,
    supportedLocales: LocaleController.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: home,
    ),
  );
}

MockClient _createFastMockClient({
  void Function(http.Request request)? onPostReport,
}) {
  return MockClient((request) async {
    final path = request.url.path;
    if (path.endsWith('/reports') && request.method == 'POST') {
      onPostReport?.call(request);
      return http.Response(
        jsonEncode({
          'report': {
            'id': 'rep-test-1',
            'category': 'Broken Streetlight',
            'description': 'Dark corner',
            'latitude': 13.0827,
            'longitude': 80.2707,
            'status': 'Pending',
            'reported_at': '2026-12-02T10:00:00Z',
            'expires_at': '2026-12-03T10:00:00Z',
            'is_stale': false,
            'is_expired': false,
            'is_community_submitted': true,
            'is_verified': false,
            'is_demo_data': false,
            'verification_notice': 'Community submitted (unverified)',
          },
          'status': 'submitted',
          'message': 'Hazard report recorded.',
        }),
        201,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    if (path.contains('/reports')) {
      return http.Response(
        jsonEncode({
          'reports': [],
          'has_demo_data': false,
          'disclaimer': 'Community hazard reports are user submitted.',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    if (path.contains('/help-points')) {
      return http.Response(
        jsonEncode({
          'places': [],
          'data_available': false,
          'source_notice': 'No cached OpenStreetMap data.',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    return http.Response(
      jsonEncode({'status': 'ok'}),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocaleController.instance.resetForTest();
  });

  final scriptPatterns = <String, RegExp>{
    'ta': RegExp(r'[\u0B80-\u0BFF]'),
    'hi': RegExp(r'[\u0900-\u097F]'),
    'te': RegExp(r'[\u0C00-\u0C7F]'),
    'ml': RegExp(r'[\u0D00-\u0D7F]'),
    'kn': RegExp(r'[\u0C80-\u0CFF]'),
  };

  group('Step 4 ARB completeness & helper translations (all 6 languages)', () {
    test('All 6 locales provide localized Nav, Map, Report, Help, SOS, Practice, and Guide strings', () {
      for (final code in LocaleController.supportedCodes) {
        final l10n = lookupAppLocalizations(Locale(code));
        final stringsToCheck = <String>[
          l10n.navHome,
          l10n.navMap,
          l10n.navProfile,
          l10n.mapScreenTitle,
          l10n.mapSearchHint,
          l10n.mapFilterAll,
          l10n.mapFilterSafeRoutes,
          l10n.mapFilterWellLit,
          l10n.factorLightingName,
          l10n.factorReportsName,
          l10n.factorRoadName,
          l10n.factorEmergencyName,
          l10n.factorReliabilityName,
          l10n.reportDialogTitle,
          l10n.reportCategoryLabel('Broken Streetlight'),
          l10n.helpSheetTitle,
          l10n.helpCatPoliceStation,
          l10n.sosAppBarTitle,
          l10n.sosSmsLead('Ananya'),
          l10n.sosSmsTail,
          l10n.practiceTitle,
          l10n.practiceStep1Title,
          l10n.practiceStep5Title,
          l10n.guideScreenTitle,
          l10n.guideHomeTitle,
          l10n.guideSosTitle,
          l10n.guideSosNoticeMsg,
        ];

        expect(l10n.navSos.trim(), isNotEmpty);

        for (final s in stringsToCheck) {
          expect(s.trim(), isNotEmpty, reason: 'Empty Step 4 string in $code');
        }

        if (scriptPatterns.containsKey(code)) {
          final pattern = scriptPatterns[code]!;
          for (final s in stringsToCheck) {
            expect(
              pattern.hasMatch(s),
              isTrue,
              reason: 'Expected native $code script in "$s"',
            );
          }
        }

        // Verify all 9 topics in localizedGuideTopics()
        final topics = l10n.localizedGuideTopics();
        expect(topics.length, 9);
        for (final topic in topics) {
          expect(topic.title.trim(), isNotEmpty);
          expect(topic.summary.trim(), isNotEmpty);
          expect(topic.steps, isNotEmpty);
          if (scriptPatterns.containsKey(code)) {
            expect(
              scriptPatterns[code]!.hasMatch(topic.title),
              isTrue,
              reason: 'Topic ${topic.id} title not translated in $code',
            );
          }
        }
      }
    });

    test('5 Safety factors, risk thresholds, and canonical report/help mapping preserve backend keys', () {
      for (final code in LocaleController.supportedCodes) {
        final l10n = lookupAppLocalizations(Locale(code));
        expect(l10n.riskLevelLabel(82), l10n.riskLow);
        expect(l10n.riskLevelLabel(62), l10n.riskMedium);
        expect(l10n.riskLevelLabel(30), l10n.riskHigh);

        const factorIds = [
          'street_lighting',
          'community_reports',
          'road_characteristics',
          'emergency_proximity',
          'data_reliability',
        ];
        for (final fid in factorIds) {
          final factor = FactorScoreModel(
            factorId: fid,
            name: fid,
            score: 80,
            weight: 0.25,
            weightedScore: 20,
            rating: 'Good',
            details: 'Details',
          );
          expect(l10n.safetyFactorLabel(fid, fid), isNotEmpty);
          expect(l10n.safetyFactorDetailsLabel(factor), isNotEmpty);
        }

        for (final cat in kReportCategories) {
          expect(l10n.reportCategoryLabel(cat.name), isNotEmpty);
          if (scriptPatterns.containsKey(code)) {
            expect(
              scriptPatterns[code]!.hasMatch(l10n.reportCategoryLabel(cat.name)),
              isTrue,
            );
          }
        }

        for (final status in ['Pending', 'Reviewed', 'Resolved']) {
          expect(l10n.reportStatusLabel(status), isNotEmpty);
        }
      }
    });
  });

  group('Bilingual SOS message formatting', () {
    test('buildSosMessage emits selected language + EN fallback for ta/hi/te/ml/kn and preserves coordinates', () {
      const coords = LatLng(13.0827, 80.2707);
      final enMsg = SosService.buildSosMessage(
        userName: 'Ananya Sharma',
        location: coords,
        includeLocation: true,
        customNote: 'Near Central metro gate',
        languageCode: 'en',
      );
      expect(enMsg, contains('EMERGENCY SOS from Ananya Sharma'));
      expect(enMsg, contains('13.082700, 80.270700'));
      expect(enMsg, contains('https://maps.google.com/?q=13.082700,80.270700'));
      expect(enMsg, contains('Near Central metro gate'));
      expect(enMsg, contains('manual SMS Send required'));
      expect(enMsg, isNot(contains('\n\nEN: ')));

      for (final code in ['ta', 'hi', 'te', 'ml', 'kn']) {
        final msg = SosService.buildSosMessage(
          userName: 'Ananya Sharma',
          location: coords,
          includeLocation: true,
          customNote: 'Near Central metro gate',
          languageCode: code,
        );
        expect(
          scriptPatterns[code]!.hasMatch(msg),
          isTrue,
          reason: 'Expected $code native text in bilingual SMS',
        );
        expect(msg, contains('\n\nEN: EMERGENCY SOS from Ananya Sharma'));
        expect(msg, contains('13.082700, 80.270700'));
        expect(msg, contains('https://maps.google.com/?q=13.082700,80.270700'));
        expect(msg, contains('Near Central metro gate'));
      }
    });
  });

  group('Screen widget localization across all 6 languages', () {
    testWidgets('MainNavigation bottom bar localizes all 4 tabs across all 6 locales', (
      WidgetTester tester,
    ) async {
      for (final code in LocaleController.supportedCodes) {
        final l10n = lookupAppLocalizations(Locale(code));
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            home: const MainNavigation(),
          ),
        );
        await tester.pump();

        expect(find.text(l10n.navHome), findsOneWidget);
        expect(find.text(l10n.navMap), findsOneWidget);
        expect(find.text(l10n.navSos), findsOneWidget);
        expect(find.text(l10n.navProfile), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('ReportHazardDialog translates categories/labels in Tamil while posting canonical API category', (
      WidgetTester tester,
    ) async {
      String? postedCategory;
      final ta = lookupAppLocalizations(const Locale('ta'));
      final mockClient = _createFastMockClient(
        onPostReport: (req) {
          final body = jsonDecode(req.body) as Map<String, dynamic>;
          postedCategory = body['category']?.toString();
        },
      );

      await tester.pumpWidget(
        _buildLocalizedApp(
          locale: const Locale('ta'),
          home: Scaffold(
            body: Center(
              child: ReportHazardDialog(
                initialLocation: const LatLng(13.0827, 80.2707),
                httpClient: mockClient,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ta.reportDialogTitle), findsOneWidget);
      expect(
        find.text(ta.reportCategoryLabel('Broken Streetlight')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('report_submit_btn')),
      );
      await tester.tap(find.byKey(const ValueKey('report_submit_btn')));
      await tester.pumpAndSettle();

      expect(postedCategory, 'Broken Streetlight');
    });

    testWidgets('SosPracticeScreen renders all 5 steps & cancellation in Tamil/Hindi without accessing real SOS/GPS', (
      WidgetTester tester,
    ) async {
      for (final code in ['ta', 'hi']) {
        final l10n = lookupAppLocalizations(Locale(code));
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            home: SosPracticeScreen(key: ValueKey('practice_$code')),
          ),
        );
        await tester.pump();

        expect(find.text(l10n.practiceTitle), findsOneWidget);
        expect(find.text(l10n.practiceBannerBadge), findsOneWidget);
        expect(find.text(l10n.practiceStepOf(1, 5)), findsOneWidget);
        expect(find.text(l10n.practiceSampleContact1Name), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const ValueKey('practice_start_sos_btn')),
        );
        await tester.tap(find.byKey(const ValueKey('practice_start_sos_btn')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.practiceStepOf(2, 5)), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const ValueKey('practice_step2_next_btn')),
        );
        await tester.tap(find.byKey(const ValueKey('practice_step2_next_btn')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.practiceStepOf(3, 5)), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const ValueKey('practice_consent_checkbox')),
        );
        await tester.tap(find.byKey(const ValueKey('practice_consent_checkbox')));
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey('practice_prepare_btn')),
        );
        await tester.tap(find.byKey(const ValueKey('practice_prepare_btn')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.practiceStepOf(4, 5)), findsOneWidget);
        expect(find.text(l10n.practiceNotSentBadge), findsOneWidget);

        await tester.ensureVisible(
          find.byKey(const ValueKey('practice_complete_btn')),
        );
        await tester.tap(find.byKey(const ValueKey('practice_complete_btn')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.practiceStepOf(5, 5)), findsOneWidget);
        expect(find.text(l10n.practiceMessagesSentVal), findsOneWidget);
        expect(find.text(l10n.practiceCallsPlacedVal), findsOneWidget);
      }
    });

    testWidgets('UserGuideScreen displays all 9 localized topics, progress indicator, and Practice Mode link in Malayalam & Kannada', (
      WidgetTester tester,
    ) async {
      for (final code in ['ml', 'kn']) {
        final l10n = lookupAppLocalizations(Locale(code));
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            home: const UserGuideScreen(initialTopicIndex: 8),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.guideScreenTitle), findsOneWidget);
        expect(find.text(l10n.guideTopicOf(9, 9)), findsOneWidget);
        expect(find.text(l10n.guideSosTitle), findsOneWidget);
        expect(find.text(l10n.guideSosNoticeTitle), findsOneWidget);
        expect(find.text(l10n.guideTryPracticeBtn), findsOneWidget);
        expect(find.text(l10n.commonFinish), findsOneWidget);
      }
    });

    testWidgets('SosScreen displays localized UI & consent dialog in Tamil without auto-calling or auto-SMS', (
      WidgetTester tester,
    ) async {
      final ta = lookupAppLocalizations(const Locale('ta'));
      final contactsService = EmergencyContactsService.forTest();
      await tester.pumpWidget(
        _buildLocalizedApp(
          locale: const Locale('ta'),
          home: SosScreen(
            contactsService: contactsService,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(13.0827, 80.2707),
              accuracy: 8.0,
            ),
            httpClient: _createFastMockClient(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(ta.sosAppBarTitle), findsOneWidget);
      expect(find.text(ta.sosPracticeCardTitle), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
      await tester.pumpAndSettle();

      expect(find.text(ta.sosConfirmDialogTitle), findsOneWidget);
      expect(find.text(ta.sosConfirmProceedBtn), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sos_dialog_cancel_btn')));
      await tester.pumpAndSettle();

      expect(find.text(ta.sosCancelledBeforeConfirmNotice), findsOneWidget);
    });

    testWidgets('Nearby Help & Community Reports bottom sheets render localized labels cleanly in Telugu', (
      WidgetTester tester,
    ) async {
      final te = lookupAppLocalizations(const Locale('te'));
      final helpResult = NearbyHelpPointsResult(
        places: const [
          HelpPoint(
            osmId: 'node/1',
            name: 'Central Police Station',
            category: 'Police Station',
            point: LatLng(13.0827, 80.2707),
            distanceMeters: 240,
            locationText: 'Station Road',
            openingHours: '24/7',
          ),
        ],
        dataAvailable: true,
        sourceNotice: HelpPointsService.defaultSourceNotice,
      );
      final report = CommunityReport(
        id: 'rep-1',
        category: 'Dark Road',
        description: 'No working lights',
        point: const LatLng(13.0827, 80.2707),
        distanceMeters: 150,
        reportedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        expiresAt: DateTime.now().add(const Duration(hours: 20)),
        isStale: false,
        isExpired: false,
        status: 'Pending',
        verificationNotice: 'Community submitted',
      );

      await tester.pumpWidget(
        _buildLocalizedApp(
          locale: const Locale('te'),
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  ElevatedButton(
                    key: const ValueKey('open_help_sheet'),
                    onPressed: () => showNearbyHelpPointsSheet(
                      context: context,
                      result: helpResult,
                      isLoading: false,
                      hasLocation: true,
                      categoryFilter: null,
                      onFilterChanged: (_) {},
                      onRefresh: () async => helpResult,
                      onSelectPlace: (_) {},
                      onOpenDirections: (_) {},
                    ),
                    child: const Text('Help'),
                  ),
                  ElevatedButton(
                    key: const ValueKey('open_report_sheet'),
                    onPressed: () => showCommunityReportDetailsSheet(
                      context: context,
                      report: report,
                      onStatusUpdated: (_) {},
                      httpClient: _createFastMockClient(),
                    ),
                    child: const Text('Report'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('open_help_sheet')));
      await tester.pumpAndSettle();
      expect(find.text(te.helpSheetTitle), findsOneWidget);
      expect(find.textContaining(te.helpCatPoliceStation), findsAtLeastNWidgets(1));
      Navigator.of(tester.element(find.text(te.helpSheetTitle))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('open_report_sheet')));
      await tester.pumpAndSettle();
      expect(find.text(te.reportCategoryLabel('Dark Road')), findsOneWidget);
      expect(find.text(te.reportStatusLabel('Pending')), findsOneWidget);
    });
  });

  group('1.25x Small-Viewport (360x640) overflow checks in Tamil, Malayalam & Hindi', () {
    for (final code in ['ta', 'ml', 'hi']) {
      testWidgets('MainNavigation, MapScreen, ReportHazardDialog, SosScreen, SosPracticeScreen, UserGuideScreen render without overflow in $code at 1.25x on 360x640', (
        WidgetTester tester,
      ) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final contactsService = EmergencyContactsService.forTest();
        final mockClient = _createFastMockClient();

        // 1. MainNavigation
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            textScale: 1.25,
            home: const MainNavigation(),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'MainNavigation overflow ($code)');

        // 2. MapScreen
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            textScale: 1.25,
            home: MapScreen(
              httpClient: mockClient,
              locationFetcher: () async => LocationResult(
                success: true,
                position: const LatLng(13.0827, 80.2707),
                accuracy: 10,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: 'MapScreen overflow ($code)');

        // 3. ReportHazardDialog
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            textScale: 1.25,
            home: Scaffold(
              body: Center(
                child: ReportHazardDialog(
                  initialLocation: const LatLng(13.0827, 80.2707),
                  httpClient: mockClient,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'ReportHazardDialog overflow ($code)');

        // 4. SosScreen + Consent Dialog
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            textScale: 1.25,
            home: SosScreen(
              contactsService: contactsService,
              httpClient: mockClient,
              locationFetcher: () async => LocationResult(
                success: true,
                position: const LatLng(13.0827, 80.2707),
                accuracy: 8.0,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'SosScreen overflow ($code)');

        await tester.ensureVisible(
          find.byKey(const ValueKey('sos_trigger_button')),
        );
        await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'SOS consent dialog overflow ($code)');

        // 5. SosPracticeScreen
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            textScale: 1.25,
            home: SosPracticeScreen(key: ValueKey('overflow_practice_$code')),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'SosPracticeScreen overflow ($code)');

        // 6. UserGuideScreen
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: Locale(code),
            textScale: 1.25,
            home: const UserGuideScreen(),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'UserGuideScreen overflow ($code)');
      });
    }
  });
}
