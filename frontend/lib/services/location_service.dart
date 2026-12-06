import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

void _logGps(String message) {
  if (kDebugMode) {
    debugPrint(message);
  }
}

enum LocationErrorType {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

class LocationResult {
  final bool success;
  final LatLng? position;
  final double? accuracy;
  final DateTime? timestamp;
  final String source;
  final bool isStale;
  final String? errorMessage;
  final LocationErrorType? errorType;
  final bool isLastKnownFallback;
  final String? diagnosticReason;

  bool get isPoorAccuracy => (accuracy ?? 0.0) > 50.0;

  LocationResult({
    required this.success,
    this.position,
    this.accuracy,
    this.timestamp,
    this.source = 'gps_high',
    this.isStale = false,
    this.errorMessage,
    this.errorType,
    this.isLastKnownFallback = false,
    this.diagnosticReason,
  });

  factory LocationResult.success(
    Position pos, {
    bool isLastKnownFallback = false,
    String source = 'gps_high',
    bool isStale = false,
    String? diagnosticReason,
  }) {
    _logGps(
      '[SafeRoute][GPS] ${pos.latitude}, ${pos.longitude}, '
      'accuracy=${pos.accuracy.toStringAsFixed(1)}m, '
      'timestamp=${pos.timestamp.toIso8601String()}, source=$source',
    );
    return LocationResult(
      success: true,
      position: LatLng(pos.latitude, pos.longitude),
      accuracy: pos.accuracy,
      timestamp: pos.timestamp,
      source: source,
      isStale: isStale,
      isLastKnownFallback: isLastKnownFallback,
      diagnosticReason: diagnosticReason,
    );
  }

  factory LocationResult.failure(
    String message,
    LocationErrorType type, {
    String? diagnosticReason,
  }) {
    return LocationResult(
      success: false,
      source: 'none',
      errorMessage: message,
      errorType: type,
      diagnosticReason: diagnosticReason,
    );
  }
}

class LocationService {
  static Future<LocationResult>? _inFlightRequest;
  static const Duration maxLastKnownAge = Duration(minutes: 30);
  static const Duration staleThreshold = Duration(minutes: 2);
  static const double maxAcceptableLastKnownAccuracyMeters = 1000.0;

  /// Check whether GPS location service is enabled on the device
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Request and verify location permissions, then fetch current GPS coordinates.
  /// Deduplicates concurrent calls, preserves high-accuracy primary requests,
  /// and safely falls back to recent last-known fused position on GNSS timeout.
  static Future<LocationResult> getCurrentLocation({
    bool allowFallback = true,
    Future<bool> Function()? serviceEnabledChecker,
    Future<LocationPermission> Function()? permissionChecker,
    Future<LocationPermission> Function()? permissionRequester,
    Future<Position> Function(LocationSettings settings)? currentPositionFetcher,
    Future<Position?> Function()? lastKnownPositionFetcher,
  }) async {
    final usesDefaultHooks = serviceEnabledChecker == null &&
        permissionChecker == null &&
        permissionRequester == null &&
        currentPositionFetcher == null &&
        lastKnownPositionFetcher == null;

    if (usesDefaultHooks && _inFlightRequest != null) {
      _logGps('[SafeRoute][GPS] Reusing in-flight location request.');
      return _inFlightRequest!;
    }

    final future = _acquireLocationInternal(
      allowFallback: allowFallback,
      serviceEnabledChecker: serviceEnabledChecker ?? Geolocator.isLocationServiceEnabled,
      permissionChecker: permissionChecker ?? Geolocator.checkPermission,
      permissionRequester: permissionRequester ?? Geolocator.requestPermission,
      currentPositionFetcher: currentPositionFetcher ??
          (settings) => Geolocator.getCurrentPosition(locationSettings: settings),
      lastKnownPositionFetcher: lastKnownPositionFetcher ?? Geolocator.getLastKnownPosition,
    );

    if (usesDefaultHooks) {
      _inFlightRequest = future;
    }

    try {
      return await future;
    } finally {
      if (usesDefaultHooks) {
        _inFlightRequest = null;
      }
    }
  }

  static Future<LocationResult> _acquireLocationInternal({
    required bool allowFallback,
    required Future<bool> Function() serviceEnabledChecker,
    required Future<LocationPermission> Function() permissionChecker,
    required Future<LocationPermission> Function() permissionRequester,
    required Future<Position> Function(LocationSettings settings) currentPositionFetcher,
    required Future<Position?> Function() lastKnownPositionFetcher,
  }) async {
    // 1. Check if device location service (GPS) is turned on
    final serviceEnabled = await serviceEnabledChecker();
    if (!serviceEnabled) {
      _logGps('[SafeRoute][GPS] Location service disabled on device.');
      return LocationResult.failure(
        'Location services (GPS) are turned off on your device. Please turn on GPS.',
        LocationErrorType.serviceDisabled,
        diagnosticReason: 'service_disabled',
      );
    }

    // 2. Check permission status
    var permission = await permissionChecker();
    if (permission == LocationPermission.denied) {
      permission = await permissionRequester();
      if (permission == LocationPermission.denied) {
        _logGps('[SafeRoute][GPS] Location permission denied by user.');
        return LocationResult.failure(
          'Location permission was denied. SafeRoute needs GPS access to detect your live position.',
          LocationErrorType.permissionDenied,
          diagnosticReason: 'permission_denied',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _logGps('[SafeRoute][GPS] Location permission permanently denied.');
      return LocationResult.failure(
        'Location permission is permanently denied in settings. Please enable it in App Settings.',
        LocationErrorType.permissionDeniedForever,
        diagnosticReason: 'permission_denied_forever',
      );
    }

    // 3. Acquire live high-accuracy GPS location
    try {
      final position = await currentPositionFetcher(
        const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (_isValidPosition(position)) {
        return LocationResult.success(position, source: 'gps_high');
      }
    } on TimeoutException catch (e) {
      _logGps('[SafeRoute][GPS] High-accuracy fix timed out: $e');
      if (allowFallback) {
        final fallback = await _tryLastKnownOrBalancedFallback(
          lastKnownPositionFetcher: lastKnownPositionFetcher,
          currentPositionFetcher: currentPositionFetcher,
          failureReason: 'high_accuracy_timeout',
        );
        if (fallback != null) return fallback;
      }
      return LocationResult.failure(
        'GPS signal timed out. Move near a window or open area and tap Retry.',
        LocationErrorType.timeout,
        diagnosticReason: 'high_accuracy_timeout: $e',
      );
    } catch (e) {
      _logGps('[SafeRoute][GPS] High-accuracy fix failed ($e); trying fallback.');
      if (allowFallback) {
        final fallback = await _tryLastKnownOrBalancedFallback(
          lastKnownPositionFetcher: lastKnownPositionFetcher,
          currentPositionFetcher: currentPositionFetcher,
          failureReason: 'high_accuracy_error: $e',
        );
        if (fallback != null) return fallback;
      }
      return LocationResult.failure(
        'Failed to acquire live GPS position ($e).',
        LocationErrorType.unknown,
        diagnosticReason: '$e',
      );
    }

    return LocationResult.failure(
      'Unable to determine valid GPS coordinates.',
      LocationErrorType.unknown,
      diagnosticReason: 'invalid_coordinates',
    );
  }

  static Future<LocationResult?> _tryLastKnownOrBalancedFallback({
    required Future<Position?> Function() lastKnownPositionFetcher,
    required Future<Position> Function(LocationSettings settings) currentPositionFetcher,
    required String failureReason,
  }) async {
    try {
      final lastKnown = await lastKnownPositionFetcher();
      if (lastKnown != null && _isValidPosition(lastKnown)) {
        final age = DateTime.now().toUtc().difference(lastKnown.timestamp.toUtc());
        if (age <= maxLastKnownAge &&
            lastKnown.accuracy <= maxAcceptableLastKnownAccuracyMeters) {
          final isStale = age > staleThreshold;
          _logGps(
            '[SafeRoute][GPS] Using last-known fused position (${lastKnown.latitude}, ${lastKnown.longitude}, '
            'accuracy=${lastKnown.accuracy}m, age=${age.inSeconds}s) after $failureReason.',
          );
          return LocationResult.success(
            lastKnown,
            isLastKnownFallback: true,
            source: 'last_known',
            isStale: isStale,
            diagnosticReason: failureReason,
          );
        }
        _logGps(
          '[SafeRoute][GPS] Ignoring stale/inaccurate last-known position (age=${age.inMinutes}m, acc=${lastKnown.accuracy}m).',
        );
      }
    } catch (e) {
      _logGps('[SafeRoute][GPS] getLastKnownPosition failed: $e');
    }

    try {
      final balanced = await currentPositionFetcher(
        const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (_isValidPosition(balanced)) {
        return LocationResult.success(
          balanced,
          isLastKnownFallback: true,
          source: 'network_balanced',
          isStale: false,
          diagnosticReason: failureReason,
        );
      }
    } catch (e) {
      _logGps('[SafeRoute][GPS] Balanced fallback failed: $e');
    }

    return null;
  }

  static bool _isValidPosition(Position pos) {
    return pos.latitude.isFinite &&
        pos.longitude.isFinite &&
        pos.latitude >= -90 &&
        pos.latitude <= 90 &&
        pos.longitude >= -180 &&
        pos.longitude <= 180 &&
        !(pos.latitude == 0.0 && pos.longitude == 0.0);
  }

  /// Open device system location settings
  static Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }

  /// Open app settings if permission was denied permanently
  static Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }
}
