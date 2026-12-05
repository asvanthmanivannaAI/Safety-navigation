import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:saferoute_app/screens/map_screen.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

Position _pos(double lat, double lng, {double accuracy = 12.0, DateTime? timestamp}) {
  return Position(
    longitude: lng,
    latitude: lat,
    timestamp: timestamp ?? DateTime.now().toUtc(),
    accuracy: accuracy,
    altitude: 0.0,
    altitudeAccuracy: 0.0,
    heading: 0.0,
    headingAccuracy: 0.0,
    speed: 0.0,
    speedAccuracy: 0.0,
  );
}

void main() {
  test('LocationService returns high-accuracy GPS fix when available', () async {
    final res = await LocationService.getCurrentLocation(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.whileInUse,
      permissionRequester: () async => LocationPermission.whileInUse,
      currentPositionFetcher: (settings) async {
        expect(settings.accuracy, LocationAccuracy.high);
        return _pos(13.0490, 80.0750, accuracy: 8.5);
      },
      lastKnownPositionFetcher: () async => null,
    );

    expect(res.success, isTrue);
    expect(res.isLastKnownFallback, isFalse);
    expect(res.position?.latitude, closeTo(13.0490, 0.0001));
    expect(res.accuracy, 8.5);
  });

  test('LocationService falls back to last-known position on high-accuracy GNSS timeout', () async {
    final res = await LocationService.getCurrentLocation(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.always,
      permissionRequester: () async => LocationPermission.always,
      currentPositionFetcher: (_) async => throw TimeoutException('GNSS timeout'),
      lastKnownPositionFetcher: () async => _pos(13.0491, 80.0752, accuracy: 24.0),
    );

    expect(res.success, isTrue);
    expect(res.isLastKnownFallback, isTrue);
    expect(res.source, 'last_known');
    expect(res.diagnosticReason, 'high_accuracy_timeout');
    expect(res.position?.latitude, closeTo(13.0491, 0.0001));
  });

  test('LocationService ignores stale (>30m) last-known position and falls back to balanced or timeout',
      () async {
    final veryOld = DateTime.now().toUtc().subtract(const Duration(hours: 2));
    final res = await LocationService.getCurrentLocation(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.always,
      permissionRequester: () async => LocationPermission.always,
      currentPositionFetcher: (_) async => throw TimeoutException('GNSS timeout'),
      lastKnownPositionFetcher: () async => _pos(13.0448, 80.0780, accuracy: 20.0, timestamp: veryOld),
    );
    expect(res.success, isFalse);
    expect(res.errorType, LocationErrorType.timeout);
  });

  testWidgets('MapScreen shows low-accuracy warning pill when GPS accuracy > 50m',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MapScreen(
          locationFetcher: () async => LocationResult(
            success: true,
            position: const LatLng(13.0526, 80.0751),
            accuracy: 120.0,
            source: 'last_known',
            isLastKnownFallback: true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('GPS accuracy is low (~120m)'), findsOneWidget);
  });

  test('LocationService falls back to medium accuracy when last-known is null, and returns timeout if all fail',
      () async {
    int calls = 0;
    final balancedOk = await LocationService.getCurrentLocation(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.whileInUse,
      permissionRequester: () async => LocationPermission.whileInUse,
      currentPositionFetcher: (settings) async {
        calls++;
        if (settings.accuracy == LocationAccuracy.high) {
          throw TimeoutException('GNSS timeout');
        }
        return _pos(12.9716, 77.5946, accuracy: 35.0);
      },
      lastKnownPositionFetcher: () async => null,
    );

    expect(calls, 2);
    expect(balancedOk.success, isTrue);
    expect(balancedOk.isLastKnownFallback, isTrue);

    final totalTimeout = await LocationService.getCurrentLocation(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.whileInUse,
      permissionRequester: () async => LocationPermission.whileInUse,
      currentPositionFetcher: (_) async => throw TimeoutException('Timed out'),
      lastKnownPositionFetcher: () async => null,
    );
    expect(totalTimeout.success, isFalse);
    expect(totalTimeout.errorType, LocationErrorType.timeout);
  });

  testWidgets('MapScreen deduplicates concurrent GPS location requests', (WidgetTester tester) async {
    int fetchCount = 0;
    final completer = Completer<LocationResult>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MapScreen(
          locationFetcher: () {
            fetchCount++;
            return completer.future;
          },
        ),
      ),
    );
    await tester.pump();

    // Tapping recenter while initial GPS acquisition is still in-flight must not start a 2nd request
    await tester.tap(find.byIcon(Icons.my_location_rounded).last);
    await tester.pump();

    expect(fetchCount, 1);

    completer.complete(
      LocationResult(
        success: true,
        position: const LatLng(12.9716, 77.5946),
        accuracy: 10.0,
      ),
    );
    await tester.pump();
  });
}
