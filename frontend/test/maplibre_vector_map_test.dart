import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:saferoute_app/screens/map_screen.dart';
import 'package:saferoute_app/services/community_reports_service.dart';
import 'package:saferoute_app/services/geocoding_service.dart';
import 'package:saferoute_app/services/help_points_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/services/maplibre_overlay_builder.dart';
import 'package:saferoute_app/services/routing_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  test('MapLibreOverlayBuilder exposes OpenFreeMap Liberty style and attribution', () {
    expect(
      MapLibreOverlayBuilder.libertyStyleUrl,
      'https://tiles.openfreemap.org/styles/liberty',
    );
    expect(MapLibreOverlayBuilder.attributionText, contains('OpenFreeMap'));
    expect(MapLibreOverlayBuilder.attributionText, contains('OpenMapTiles'));
    expect(MapLibreOverlayBuilder.attributionText, contains('OpenStreetMap'));
  });

  test('buildRouteConnectorsGeoJson adds dashed connectors only for real OSRM snap gaps', () {
    final route = RouteResult(
      points: const [
        LatLng(12.9716, 77.5946),
        LatLng(12.9725, 77.5955),
      ],
      distanceMeters: 150,
      durationSeconds: 120,
    );

    // Exact match -> no fabricated connector
    final exactGeo = MapLibreOverlayBuilder.buildRouteConnectorsGeoJson(
      userLocation: const LatLng(12.9716, 77.5946),
      destination: SearchResult(
        placeId: 'd1',
        name: 'Dest',
        displayName: 'Dest',
        point: const LatLng(12.9725, 77.5955),
        type: 'hospital',
      ),
      routes: [route],
      selectedRouteIndex: 0,
    );
    expect((exactGeo['features'] as List), isEmpty);

    // Snapped offset (~111m away) -> emits start_approach and end_approach connectors
    final gapGeo = MapLibreOverlayBuilder.buildRouteConnectorsGeoJson(
      userLocation: const LatLng(12.9706, 77.5946),
      destination: SearchResult(
        placeId: 'd2',
        name: 'Hospital',
        displayName: 'Hospital',
        point: const LatLng(12.9735, 77.5955),
        type: 'hospital',
      ),
      routes: [route],
      selectedRouteIndex: 0,
    );
    final features = gapGeo['features'] as List;
    expect(features.length, 2);
    expect(features[0]['properties']['kind'], 'start_approach');
    expect(features[1]['properties']['kind'], 'end_approach');
  });

  test('buildRiskZonesGeoJson respects toggle and emits polygon rings', () {
    final reports = [
      CommunityReport(
        id: 'rep_1',
        category: 'poor_lighting',
        description: 'Dark stretch',
        point: const LatLng(12.9716, 77.5946),
        reportedAt: DateTime.now().toUtc(),
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
        status: 'Pending',
        isDemoData: true,
        isStale: false,
        isExpired: false,
        verificationNotice: 'Demo',
      ),
    ];

    final enabled = MapLibreOverlayBuilder.buildRiskZonesGeoJson(
      reports: reports,
      showRiskZones: true,
    );
    expect((enabled['features'] as List).length, 1);
    expect(enabled['features'][0]['geometry']['type'], 'Polygon');

    final disabled = MapLibreOverlayBuilder.buildRiskZonesGeoJson(
      reports: reports,
      showRiskZones: false,
    );
    expect((disabled['features'] as List), isEmpty);
  });

  test('buildMarkersGeoJson filters help points and includes user/destination', () {
    final helpPoints = [
      HelpPoint(
        osmId: 'p1',
        name: 'City Police',
        category: 'Police Station',
        point: const LatLng(12.972, 77.595),
        distanceMeters: 120,
        locationText: 'Main Rd',
      ),
      HelpPoint(
        osmId: 'h1',
        name: 'City Hospital',
        category: 'Hospital',
        point: const LatLng(12.973, 77.596),
        distanceMeters: 220,
        locationText: '2nd Rd',
      ),
    ];

    final policeOnly = MapLibreOverlayBuilder.buildMarkersGeoJson(
      userLocation: const LatLng(12.9716, 77.5946),
      destination: null,
      reports: const [],
      showReports: true,
      helpPoints: helpPoints,
      showHelpPoints: true,
      helpPointsCategoryFilter: 'police',
      selectedHelpPoint: null,
    );
    final kinds = (policeOnly['features'] as List)
        .map((f) => f['properties']['kind'])
        .toList();
    expect(kinds, contains('police'));
    expect(kinds, contains('user'));
    expect(kinds, isNot(contains('hospital')));
  });

  testWidgets('MapScreen uses OpenFreeMap Liberty style via mapBuilder and displays attribution',
      (WidgetTester tester) async {
    String? capturedStyle;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MapScreen(
          locationFetcher: () async => LocationResult(
            success: true,
            position: const LatLng(12.9716, 77.5946),
            accuracy: 12.0,
          ),
          mapBuilder: ({
            required styleString,
            required initialTarget,
            required initialZoom,
            required onMapCreated,
            required onStyleLoaded,
            required onMapClick,
          }) {
            capturedStyle = styleString;
            return const SizedBox.expand(
              key: ValueKey('injected_maplibre_canvas'),
            );
          },
        ),
      ),
    );
    await tester.pump();

    expect(capturedStyle, 'https://tiles.openfreemap.org/styles/liberty');
    expect(find.byKey(const ValueKey('injected_maplibre_canvas')), findsOneWidget);
    expect(
      find.text('OpenFreeMap · © OpenMapTiles · © OpenStreetMap contributors'),
      findsOneWidget,
    );
  });

  test('GeocodingService.reverseGeocode resolves building/campus, falls back to locality, and handles failures',
      () async {
    final campusClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'name': 'Engineering Block',
          'address': {
            'university': 'Anna University',
            'road': 'Sardar Patel Road',
            'suburb': 'Guindy',
          },
        }),
        200,
      );
    });
    final campus = await GeocodingService.reverseGeocode(
      point: const LatLng(13.0108, 80.2354),
      client: campusClient,
    );
    expect(campus?.primaryLabel, 'Anna University');
    expect(campus?.secondaryLabel, 'Sardar Patel Road');
    expect(campus?.hasBuildingOrLandmark, isTrue);

    final noBuildingClient = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'name': '',
          'address': {
            'road': 'MG Road',
            'neighbourhood': 'Ashok Nagar',
          },
        }),
        200,
      );
    });
    final roadFallback = await GeocodingService.reverseGeocode(
      point: const LatLng(12.9716, 77.5946),
      client: noBuildingClient,
    );
    expect(roadFallback?.primaryLabel, 'MG Road');
    expect(roadFallback?.secondaryLabel, 'Ashok Nagar');
    expect(roadFallback?.hasBuildingOrLandmark, isFalse);

    final failClient = MockClient((_) async => http.Response('Error', 503));
    final failed = await GeocodingService.reverseGeocode(
      point: const LatLng(12.9716, 77.5946),
      client: failClient,
    );
    expect(failed, isNull);
  });

  test('buildActiveRouteGeoJson preserves [lon, lat] order and filters duplicate/invalid points', () {
    final route = RouteResult(
      points: const [
        LatLng(12.9716, 77.5946),
        LatLng(12.9716, 77.5946), // duplicate
        LatLng(double.nan, 77.5950), // invalid
        LatLng(12.9726, 77.5956),
      ],
      distanceMeters: 200,
      durationSeconds: 150,
    );

    final geo = MapLibreOverlayBuilder.buildActiveRouteGeoJson(
      routes: [route],
      selectedRouteIndex: 0,
      comparison: null,
    );
    final coords = geo['features'][0]['geometry']['coordinates'] as List;
    expect(coords.length, 2);
    expect(coords[0], [77.5946, 12.9716]);
    expect(coords[1], [77.5956, 12.9726]);
  });
}
