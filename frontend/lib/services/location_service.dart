import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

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
  final String? errorMessage;
  final LocationErrorType? errorType;

  LocationResult({
    required this.success,
    this.position,
    this.accuracy,
    this.errorMessage,
    this.errorType,
  });

  factory LocationResult.success(Position pos) {
    return LocationResult(
      success: true,
      position: LatLng(pos.latitude, pos.longitude),
      accuracy: pos.accuracy,
    );
  }

  factory LocationResult.failure(String message, LocationErrorType type) {
    return LocationResult(
      success: false,
      errorMessage: message,
      errorType: type,
    );
  }
}

class LocationService {
  /// Check whether GPS location service is enabled on the device
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Request and verify location permissions, then fetch current GPS coordinates
  static Future<LocationResult> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Check if device location service (GPS) is turned on
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationResult.failure(
        'Location services (GPS) are turned off on your device. Please turn on GPS.',
        LocationErrorType.serviceDisabled,
      );
    }

    // 2. Check permission status
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return LocationResult.failure(
          'Location permission was denied. SafeRoute needs GPS access to detect your live position.',
          LocationErrorType.permissionDenied,
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationResult.failure(
        'Location permission is permanently denied in settings. Please enable it in App Settings.',
        LocationErrorType.permissionDeniedForever,
      );
    }

    // 3. Acquire live GPS location
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return LocationResult.success(position);
    } catch (e) {
      return LocationResult.failure(
        'Failed to acquire live GPS position: $e',
        LocationErrorType.unknown,
      );
    }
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
