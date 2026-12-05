// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'api_service.dart';

class HelpPoint {
  final String osmId;
  final String name;
  final String category; // 'Police Station' or 'Hospital'
  final LatLng point;
  final double distanceMeters;
  final String locationText;
  final String? openingHours;
  final String source;
  final bool isVerifiedOpen;

  const HelpPoint({
    required this.osmId,
    required this.name,
    required this.category,
    required this.point,
    required this.distanceMeters,
    required this.locationText,
    this.openingHours,
    this.source = 'OpenStreetMap',
    this.isVerifiedOpen = false,
  });

  bool get isPolice => category == 'Police Station';

  String get formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m away';
    }
    return '${(distanceMeters / 1000.0).toStringAsFixed(1)} km away';
  }

  String get directionsUrl {
    return 'https://www.google.com/maps/dir/?api=1&destination='
        '${point.latitude.toStringAsFixed(6)},${point.longitude.toStringAsFixed(6)}&travelmode=walking';
  }

  String get geoUri {
    final lat = point.latitude.toStringAsFixed(6);
    final lng = point.longitude.toStringAsFixed(6);
    return 'geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(name)})';
  }

  factory HelpPoint.fromJson(Map<String, dynamic> json) {
    return HelpPoint(
      osmId: json['osm_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Help Point (OSM)',
      category: json['category']?.toString() ?? 'Hospital',
      point: LatLng(
        (json['latitude'] as num).toDouble(),
        (json['longitude'] as num).toDouble(),
      ),
      distanceMeters: (json['distance_meters'] as num?)?.toDouble() ?? 0.0,
      locationText: json['location_text']?.toString() ?? 'Location via OpenStreetMap',
      openingHours: json['opening_hours']?.toString(),
      source: json['source']?.toString() ?? 'OpenStreetMap',
      isVerifiedOpen: json['is_verified_open'] as bool? ?? false,
    );
  }
}

class DirectionsLaunchResult {
  final bool success;
  final String? launchedVia;
  final String? errorMessage;

  const DirectionsLaunchResult({
    required this.success,
    this.launchedVia,
    this.errorMessage,
  });
}

class NearbyHelpPointsResult {
  final List<HelpPoint> places;
  final bool dataAvailable;
  final String sourceNotice;
  final String? errorMessage;
  final bool isCached;

  const NearbyHelpPointsResult({
    required this.places,
    required this.dataAvailable,
    required this.sourceNotice,
    this.errorMessage,
    this.isCached = false,
  });

  NearbyHelpPointsResult asCached() => NearbyHelpPointsResult(
        places: places,
        dataAvailable: dataAvailable,
        sourceNotice: 'Cached OpenStreetMap results (refreshing in background). $sourceNotice',
        errorMessage: errorMessage,
        isCached: true,
      );
}

class _CachedHelpPointsEntry {
  final NearbyHelpPointsResult result;
  final DateTime cachedAt;
  const _CachedHelpPointsEntry(this.result, this.cachedAt);
}

/// Service fetching genuine nearby police stations and hospitals from SafeRoute backend
/// or directly from OpenStreetMap Overpass mirrors and Nominatim fallback.
/// Never invents fake police stations or hospitals.
class HelpPointsService {
  static const String defaultSourceNotice =
      'Locations sourced from OpenStreetMap contributors. SafeRoute cannot verify '
      'whether any police station or hospital is currently open or staffed.';

  static const List<String> _overpassEndpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  ];
  static const String _nominatimUrl = 'https://nominatim.openstreetmap.org/search';
  static const String _userAgent = 'SafeRoute-WomenSafetyApp/1.0 (Stage9-NearbyHelp)';
  static const Distance _distance = Distance();
  static const MethodChannel _deviceChannel = MethodChannel('com.saferoute.saferoute_app/device_actions');

  static final Map<String, _CachedHelpPointsEntry> _cache = {};
  static final Map<String, Future<NearbyHelpPointsResult>> _inFlight = {};
  static const Duration cacheTtl = Duration(minutes: 10);

  static void clearCache() {
    _cache.clear();
    _inFlight.clear();
  }

  static String _cacheKey(LatLng loc, int radiusMeters, String? categoryFilter) =>
      '${loc.latitude.toStringAsFixed(2)},${loc.longitude.toStringAsFixed(2)}:$radiusMeters:${categoryFilter ?? 'all'}';

  /// Returns unexpired cached help points immediately if available.
  static NearbyHelpPointsResult? getCachedNearbyHelpPoints({
    required LatLng userLocation,
    int radiusMeters = 8000,
    String? categoryFilter,
    DateTime? now,
  }) {
    final entry = _cache[_cacheKey(userLocation, radiusMeters, categoryFilter)];
    if (entry == null) return null;
    final currentTime = now ?? DateTime.now();
    if (currentTime.difference(entry.cachedAt) > cacheTtl) {
      return null;
    }
    return entry.result.asCached();
  }

  /// Seeds cache for deterministic testing or pre-warmed results.
  static void putCachedNearbyHelpPoints({
    required LatLng userLocation,
    int radiusMeters = 8000,
    String? categoryFilter,
    required NearbyHelpPointsResult result,
    DateTime? cachedAt,
  }) {
    _cache[_cacheKey(userLocation, radiusMeters, categoryFilter)] =
        _CachedHelpPointsEntry(result, cachedAt ?? DateTime.now());
  }

  static Future<NearbyHelpPointsResult> fetchNearbyHelpPoints({
    required LatLng userLocation,
    int radiusMeters = 8000,
    String? categoryFilter, // 'police' or 'hospital' or null
    http.Client? client,
    bool allowDirectOsmFallback = true,
  }) async {
    final key = _cacheKey(userLocation, radiusMeters, categoryFilter);
    if (client == null) {
      final existing = _inFlight[key];
      if (existing != null) return existing;
    }

    final future = _fetchNearbyHelpPointsInternal(
      userLocation: userLocation,
      radiusMeters: radiusMeters,
      categoryFilter: categoryFilter,
      client: client,
      allowDirectOsmFallback: allowDirectOsmFallback,
    );

    if (client == null) {
      _inFlight[key] = future;
    }

    try {
      final res = await future;
      if (res.dataAvailable && res.places.isNotEmpty) {
        putCachedNearbyHelpPoints(
          userLocation: userLocation,
          radiusMeters: radiusMeters,
          categoryFilter: categoryFilter,
          result: res,
        );
      }
      return res;
    } finally {
      if (client == null) {
        _inFlight.remove(key);
      }
    }
  }

  static Future<NearbyHelpPointsResult> _fetchNearbyHelpPointsInternal({
    required LatLng userLocation,
    int radiusMeters = 8000,
    String? categoryFilter,
    http.Client? client,
    bool allowDirectOsmFallback = true,
  }) async {
    final httpClient = client ?? http.Client();
    final queryParams = <String, String>{
      'lat': userLocation.latitude.toString(),
      'lng': userLocation.longitude.toString(),
      'radius_meters': radiusMeters.toString(),
      'category': ?categoryFilter,
    };
    final backendUri =
        Uri.parse('${ApiService.baseUrl}/help-points/nearby').replace(queryParameters: queryParams);

    try {
      final response = await httpClient.get(backendUri).timeout(const Duration(milliseconds: 2500));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final placesJson = data['places'] as List<dynamic>? ?? [];
        final places = placesJson.map((e) => HelpPoint.fromJson(e as Map<String, dynamic>)).toList();
        return NearbyHelpPointsResult(
          places: places,
          dataAvailable: data['data_available'] as bool? ?? true,
          sourceNotice: data['source_notice']?.toString() ?? defaultSourceNotice,
          errorMessage: data['error_message']?.toString(),
        );
      }
      if (!allowDirectOsmFallback) {
        return NearbyHelpPointsResult(
          places: const [],
          dataAvailable: false,
          sourceNotice: defaultSourceNotice,
          errorMessage: 'Help points service returned HTTP ${response.statusCode}.',
        );
      }
      return await _fetchDirectlyFromOsm(
        userLocation: userLocation,
        radiusMeters: radiusMeters,
        categoryFilter: categoryFilter,
        httpClient: httpClient,
      );
    } on SocketException {
      if (!allowDirectOsmFallback) {
        return const NearbyHelpPointsResult(
          places: [],
          dataAvailable: false,
          sourceNotice: defaultSourceNotice,
          errorMessage: 'No internet connection or service unreachable.',
        );
      }
      return await _fetchDirectlyFromOsm(
        userLocation: userLocation,
        radiusMeters: radiusMeters,
        categoryFilter: categoryFilter,
        httpClient: httpClient,
      );
    } on TimeoutException {
      if (!allowDirectOsmFallback) {
        return const NearbyHelpPointsResult(
          places: [],
          dataAvailable: false,
          sourceNotice: defaultSourceNotice,
          errorMessage: 'Request timed out while loading nearby help points.',
        );
      }
      return await _fetchDirectlyFromOsm(
        userLocation: userLocation,
        radiusMeters: radiusMeters,
        categoryFilter: categoryFilter,
        httpClient: httpClient,
      );
    } catch (e) {
      return NearbyHelpPointsResult(
        places: const [],
        dataAvailable: false,
        sourceNotice: defaultSourceNotice,
        errorMessage: 'Could not load nearby help points: $e',
      );
    } finally {
      if (client == null) httpClient.close();
    }
  }

  /// Queries Overpass mirrors using exact tag filters, falling back to genuine
  /// OpenStreetMap Nominatim amenity search if Overpass instances time out or fail.
  static Future<NearbyHelpPointsResult> _fetchDirectlyFromOsm({
    required LatLng userLocation,
    required int radiusMeters,
    String? categoryFilter,
    required http.Client httpClient,
  }) async {
    final query = '[out:json][timeout:8];'
        '('
        'node["amenity"="police"](around:$radiusMeters,${userLocation.latitude},${userLocation.longitude});'
        'way["amenity"="police"](around:$radiusMeters,${userLocation.latitude},${userLocation.longitude});'
        'node["amenity"="hospital"](around:$radiusMeters,${userLocation.latitude},${userLocation.longitude});'
        'way["amenity"="hospital"](around:$radiusMeters,${userLocation.latitude},${userLocation.longitude});'
        ');'
        'out center 25;';

    String? lastError;

    // 1. Try Overpass primary and mirror endpoints
    for (final endpoint in _overpassEndpoints) {
      try {
        final response = await httpClient
            .post(
              Uri.parse(endpoint),
              headers: {'User-Agent': _userAgent, 'Accept': 'application/json'},
              body: {'data': query},
            )
            .timeout(const Duration(milliseconds: 3500));

        if (response.statusCode == 200) {
          final payload = jsonDecode(response.body) as Map<String, dynamic>;
          final elements = payload['elements'] as List<dynamic>? ?? [];
          final places = parseOverpassElements(
            elements: elements,
            userLocation: userLocation,
            categoryFilter: categoryFilter,
          );
          return NearbyHelpPointsResult(
            places: places,
            dataAvailable: true,
            sourceNotice: defaultSourceNotice,
          );
        }
        lastError = 'OpenStreetMap Overpass returned HTTP ${response.statusCode}.';
      } on SocketException {
        lastError = 'No internet connection. Cannot fetch OpenStreetMap nearby help points.';
      } on TimeoutException {
        lastError = 'OpenStreetMap query timed out. Please retry.';
      } catch (e) {
        lastError = 'Failed to query OpenStreetMap Overpass: $e';
      }
    }

    // 2. Fallback to genuine OpenStreetMap Nominatim bounded amenity search
    return await _queryNominatimFallback(
      userLocation: userLocation,
      radiusMeters: radiusMeters,
      categoryFilter: categoryFilter,
      httpClient: httpClient,
      previousError: lastError,
    );
  }

  static Future<NearbyHelpPointsResult> _queryNominatimFallback({
    required LatLng userLocation,
    required int radiusMeters,
    String? categoryFilter,
    required http.Client httpClient,
    String? previousError,
  }) async {
    final searchRadius = math.max(radiusMeters, 10000);
    final dlat = searchRadius / 111320.0;
    final cosLat = math.max(0.2, math.cos(userLocation.latitude * math.pi / 180.0));
    final dlng = searchRadius / (111320.0 * cosLat);
    final viewbox =
        '${(userLocation.longitude - dlng).toStringAsFixed(5)},'
        '${(userLocation.latitude + dlat).toStringAsFixed(5)},'
        '${(userLocation.longitude + dlng).toStringAsFixed(5)},'
        '${(userLocation.latitude - dlat).toStringAsFixed(5)}';

    final List<String> typesToQuery = [];
    if (categoryFilter == null || categoryFilter.toLowerCase().contains('police')) {
      typesToQuery.add('police');
    }
    if (categoryFilter == null || categoryFilter.toLowerCase() == 'hospital') {
      typesToQuery.add('hospital');
    }

    final List<HelpPoint> combined = [];
    final Set<String> seenIds = {};
    bool anySuccess = false;
    String? nomError;

    for (int i = 0; i < typesToQuery.length; i++) {
      final osmType = typesToQuery[i];
      if (i > 0) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
      }
      final uri = Uri.parse(_nominatimUrl).replace(queryParameters: {
        'q': osmType,
        'format': 'jsonv2',
        'addressdetails': '1',
        'limit': '10',
        'bounded': '1',
        'viewbox': viewbox,
      });

      try {
        final response = await httpClient
            .get(uri, headers: {'User-Agent': _userAgent, 'Accept': 'application/json'})
            .timeout(const Duration(seconds: 8));

        if (response.statusCode == 200) {
          anySuccess = true;
          final rawItems = jsonDecode(response.body) as List<dynamic>;
          for (final item in parseNominatimItems(
            rawItems: rawItems,
            userLocation: userLocation,
            expectedType: osmType,
          )) {
            if (!seenIds.contains(item.osmId)) {
              seenIds.add(item.osmId);
              combined.add(item);
            }
          }
        } else {
          nomError = 'OpenStreetMap Nominatim returned HTTP ${response.statusCode}.';
        }
      } on SocketException {
        nomError = 'No internet connection. Cannot fetch OpenStreetMap nearby help points.';
      } on TimeoutException {
        nomError = 'OpenStreetMap query timed out. Please retry.';
      } catch (e) {
        nomError = 'Failed to parse OpenStreetMap places: $e';
      }
    }

    if (anySuccess) {
      combined.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      return NearbyHelpPointsResult(
        places: combined,
        dataAvailable: true,
        sourceNotice: defaultSourceNotice,
      );
    }

    return NearbyHelpPointsResult(
      places: const [],
      dataAvailable: false,
      sourceNotice: defaultSourceNotice,
      errorMessage: nomError ?? previousError ?? 'OpenStreetMap servers are currently unavailable.',
    );
  }

  static List<HelpPoint> parseOverpassElements({
    required List<dynamic> elements,
    required LatLng userLocation,
    String? categoryFilter,
  }) {
    final List<HelpPoint> results = [];
    final Set<String> seenIds = {};

    for (final raw in elements) {
      if (raw is! Map<String, dynamic>) continue;
      final tags = (raw['tags'] as Map<String, dynamic>?) ?? {};
      final amenity = tags['amenity']?.toString() ?? '';
      String category;
      if (amenity == 'police') {
        category = 'Police Station';
      } else if (amenity == 'hospital') {
        category = 'Hospital';
      } else {
        continue;
      }

      if (categoryFilter != null &&
          categoryFilter.toLowerCase() != amenity &&
          categoryFilter.toLowerCase() != category.toLowerCase()) {
        continue;
      }

      double? lat = (raw['lat'] as num?)?.toDouble();
      double? lon = (raw['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) {
        final center = raw['center'] as Map<String, dynamic>?;
        lat = (center?['lat'] as num?)?.toDouble();
        lon = (center?['lon'] as num?)?.toDouble();
      }
      if (lat == null || lon == null) continue;

      final osmId = '${raw['type'] ?? 'node'}/${raw['id'] ?? ''}';
      if (seenIds.contains(osmId)) continue;
      seenIds.add(osmId);

      final rawName = tags['name']?.toString().trim() ?? '';
      final name = rawName.isNotEmpty ? rawName : 'Unnamed $category (OSM)';

      final addrParts = [
        tags['addr:housenumber']?.toString(),
        tags['addr:street']?.toString(),
        tags['addr:suburb']?.toString(),
        tags['addr:city']?.toString(),
      ].where((p) => p != null && p.trim().isNotEmpty).map((p) => p!.trim()).toList();

      final locationText = addrParts.isNotEmpty
          ? addrParts.join(', ')
          : 'Coordinates: ${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';

      final point = LatLng(lat, lon);
      final dist = _distance.as(LengthUnit.Meter, userLocation, point);

      results.add(
        HelpPoint(
          osmId: osmId,
          name: name,
          category: category,
          point: point,
          distanceMeters: dist,
          locationText: locationText,
          openingHours: tags['opening_hours']?.toString(),
          source: 'OpenStreetMap',
          isVerifiedOpen: false,
        ),
      );
    }

    results.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return results;
  }

  static List<HelpPoint> parseNominatimItems({
    required List<dynamic> rawItems,
    required LatLng userLocation,
    required String expectedType,
  }) {
    final category = expectedType == 'police' ? 'Police Station' : 'Hospital';
    final List<HelpPoint> results = [];

    for (final raw in rawItems) {
      if (raw is! Map<String, dynamic>) continue;
      if (raw['category']?.toString() != 'amenity' || raw['type']?.toString() != expectedType) {
        continue;
      }

      final lat = double.tryParse(raw['lat']?.toString() ?? '');
      final lon = double.tryParse(raw['lon']?.toString() ?? '');
      if (lat == null || lon == null) continue;

      final osmId = '${raw['osm_type'] ?? 'node'}/${raw['osm_id'] ?? raw['place_id'] ?? ''}';
      final display = raw['display_name']?.toString().trim() ?? '';
      var rawName = raw['name']?.toString().trim() ?? '';
      if (rawName.isEmpty && display.isNotEmpty) {
        rawName = display.split(',').first.trim();
      }
      final name = rawName.isNotEmpty ? rawName : 'Unnamed $category (OSM)';

      final addr = raw['address'] as Map<String, dynamic>? ?? {};
      final addrParts = [
        addr['road']?.toString(),
        addr['suburb']?.toString(),
        (addr['city'] ?? addr['town'])?.toString(),
      ].where((p) => p != null && p.trim().isNotEmpty).map((p) => p!.trim()).toList();

      String locationText;
      if (addrParts.isNotEmpty) {
        locationText = addrParts.join(', ');
      } else if (display.isNotEmpty) {
        final segs = display.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        locationText = segs.length > 1 ? segs.skip(1).take(3).join(', ') : display;
      } else {
        locationText = 'Coordinates: ${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';
      }

      final point = LatLng(lat, lon);
      results.add(
        HelpPoint(
          osmId: osmId,
          name: name,
          category: category,
          point: point,
          distanceMeters: _distance.as(LengthUnit.Meter, userLocation, point),
          locationText: locationText,
          source: 'OpenStreetMap (Nominatim)',
          isVerifiedOpen: false,
        ),
      );
    }

    return results;
  }

  /// Tries opening directions in an installed map app first (`geo:` URI),
  /// automatically falling back to opening the Google Maps HTTPS URL in a web browser.
  static Future<DirectionsLaunchResult> openDirections(
    HelpPoint place, {
    Future<dynamic> Function(String method, Map<String, dynamic> args)? channelInvoker,
  }) async {
    final lat = place.point.latitude;
    final lng = place.point.longitude;
    if (!lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180 ||
        (lat == 0.0 && lng == 0.0)) {
      return DirectionsLaunchResult(
        success: false,
        errorMessage: 'Invalid destination coordinates for ${place.name}.',
      );
    }

    final httpsUrl = place.directionsUrl;
    final geoUrl = place.geoUri;

    Future<dynamic> invoke(String method, Map<String, dynamic> args) {
      if (channelInvoker != null) {
        return channelInvoker(method, args);
      }
      return _deviceChannel.invokeMethod<dynamic>(method, args);
    }

    try {
      final response = await invoke('openDirections', {
        'url': httpsUrl,
        'geoUrl': geoUrl,
      });

      if (response is Map) {
        final ok = response['success'] == true;
        final via = response['launchedVia']?.toString();
        final err = response['error']?.toString();
        if (ok) {
          return DirectionsLaunchResult(success: true, launchedVia: via ?? 'external');
        }
        return DirectionsLaunchResult(
          success: false,
          errorMessage: err ?? 'No map app or web browser available to open directions.',
        );
      }

      if (response == true) {
        return const DirectionsLaunchResult(success: true, launchedVia: 'external');
      }
    } catch (_) {
      // Fallback to basic openUrl method if openDirections handler is unavailable
    }

    try {
      final fallbackOk = await invoke('openUrl', {'url': httpsUrl});
      if (fallbackOk == true) {
        return const DirectionsLaunchResult(success: true, launchedVia: 'browser');
      }
    } catch (e) {
      return DirectionsLaunchResult(
        success: false,
        errorMessage: 'Unable to launch map app or browser ($e).',
      );
    }

    return const DirectionsLaunchResult(
      success: false,
      errorMessage: 'No map app or web browser is available on this device to open directions.',
    );
  }
}
