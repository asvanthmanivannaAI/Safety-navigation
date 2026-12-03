// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

import 'package:saferoute_app/screens/map_screen.dart';
import 'package:saferoute_app/services/community_reports_service.dart';
import 'package:saferoute_app/services/help_points_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';
import 'package:saferoute_app/widgets/report_hazard_dialog.dart';
import 'package:saferoute_app/widgets/stage9_map_sheets.dart';

void main() {
  testWidgets(
    'MapScreen Clean & Premium layout removes dev badge and renders without overflow at 1.25x text scale',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/reports')) {
          return http.Response(
            jsonEncode({'reports': [], 'disclaimer': 'Demo only.'}),
            200,
          );
        }
        return http.Response('{}', 200);
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: MapScreen(
              httpClient: mockClient,
              locationFetcher: () async => LocationResult(
                success: true,
                position: const LatLng(12.9716, 77.5946),
                accuracy: 10.0,
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Safety Navigation Map'), findsOneWidget);
      expect(find.text('Stage 9 Active'), findsNothing);
      expect(find.text('OpenStreetMap'), findsOneWidget);
      expect(find.byKey(const ValueKey('map_report_hazard_btn')), findsOneWidget);
      expect(find.byKey(const ValueKey('map_nearby_help_btn')), findsOneWidget);
      expect(find.byTooltip('Zoom In'), findsOneWidget);
      expect(find.byTooltip('Zoom Out'), findsOneWidget);
      expect(find.byTooltip('Recenter on My Location'), findsOneWidget);
    },
  );

  testWidgets(
    'showNearbyHelpPointsSheet filters and refreshes in place without modal pop flicker',
    (WidgetTester tester) async {
      final initialPlaces = [
        HelpPoint(
          osmId: 'node/1',
          name: 'Central Police Precinct',
          category: 'Police Station',
          point: const LatLng(12.972, 77.595),
          distanceMeters: 250,
          locationText: 'MG Road',
        ),
        HelpPoint(
          osmId: 'node/2',
          name: 'City General Hospital',
          category: 'Hospital',
          point: const LatLng(12.974, 77.597),
          distanceMeters: 480,
          locationText: 'Residency Road',
        ),
      ];

      String? filterPassed;
      int refreshCalls = 0;
      HelpPoint? directedPlace;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showNearbyHelpPointsSheet(
                    context: context,
                    result: NearbyHelpPointsResult(
                      places: initialPlaces,
                      dataAvailable: true,
                      sourceNotice: 'OpenStreetMap live data.',
                    ),
                    isLoading: false,
                    hasLocation: true,
                    categoryFilter: null,
                    onFilterChanged: (f) => filterPassed = f,
                    onRefresh: () async {
                      refreshCalls++;
                      return NearbyHelpPointsResult(
                        places: [
                          ...initialPlaces,
                          HelpPoint(
                            osmId: 'node/3',
                            name: 'East End Clinic',
                            category: 'Hospital',
                            point: const LatLng(12.975, 77.598),
                            distanceMeters: 620,
                            locationText: 'Brigade Road',
                          ),
                        ],
                        dataAvailable: true,
                        sourceNotice: 'OpenStreetMap live data.',
                      );
                    },
                    onSelectPlace: (_) {},
                    onOpenDirections: (p) => directedPlace = p,
                  );
                },
                child: const Text('Open Help Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Help Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Nearby Help Points (OpenStreetMap)'), findsOneWidget);
      expect(find.text('Central Police Precinct'), findsOneWidget);
      expect(find.text('City General Hospital'), findsOneWidget);

      // Filter to Police in-place without popping the sheet
      await tester.tap(find.widgetWithText(ChoiceChip, 'Police'));
      await tester.pumpAndSettle();
      expect(filterPassed, 'police');
      expect(find.text('Nearby Help Points (OpenStreetMap)'), findsOneWidget);
      expect(find.text('Central Police Precinct'), findsOneWidget);
      expect(find.text('City General Hospital'), findsNothing);

      // Filter to Hospitals in-place without popping
      await tester.tap(find.widgetWithText(ChoiceChip, 'Hospitals'));
      await tester.pumpAndSettle();
      expect(filterPassed, 'hospital');
      expect(find.text('City General Hospital'), findsOneWidget);
      expect(find.text('Central Police Precinct'), findsNothing);

      // Refresh in-place and confirm new hospital appears inside the same open sheet
      await tester.tap(find.byTooltip('Refresh Help Points'));
      await tester.pumpAndSettle();
      expect(refreshCalls, 1);
      expect(find.text('Nearby Help Points (OpenStreetMap)'), findsOneWidget);
      expect(find.text('East End Clinic'), findsOneWidget);

      // Tap Directions on a place
      await tester.tap(find.byTooltip('Open Directions').first);
      await tester.pumpAndSettle();
      expect(directedPlace, isNotNull);
    },
  );

  testWidgets(
    'showNearbyReportsSheet refreshes in place and opens community report details cleanly',
    (WidgetTester tester) async {
      CommunityReport? selectedReport;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showNearbyReportsSheet(
                    context: context,
                    result: const NearbyReportsResult(
                      reports: [],
                      isOfflineMode: false,
                      hasDemoData: false,
                      disclaimer: 'Unverified reports notice.',
                    ),
                    isLoading: false,
                    onRefresh: () async {
                      final now = DateTime.now();
                      return NearbyReportsResult(
                        reports: [
                          CommunityReport(
                            id: 'rep-1',
                            category: 'Broken Streetlight',
                            description: 'Dark stretch near bus shelter.',
                            point: const LatLng(12.9718, 77.5949),
                            reportedAt: now.subtract(const Duration(hours: 60)),
                            expiresAt: now.add(const Duration(days: 5)),
                            status: 'Pending',
                            isDemoData: true,
                            verificationNotice: 'Unverified community report',
                            isStale: true,
                            isExpired: false,
                            staleWarning:
                                'Older than 48 hours; conditions may have changed.',
                            distanceMeters: 140,
                          ),
                        ],
                        isOfflineMode: false,
                        hasDemoData: true,
                        disclaimer: 'Unverified reports notice.',
                      );
                    },
                    onOpenReportForm: () {},
                    onSelectReport: (r) => selectedReport = r,
                  );
                },
                child: const Text('Open Reports Sheet'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Reports Sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Community Safety Reports'), findsOneWidget);
      expect(find.text('No active community reports nearby.'), findsOneWidget);

      // Refresh in place without closing the modal sheet
      await tester.tap(find.byTooltip('Refresh Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Community Safety Reports'), findsOneWidget);
      expect(find.text('Broken Streetlight'), findsOneWidget);

      // Select report closes list sheet and calls callback
      await tester.tap(find.text('Broken Streetlight'));
      await tester.pumpAndSettle();
      expect(selectedReport?.id, 'rep-1');
    },
  );

  testWidgets(
    'ReportHazardDialog renders Clean & Premium form at 1.25x text scale without overflow',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: Scaffold(
              body: ReportHazardDialog(
                initialLocation: LatLng(12.9716, 77.5946),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Report Safety Concern'), findsOneWidget);
      expect(find.byKey(const ValueKey('report_cat_Harassment Concern')), findsOneWidget);
      expect(find.byKey(const ValueKey('report_description_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('report_submit_btn')), findsOneWidget);
      expect(find.byKey(const ValueKey('report_cancel_btn')), findsOneWidget);
    },
  );
}
