import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

/// Represents a calculated walking route result from the OSRM foot engine.
class RouteResult {
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final String provider;
  final String profile;
  final String routeName;
  final bool isAlternative;

  RouteResult({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    this.provider = 'OpenStreetMap OSRM Foot Engine',
    this.profile = 'foot',
    this.routeName = 'Primary Route',
    this.isAlternative = false,
  });

  /// Formatted walking distance (e.g. "850 m" or "2.4 km")
  String get formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = distanceMeters / 1000.0;
    return '${km.toStringAsFixed(1)} km';
  }

  /// Formatted walking duration (e.g. "18 mins" or "1 hr 15 mins")
  String get formattedDuration {
    if (durationSeconds < 60) {
      return '< 1 min';
    }
    final totalMinutes = (durationSeconds / 60.0).round();
    if (totalMinutes < 60) {
      return '$totalMinutes mins';
    }
    final hours = totalMinutes ~/ 60;
    final remainingMinutes = totalMinutes % 60;
    if (remainingMinutes == 0) {
      return '$hours hr';
    }
    return '$hours hr $remainingMinutes min';
  }

  /// Average walking speed in km/h for verification
  double get walkingSpeedKmh {
    if (durationSeconds <= 0) return 0.0;
    return (distanceMeters / durationSeconds) * 3.6;
  }

  /// Creates a single RouteResult from the first route of an OSRM JSON response
  factory RouteResult.fromJson(Map<String, dynamic> json, {String name = 'Route 1', bool isAlt = false}) {
    final code = json['code']?.toString();
    if (code != 'Ok') {
      final message = json['message']?.toString() ?? 'Routing service reported: $code';
      throw RoutingException('Unable to calculate route: $message', code: code);
    }

    final routes = json['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      throw RoutingException('No route found between the specified points.', code: 'NoRoute');
    }

    return RouteResult.fromRouteData(routes.first as Map<String, dynamic>, name: name, isAlt: isAlt);
  }

  /// Parses an individual route dictionary from OSRM's "routes" list
  factory RouteResult.fromRouteData(Map<String, dynamic> routeData, {String name = 'Route', bool isAlt = false}) {
    final distance = (routeData['distance'] as num?)?.toDouble() ?? 0.0;
    final duration = (routeData['duration'] as num?)?.toDouble() ?? 0.0;

    final geometry = routeData['geometry'] as Map<String, dynamic>?;
    if (geometry == null) {
      throw RoutingException('Route data is missing geometry information.', code: 'MissingGeometry');
    }

    final coordinates = geometry['coordinates'] as List<dynamic>?;
    if (coordinates == null || coordinates.isEmpty) {
      throw RoutingException('Route geometry coordinates are empty.', code: 'EmptyCoordinates');
    }

    final List<LatLng> latLngPoints = [];
    for (final coord in coordinates) {
      if (coord is List && coord.length >= 2) {
        // GeoJSON specification: coordinates are [longitude, latitude]
        final lon = (coord[0] as num).toDouble();
        final lat = (coord[1] as num).toDouble();
        latLngPoints.add(LatLng(lat, lon));
      }
    }

    if (latLngPoints.isEmpty) {
      throw RoutingException('Failed to decode route geometry coordinates.', code: 'DecodeError');
    }

    return RouteResult(
      points: latLngPoints,
      distanceMeters: distance,
      durationSeconds: duration,
      provider: 'OpenStreetMap OSRM Foot Engine',
      profile: 'foot',
      routeName: name,
      isAlternative: isAlt,
    );
  }
}

/// Custom exception for routing errors
class RoutingException implements Exception {
  final String message;
  final String? code;

  RoutingException(this.message, {this.code});

  @override
  String toString() => message;
}

class _CachedRouteEntry {
  final List<RouteResult> routes;
  final DateTime cachedAt;
  const _CachedRouteEntry(this.routes, this.cachedAt);
}

/// Service that communicates with the OpenStreetMap OSRM foot routing endpoint.
/// Strictly uses genuine pedestrian/foot walking profiles.
/// Supports multiple alternative walking routes (Stage 7).
class RoutingService {
  // Descriptive User-Agent following OpenStreetMap API usage policies
  static const String _userAgent = 'SafeRoute-WomenSafetyApp/1.0 (com.saferoute.saferoute_app)';

  // OpenStreetMap Deutschland dedicated OSRM routed-foot server
  static const String _osrmFootBaseUrl = 'https://routing.openstreetmap.de/routed-foot/route/v1/foot';

  static final Map<String, _CachedRouteEntry> _routeCache = {};
  static const Duration _routeCacheTtl = Duration(minutes: 5);

  static void clearCache() => _routeCache.clear();

  static String _routeKey(LatLng start, LatLng dest) =>
      '${start.latitude.toStringAsFixed(4)},${start.longitude.toStringAsFixed(4)}->'
      '${dest.latitude.toStringAsFixed(4)},${dest.longitude.toStringAsFixed(4)}';

  /// Calculates a single walking route between [start] and [destination].
  /// Kept for backward compatibility.
  static Future<RouteResult> getWalkingRoute({
    required LatLng start,
    required LatLng destination,
    http.Client? client,
  }) async {
    final routes = await getWalkingRoutes(start: start, destination: destination, client: client);
    return routes.first;
  }

  /// Calculates multiple alternative walking routes between [start] and [destination] (Stage 7).
  /// Requests up to 3 alternative walking paths from OSRM.
  static Future<List<RouteResult>> getWalkingRoutes({
    required LatLng start,
    required LatLng destination,
    http.Client? client,
  }) async {
    // Validate coordinates
    if (start.latitude == destination.latitude && start.longitude == destination.longitude) {
      return [
        RouteResult(
          points: [start],
          distanceMeters: 0.0,
          durationSeconds: 0.0,
          routeName: 'Direct Path',
        ),
      ];
    }

    final cacheKey = _routeKey(start, destination);
    if (client == null) {
      final cached = _routeCache[cacheKey];
      if (cached != null && DateTime.now().difference(cached.cachedAt) <= _routeCacheTtl) {
        return cached.routes;
      }
    }

    final httpClient = client ?? http.Client();

    // Coordinates in OSRM URL format: {lon1},{lat1};{lon2},{lat2}
    final coordinatesPath = '${start.longitude},${start.latitude};${destination.longitude},${destination.latitude}';
    final queryParams = {
      'overview': 'full',
      'geometries': 'geojson',
      'steps': 'false',
      'alternatives': '3', // Request up to 3 alternative routes
    };

    final uri = Uri.parse('$_osrmFootBaseUrl/$coordinatesPath').replace(queryParameters: queryParams);

    try {
      final response = await httpClient
          .get(
            uri,
            headers: {
              'User-Agent': _userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final code = data['code']?.toString();
        if (code != 'Ok') {
          final message = data['message']?.toString() ?? 'Routing service reported: $code';
          throw RoutingException('Unable to calculate route: $message', code: code);
        }

        final rawRoutes = data['routes'] as List<dynamic>?;
        if (rawRoutes == null || rawRoutes.isEmpty) {
          throw RoutingException('No walking route found between the specified points.', code: 'NoRoute');
        }

        final List<RouteResult> parsedRoutes = [];
        for (int i = 0; i < rawRoutes.length; i++) {
          final r = rawRoutes[i] as Map<String, dynamic>;
          parsedRoutes.add(
            RouteResult.fromRouteData(
              r,
              name: 'Route ${i + 1}',
              isAlt: i > 0,
            ),
          );
        }

        // If OSRM returned only 1 route and distance > 300m, attempt to find a via-waypoint alternative
        if (parsedRoutes.length == 1 && parsedRoutes.first.distanceMeters > 300) {
          final altRoute = await _tryFetchViaAlternative(start, destination, httpClient);
          if (altRoute != null) {
            parsedRoutes.add(altRoute);
          }
        }

        if (client == null && parsedRoutes.isNotEmpty) {
          _routeCache[cacheKey] = _CachedRouteEntry(parsedRoutes, DateTime.now());
        }

        return parsedRoutes;
      } else if (response.statusCode == 429) {
        throw RoutingException(
          'OSRM routing rate limit reached. Please wait a moment before trying again.',
          code: 'RateLimited',
        );
      } else if (response.statusCode == 400) {
        final Map<String, dynamic>? data = _tryDecodeJson(response.body);
        final code = data?['code']?.toString() ?? 'InvalidRequest';
        final msg = data?['message']?.toString() ?? 'Invalid coordinates or route request.';
        throw RoutingException(msg, code: code);
      } else {
        throw RoutingException(
          'Routing service returned status code ${response.statusCode}.',
          code: 'HttpStatus${response.statusCode}',
        );
      }
    } on SocketException {
      throw RoutingException(
        'No internet connection. Please check your network to calculate walking routes.',
        code: 'NetworkError',
      );
    } on TimeoutException {
      throw RoutingException(
        'Walking route request timed out. Please check your network and try again.',
        code: 'Timeout',
      );
    } on FormatException {
      throw RoutingException(
        'Unexpected response format from walking routing service.',
        code: 'InvalidFormat',
      );
    } catch (e) {
      if (e is RoutingException) rethrow;
      throw RoutingException('Failed to calculate route: $e');
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  /// Attempts to query a via-waypoint alternative if OSRM returned only a single path
  static Future<RouteResult?> _tryFetchViaAlternative(
    LatLng start,
    LatLng dest,
    http.Client client,
  ) async {
    try {
      // Calculate perpendicular midpoint detour (~250m offset)
      final midLat = (start.latitude + dest.latitude) / 2.0;
      final midLon = (start.longitude + dest.longitude) / 2.0;
      final dLat = dest.latitude - start.latitude;
      final dLon = dest.longitude - start.longitude;

      // Perpendicular vector normalized
      const offset = 0.0025; // roughly 250m
      final viaLat = midLat - (dLon.sign * offset);
      final viaLon = midLon + (dLat.sign * offset);

      final coordinatesPath =
          '${start.longitude},${start.latitude};$viaLon,$viaLat;${dest.longitude},${dest.latitude}';
      final uri = Uri.parse('$_osrmFootBaseUrl/$coordinatesPath')
          .replace(queryParameters: {'overview': 'full', 'geometries': 'geojson'});

      final res = await client
          .get(uri, headers: {'User-Agent': _userAgent, 'Accept': 'application/json'})
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['code'] == 'Ok' && (data['routes'] as List).isNotEmpty) {
          return RouteResult.fromRouteData(
            data['routes'][0],
            name: 'Route 2 (Alternative Path)',
            isAlt: true,
          );
        }
      }
    } catch (_) {
      // Graceful fallback: return null if via alternative query fails
    }
    return null;
  }

  static Map<String, dynamic>? _tryDecodeJson(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }
}
