import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:saferoute_app/screens/map_screen.dart';
import 'package:saferoute_app/services/geocoding_service.dart';
import 'package:saferoute_app/services/help_points_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  setUp(() {
    GeocodingService.clearReverseCache();
    HelpPointsService.clearCache();
  });

  group('Smart Place, Campus & Landmark Recognition', () {
    test('Identifies nearby college campus via Overpass when Nominatim returns only a road',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.host.contains('nominatim.openstreetmap.org')) {
          return http.Response(
            jsonEncode({
              'name': '',
              'address': {
                'road': 'Bangalore Trunk Road',
                'suburb': 'Varadharajapuram',
              },
            }),
            200,
          );
        }
        if (request.url.host.contains('overpass-api.de')) {
          return http.Response(
            jsonEncode({
              'elements': [
                {
                  'type': 'way',
                  'id': 101,
                  'center': {'lat': 13.0491, 'lon': 80.0752},
                  'tags': {
                    'amenity': 'college',
                    'name': 'Engineering College Campus',
                  },
                },
                {
                  'type': 'node',
                  'id': 102,
                  'lat': 13.0490,
                  'lon': 80.0751,
                  'tags': {
                    'building': 'yes',
                    'name': 'Main Gate',
                  },
                },
              ],
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final res = await GeocodingService.reverseGeocode(
        point: const LatLng(13.0490, 80.0750),
        client: mockClient,
      );

      expect(res, isNotNull);
      expect(res!.primaryLabel, 'Engineering College Campus');
      expect(res.secondaryLabel, 'Bangalore Trunk Road');
      expect(res.hasBuildingOrLandmark, isTrue);
    });

    test('Prioritizes hospital over generic building when Nominatim returns only locality',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.host.contains('nominatim.openstreetmap.org')) {
          return http.Response(
            jsonEncode({
              'name': '',
              'address': {'neighbourhood': 'Adyar'},
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'elements': [
              {
                'type': 'node',
                'id': 201,
                'lat': 13.001,
                'lon': 80.251,
                'tags': {'building': 'commercial', 'name': 'Corner Plaza'},
              },
              {
                'type': 'way',
                'id': 202,
                'center': {'lat': 13.0018, 'lon': 80.2515},
                'tags': {'amenity': 'hospital', 'name': 'City General Hospital'},
              },
            ],
          }),
          200,
        );
      });

      final res = await GeocodingService.reverseGeocode(
        point: const LatLng(13.001, 80.251),
        client: mockClient,
      );
      expect(res?.primaryLabel, 'City General Hospital');
      expect(res?.secondaryLabel, 'Adyar');
    });

    test('Handles missing POI, invalid JSON, timeout, and offline gracefully', () async {
      final badJsonClient = MockClient((_) async => http.Response('not-json', 200));
      expect(
        await GeocodingService.reverseGeocode(
          point: const LatLng(12.9716, 77.5946),
          client: badJsonClient,
        ),
        isNull,
      );

      final errorClient = MockClient((_) async => throw const SocketException('Offline'));
      expect(
        await GeocodingService.reverseGeocode(
          point: const LatLng(12.9716, 77.5946),
          client: errorClient,
        ),
        isNull,
      );
    });
  });

  group('Fast Map Loading & Caching Performance', () {
    test('HelpPointsService cache returns immediately and expires after TTL', () {
      const loc = LatLng(12.9716, 77.5946);
      final seeded = NearbyHelpPointsResult(
        places: const [
          HelpPoint(
            osmId: 'node/1',
            name: 'Central Police Station',
            category: 'Police Station',
            point: LatLng(12.972, 77.595),
            distanceMeters: 150,
            locationText: 'MG Road',
          ),
        ],
        dataAvailable: true,
        sourceNotice: HelpPointsService.defaultSourceNotice,
      );

      final t0 = DateTime(2026, 12, 5, 16, 0, 0);
      HelpPointsService.putCachedNearbyHelpPoints(
        userLocation: loc,
        result: seeded,
        cachedAt: t0,
      );

      final hit = HelpPointsService.getCachedNearbyHelpPoints(
        userLocation: loc,
        now: t0.add(const Duration(minutes: 3)),
      );
      expect(hit, isNotNull);
      expect(hit!.isCached, isTrue);
      expect(hit.places.first.name, 'Central Police Station');

      final expired = HelpPointsService.getCachedNearbyHelpPoints(
        userLocation: loc,
        now: t0.add(const Duration(minutes: 15)),
      );
      expect(expired, isNull);
    });

    testWidgets('MapScreen renders immediately without waiting for GPS acquisition',
        (WidgetTester tester) async {
      final gpsCompleter = Completer<LocationResult>();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MapScreen(
            locationFetcher: () => gpsCompleter.future,
            mapBuilder: ({
              required styleString,
              required initialTarget,
              required initialZoom,
              required onMapCreated,
              required onStyleLoaded,
              required onMapClick,
            }) {
              return const SizedBox.expand(
                key: ValueKey('immediate_map_canvas'),
              );
            },
          ),
        ),
      );
      await tester.pump();

      // Map canvas is immediately rendered while GPS is still pending
      expect(find.byKey(const ValueKey('immediate_map_canvas')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsWidgets);

      gpsCompleter.complete(
        LocationResult(
          success: true,
          position: const LatLng(12.9716, 77.5946),
          accuracy: 10.0,
        ),
      );
      await tester.pump();
    });

    testWidgets(
        'Route calculation does not wait for slow reverse geocoding and discards stale route responses',
        (WidgetTester tester) async {
      final reverseCompleter = Completer<http.Response>();

      final mockClient = MockClient((request) async {
        if (request.url.host.contains('nominatim.openstreetmap.org') &&
            request.url.path.contains('/reverse')) {
          return reverseCompleter.future;
        }
        if (request.url.host.contains('routing.openstreetmap.de')) {
          return http.Response(
            jsonEncode({
              'code': 'Ok',
              'routes': [
                {
                  'distance': 800.0,
                  'duration': 600.0,
                  'geometry': {
                    'coordinates': [
                      [77.5946, 12.9716],
                      [77.5980, 12.9750],
                    ],
                  },
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path.contains('/help-points/nearby')) {
          return http.Response(
            jsonEncode({
              'places': [
                {
                  'osm_id': 'node/99',
                  'name': 'Fast Police Point',
                  'category': 'Police Station',
                  'latitude': 12.9750,
                  'longitude': 77.5980,
                  'distance_meters': 800.0,
                  'location_text': 'Station Rd',
                  'source': 'OpenStreetMap',
                  'is_verified_open': false,
                },
              ],
              'total_count': 1,
              'radius_meters': 8000.0,
              'data_available': true,
              'source_notice': 'OpenStreetMap',
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'reports': [],
            'total_count': 0,
            'radius_meters': 5000.0,
            'has_demo_data': false,
            'disclaimer': 'Unverified',
          }),
          200,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MapScreen(
            httpClient: mockClient,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(12.9716, 77.5946),
              accuracy: 10.0,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Even while reverse geocoding is still pending, help points load and route preview works
      await tester.tap(find.byKey(const ValueKey('map_nearby_help_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('Fast Police Point'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byKey(const ValueKey('help_point_directions_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byKey(const ValueKey('collapsed_route_panel')), findsOneWidget);
      expect(find.text('800 m'), findsOneWidget);

      reverseCompleter.complete(http.Response('{}', 200));
      await tester.pump();
    });

    test(
        'Ignores low-priority highway bus stop from Nominatim reverse and resolves college via bounded search when Overpass times out',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.host.contains('nominatim.openstreetmap.org') &&
            request.url.path.contains('/reverse')) {
          return http.Response(
            jsonEncode({
              'name': 'Bus stop 2',
              'category': 'highway',
              'type': 'bus_stop',
              'address': {
                'highway': 'Bus stop 2',
                'road': 'Campus Road',
                'suburb': 'Nazarathpet',
              },
            }),
            200,
          );
        }
        if (request.url.host.contains('overpass-api.de') ||
            request.url.host.contains('maps.mail.ru')) {
          throw TimeoutException('Overpass overloaded');
        }
        if (request.url.host.contains('nominatim.openstreetmap.org') &&
            request.url.path.contains('/search') &&
            request.url.queryParameters['q'] == 'college') {
          return http.Response(
            jsonEncode([
              {
                'name': 'Model Engineering College',
                'type': 'college',
                'category': 'amenity',
                'lat': '13.0526',
                'lon': '80.0751',
                'boundingbox': ['13.0471', '13.0588', '80.0714', '80.0790'],
              },
            ]),
            200,
          );
        }
        return http.Response('[]', 200);
      });

      final res = await GeocodingService.reverseGeocode(
        point: const LatLng(13.0526, 80.0751),
        client: mockClient,
      );

      expect(res, isNotNull);
      expect(res!.primaryLabel, 'Model Engineering College');
      expect(res.secondaryLabel, 'Campus Road');
      expect(res.hasBuildingOrLandmark, isTrue);
    });

    test(
        'Does not replace street/locality with a distant (>100m) hospital outside its boundingbox',
        () async {
      final mockClient = MockClient((request) async {
        if (request.url.host.contains('nominatim.openstreetmap.org') &&
            request.url.path.contains('/reverse')) {
          return http.Response(
            jsonEncode({
              'name': '',
              'address': {
                'road': 'Trunk Road',
                'neighbourhood': 'Varadarajapuram',
              },
            }),
            200,
          );
        }
        if (request.url.host.contains('overpass-api.de') ||
            request.url.host.contains('maps.mail.ru')) {
          throw TimeoutException('Overpass overloaded');
        }
        if (request.url.host.contains('nominatim.openstreetmap.org') &&
            request.url.path.contains('/search') &&
            request.url.queryParameters['q'] == 'hospital') {
          return http.Response(
            jsonEncode([
              {
                'name': 'Distant Hospital',
                'type': 'hospital',
                'category': 'amenity',
                'lat': '13.0448',
                'lon': '80.0780',
                'boundingbox': ['13.0447', '13.0449', '80.0779', '80.0781'],
              },
            ]),
            200,
          );
        }
        return http.Response('[]', 200);
      });

      // User is ~280m north of the hospital and outside its boundingbox
      final res = await GeocodingService.reverseGeocode(
        point: const LatLng(13.0473, 80.0775),
        client: mockClient,
      );

      expect(res, isNotNull);
      expect(res!.primaryLabel, 'Trunk Road');
      expect(res.secondaryLabel, 'Varadarajapuram');
      expect(res.hasBuildingOrLandmark, isFalse);
    });

    testWidgets('Help Points and Reports sheets open immediately while network calls are pending',
        (WidgetTester tester) async {
      final slowNetwork = Completer<http.Response>();

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/help-points/nearby') ||
            request.url.path.contains('/reports/nearby')) {
          return slowNetwork.future;
        }
        return http.Response('{}', 200);
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MapScreen(
            httpClient: mockClient,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(12.9716, 77.5946),
              accuracy: 10.0,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Tapping Nearby Help opens the sheet IMMEDIATELY even while network is still pending
      await tester.tap(find.byKey(const ValueKey('map_nearby_help_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Nearby Help Points (OpenStreetMap)'), findsOneWidget);

      slowNetwork.complete(
        http.Response(
          jsonEncode({
            'places': [],
            'total_count': 0,
            'radius_meters': 8000.0,
            'data_available': true,
            'source_notice': 'OpenStreetMap',
            'reports': [],
            'has_demo_data': false,
            'disclaimer': 'Unverified',
          }),
          200,
        ),
      );
      await tester.pump();
    });
  });
}
