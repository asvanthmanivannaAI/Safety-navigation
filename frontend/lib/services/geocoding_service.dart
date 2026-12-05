import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class SearchResult {
  final String placeId;
  final String name;
  final String displayName;
  final LatLng point;
  final String type;
  final String? city;
  final String? country;

  SearchResult({
    required this.placeId,
    required this.name,
    required this.displayName,
    required this.point,
    required this.type,
    this.city,
    this.country,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    final lat = double.tryParse(json['lat']?.toString() ?? '') ?? 0.0;
    final lon = double.tryParse(json['lon']?.toString() ?? '') ?? 0.0;
    final rawName = json['name']?.toString() ?? '';
    final displayName = json['display_name']?.toString() ?? '';

    // If 'name' is empty in the response, extract the first segment of display_name
    final name = rawName.trim().isNotEmpty ? rawName.trim() : displayName.split(',').first.trim();

    final address = json['address'] as Map<String, dynamic>?;
    final city = address?['city'] ?? address?['town'] ?? address?['village'] ?? address?['suburb'] ?? address?['county'];
    final country = address?['country'];

    return SearchResult(
      placeId: json['place_id']?.toString() ?? '${lat}_$lon',
      name: name,
      displayName: displayName,
      point: LatLng(lat, lon),
      type: json['type']?.toString() ?? 'destination',
      city: city?.toString(),
      country: country?.toString(),
    );
  }

  /// Compact formatted address summary without repeating the title name
  String get shortAddress {
    final segments = displayName.split(',');
    if (segments.length > 1) {
      return segments.skip(1).take(3).map((s) => s.trim()).join(', ');
    }
    return displayName;
  }
}

class GeocodingException implements Exception {
  final String message;
  GeocodingException(this.message);

  @override
  String toString() => message;
}

class ReverseGeocodeResult {
  final String primaryLabel;
  final String? secondaryLabel;
  final bool hasBuildingOrLandmark;
  final String? placeCategory;
  final bool fromCache;

  const ReverseGeocodeResult({
    required this.primaryLabel,
    this.secondaryLabel,
    this.hasBuildingOrLandmark = false,
    this.placeCategory,
    this.fromCache = false,
  });

  String get compactLabel => secondaryLabel != null && secondaryLabel!.isNotEmpty
      ? '$primaryLabel · $secondaryLabel'
      : primaryLabel;

  ReverseGeocodeResult asCached() => ReverseGeocodeResult(
        primaryLabel: primaryLabel,
        secondaryLabel: secondaryLabel,
        hasBuildingOrLandmark: hasBuildingOrLandmark,
        placeCategory: placeCategory,
        fromCache: true,
      );
}

class _CachedReverseEntry {
  final ReverseGeocodeResult result;
  final DateTime cachedAt;
  const _CachedReverseEntry(this.result, this.cachedAt);
}

class GeocodingService {
  // Nominatim requires a descriptive User-Agent header with application name & identifier
  static const String _userAgent = 'SafeRoute-WomenSafetyApp/1.0 (com.saferoute.saferoute_app)';
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org/search';
  static const String _nominatimReverseUrl = 'https://nominatim.openstreetmap.org/reverse';
  static const List<String> _overpassEndpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
  ];

  static final Map<String, _CachedReverseEntry> _reverseCache = {};
  static final Map<String, Future<ReverseGeocodeResult?>> _inFlightReverse = {};
  static const Duration _landmarkCacheTtl = Duration(minutes: 15);
  static const Duration _fallbackCacheTtl = Duration(minutes: 2);

  /// Clears in-memory reverse-geocoding cache (used in tests).
  static void clearReverseCache() {
    _reverseCache.clear();
    _inFlightReverse.clear();
  }

  static String _gridKey(LatLng point) =>
      '${point.latitude.toStringAsFixed(3)},${point.longitude.toStringAsFixed(3)}';

  /// Returns cached reverse-geocoded place if present and unexpired.
  static ReverseGeocodeResult? getCachedReverseGeocode(LatLng point, {DateTime? now}) {
    final entry = _reverseCache[_gridKey(point)];
    if (entry == null) return null;
    final ttl = entry.result.hasBuildingOrLandmark ? _landmarkCacheTtl : _fallbackCacheTtl;
    if ((now ?? DateTime.now()).difference(entry.cachedAt) > ttl) {
      return null;
    }
    return entry.result.asCached();
  }

  /// Reverse-geocodes a single GPS coordinate into the best available verified
  /// college/campus, hospital, school, landmark, facility, street, or locality.
  /// Deduplicates concurrent requests and caches by ~110m grid cell.
  static Future<ReverseGeocodeResult?> reverseGeocode({
    required LatLng point,
    http.Client? client,
    bool enableNearbyPoiLookup = true,
  }) async {
    if (!point.latitude.isFinite || !point.longitude.isFinite) return null;
    final key = _gridKey(point);

    // Return fresh cache immediately when no custom mock client is injected
    if (client == null) {
      final cached = getCachedReverseGeocode(point);
      if (cached != null) return cached;
      final existing = _inFlightReverse[key];
      if (existing != null) return existing;
    }

    final future = _performSmartReverseGeocode(
      point: point,
      client: client,
      enableNearbyPoiLookup: enableNearbyPoiLookup,
    );

    if (client == null) {
      _inFlightReverse[key] = future;
    }

    try {
      final result = await future;
      if (result != null && client == null) {
        _reverseCache[key] = _CachedReverseEntry(result, DateTime.now());
      }
      return result;
    } finally {
      if (client == null) {
        _inFlightReverse.remove(key);
      }
    }
  }

  static Future<ReverseGeocodeResult?> _performSmartReverseGeocode({
    required LatLng point,
    http.Client? client,
    required bool enableNearbyPoiLookup,
  }) async {
    final httpClient = client ?? http.Client();
    final uri = Uri.parse(_nominatimReverseUrl).replace(queryParameters: {
      'format': 'jsonv2',
      'lat': point.latitude.toStringAsFixed(6),
      'lon': point.longitude.toStringAsFixed(6),
      'zoom': '18',
      'addressdetails': '1',
      'namedetails': '1',
      'accept-language': 'en',
    });

    String? road;
    String? locality;
    String? displayFallback;

    try {
      final response = await httpClient
          .get(
            uri,
            headers: {
              'User-Agent': _userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final address = (data['address'] as Map<String, dynamic>?) ?? const {};
        final category = (data['category']?.toString() ?? '').toLowerCase();
        final placeType = (data['type']?.toString() ?? '').toLowerCase();

        final campusOrHospitalFromAddress = [
          address['university'],
          address['college'],
          address['hospital'],
          address['school'],
        ].map((v) => v?.toString().trim() ?? '').firstWhere((v) => v.isNotEmpty, orElse: () => '');

        final rawName = (data['name']?.toString() ?? '').trim();
        final isLowPriorityTransitOrRoad = category == 'highway' ||
            placeType == 'bus_stop' ||
            placeType == 'footway' ||
            placeType == 'residential' ||
            placeType == 'unclassified';

        final landmark = campusOrHospitalFromAddress.isNotEmpty
            ? campusOrHospitalFromAddress
            : (!isLowPriorityTransitOrRoad && rawName.isNotEmpty
                ? rawName
                : [
                    address['amenity'],
                    address['public_building'],
                    address['building'],
                    address['tourism'],
                  ]
                    .map((v) => v?.toString().trim() ?? '')
                    .firstWhere((v) => v.isNotEmpty, orElse: () => ''));

        road = [
          address['road'],
          address['pedestrian'],
          address['footway'],
        ].map((v) => v?.toString().trim() ?? '').firstWhere((v) => v.isNotEmpty, orElse: () => '');

        locality = [
          address['neighbourhood'],
          address['suburb'],
          address['city_district'],
          address['city'],
          address['town'],
          address['village'],
        ].map((v) => v?.toString().trim() ?? '').firstWhere((v) => v.isNotEmpty, orElse: () => '');

        final isHighConfidenceCampusOrPoi = campusOrHospitalFromAddress.isNotEmpty ||
            (!isLowPriorityTransitOrRoad &&
                const {
                  'university',
                  'college',
                  'hospital',
                  'school',
                  'police',
                  'tourism',
                  'historic',
                }.contains(placeType));

        if (isHighConfidenceCampusOrPoi && landmark.isNotEmpty && landmark != road) {
          final secondary = road.isNotEmpty
              ? road
              : (locality.isNotEmpty && locality != landmark ? locality : null);
          return ReverseGeocodeResult(
            primaryLabel: landmark,
            secondaryLabel: secondary,
            hasBuildingOrLandmark: true,
            placeCategory: placeType.isNotEmpty ? placeType : category,
          );
        }

        final display = (data['display_name']?.toString() ?? '').trim();
        if (display.isNotEmpty) {
          displayFallback = display.split(',').first.trim();
        }
      }
    } catch (_) {
      // Proceed to nearby Overpass POI lookup if possible, or return null cleanly
    }

    // Nearby campus / hospital / landmark POI lookup when Nominatim returned only road/locality
    if (enableNearbyPoiLookup) {
      final poi = await _lookupNearestPriorityPoi(
        point: point,
        httpClient: httpClient,
        roadHint: road,
        localityHint: locality,
      );
      if (poi != null) {
        if (client == null) httpClient.close();
        return poi;
      }
    }

    if (client == null) httpClient.close();

    if (road != null && road.isNotEmpty) {
      return ReverseGeocodeResult(
        primaryLabel: road,
        secondaryLabel: locality != null && locality.isNotEmpty && locality != road ? locality : null,
        hasBuildingOrLandmark: false,
        placeCategory: 'street',
      );
    }

    if (locality != null && locality.isNotEmpty) {
      return ReverseGeocodeResult(
        primaryLabel: locality,
        hasBuildingOrLandmark: false,
        placeCategory: 'locality',
      );
    }

    if (displayFallback != null && displayFallback.isNotEmpty) {
      return ReverseGeocodeResult(
        primaryLabel: displayFallback,
        hasBuildingOrLandmark: false,
      );
    }
    return null;
  }

  /// Queries OpenStreetMap Overpass (enclosing `is_in` polygons + `around:500m`)
  /// across mirrors, falling back to bounded Nominatim POI search if Overpass
  /// is overloaded or returns no campus/hospital/landmark.
  static Future<ReverseGeocodeResult?> _lookupNearestPriorityPoi({
    required LatLng point,
    required http.Client httpClient,
    String? roadHint,
    String? localityHint,
  }) async {
    final query = '[out:json][timeout:4];'
        '('
        'is_in(${point.latitude},${point.longitude})->.a;'
        'way(pivot.a)["amenity"~"^(university|college|hospital|school|police|fire_station)\$"]["name"];'
        'relation(pivot.a)["amenity"~"^(university|college|hospital|school|police|fire_station)\$"]["name"];'
        'nwr["amenity"~"^(university|college|hospital|school|police|fire_station|townhall|library|community_centre)\$"](around:500,${point.latitude},${point.longitude});'
        'nwr["tourism"]["name"](around:300,${point.latitude},${point.longitude});'
        'nwr["building"]["name"](around:150,${point.latitude},${point.longitude});'
        ');'
        'out center 15;';

    String? bestName;
    String? bestCategory;
    int bestPriority = 999;
    double bestDist = double.infinity;

    for (final endpoint in _overpassEndpoints) {
      try {
        final response = await httpClient
            .post(
              Uri.parse(endpoint),
              headers: {'User-Agent': _userAgent, 'Accept': 'application/json'},
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 4));

        if (response.statusCode != 200) continue;
        final Map<String, dynamic> payload = jsonDecode(response.body);
        final elements = payload['elements'] as List<dynamic>? ?? const [];
        for (final raw in elements) {
          if (raw is! Map<String, dynamic>) continue;
          final tags = raw['tags'] as Map<String, dynamic>?;
          if (tags == null) continue;
          final name = (tags['name:en'] ?? tags['name'] ?? '').toString().trim();
          if (name.isEmpty) continue;

          final priority = _poiPriority(tags);
          final lat = (raw['lat'] as num?)?.toDouble() ??
              ((raw['center'] as Map<String, dynamic>?)?['lat'] as num?)?.toDouble();
          final lon = (raw['lon'] as num?)?.toDouble() ??
              ((raw['center'] as Map<String, dynamic>?)?['lon'] as num?)?.toDouble();
          // Elements from `is_in` without lat/center are enclosing polygons (dist = 0).
          final isEnclosing = lat == null || lon == null;
          final dist = isEnclosing
              ? 0.0
              : _haversineMeters(point.latitude, point.longitude, lat, lon);

          // Never label user's current position with a distant non-enclosing POI
          final maxAllowedMeters = priority <= 2 ? 150.0 : 80.0;
          if (!isEnclosing && dist > maxAllowedMeters) continue;

          if (priority < bestPriority || (priority == bestPriority && dist < bestDist)) {
            bestPriority = priority;
            bestDist = dist;
            bestName = name;
            bestCategory = (tags['amenity'] ?? tags['tourism'] ?? tags['building'] ?? 'landmark')
                .toString();
          }
        }
        if (bestName != null) break;
      } catch (_) {
        // Try next mirror or Nominatim bounded fallback
      }
    }

    // Fallback: Nominatim bounded search finds campuses/hospitals even when Overpass times out
    if (bestName == null) {
      final nomPoi = await _lookupNominatimBoundedCampusOrHospital(
        point: point,
        httpClient: httpClient,
      );
      if (nomPoi != null) {
        bestName = nomPoi.$1;
        bestCategory = nomPoi.$2;
      }
    }

    if (bestName == null) return null;
    final secondary = (roadHint != null && roadHint.isNotEmpty && roadHint != bestName)
        ? roadHint
        : (localityHint != null && localityHint.isNotEmpty && localityHint != bestName
            ? localityHint
            : null);

    return ReverseGeocodeResult(
      primaryLabel: bestName,
      secondaryLabel: secondary,
      hasBuildingOrLandmark: true,
      placeCategory: bestCategory,
    );
  }

  static Future<(String, String)?> _lookupNominatimBoundedCampusOrHospital({
    required LatLng point,
    required http.Client httpClient,
  }) async {
    const double radiusMeters = 600.0;
    final dlat = radiusMeters / 111320.0;
    final cosLat = math.max(0.2, math.cos(point.latitude * math.pi / 180.0));
    final dlng = radiusMeters / (111320.0 * cosLat);
    final viewbox =
        '${(point.longitude - dlng).toStringAsFixed(5)},'
        '${(point.latitude + dlat).toStringAsFixed(5)},'
        '${(point.longitude + dlng).toStringAsFixed(5)},'
        '${(point.latitude - dlat).toStringAsFixed(5)}';

    for (final term in const ['college', 'university', 'hospital']) {
      try {
        final uri = Uri.parse(_nominatimBaseUrl).replace(queryParameters: {
          'q': term,
          'format': 'jsonv2',
          'bounded': '1',
          'viewbox': viewbox,
          'limit': '3',
          'accept-language': 'en',
        });
        final res = await httpClient
            .get(uri, headers: {'User-Agent': _userAgent, 'Accept': 'application/json'})
            .timeout(const Duration(seconds: 4));
        if (res.statusCode != 200) continue;
        final items = jsonDecode(res.body) as List<dynamic>;
        for (final item in items) {
          if (item is! Map<String, dynamic>) continue;
          final name = (item['name']?.toString() ?? '').trim();
          if (name.isEmpty) continue;
          final type = (item['type']?.toString() ?? term).toLowerCase();

          final insideBbox = _pointInBoundingBox(point, item['boundingbox']);
          if (insideBbox) {
            return (name, type);
          }

          final itemLat = double.tryParse(item['lat']?.toString() ?? '');
          final itemLon = double.tryParse(item['lon']?.toString() ?? '');
          if (itemLat != null && itemLon != null) {
            final dist = _haversineMeters(point.latitude, point.longitude, itemLat, itemLon);
            // Only accept a non-enclosing POI if genuinely at/beside it (<= 100m),
            // preventing distant hospitals/landmarks on main roads from hijacking campus identity.
            if (dist <= 100.0) {
              return (name, type);
            }
          }
        }
      } catch (_) {
        // Continue to next priority term
      }
    }
    return null;
  }

  static bool _pointInBoundingBox(LatLng point, dynamic rawBbox) {
    if (rawBbox is! List || rawBbox.length != 4) return false;
    final south = double.tryParse(rawBbox[0].toString());
    final north = double.tryParse(rawBbox[1].toString());
    final west = double.tryParse(rawBbox[2].toString());
    final east = double.tryParse(rawBbox[3].toString());
    if (south == null || north == null || west == null || east == null) {
      return false;
    }
    return point.latitude >= south &&
        point.latitude <= north &&
        point.longitude >= west &&
        point.longitude <= east;
  }

  /// Priority order:
  /// 1: college/university, 2: hospital, 3: school, 4: public landmark,
  /// 5: emergency facility, 6: public/building facility.
  static int _poiPriority(Map<String, dynamic> tags) {
    final amenity = (tags['amenity'] ?? '').toString().toLowerCase();
    if (amenity == 'college' || amenity == 'university') return 1;
    if (amenity == 'hospital') return 2;
    if (amenity == 'school') return 3;
    if (tags.containsKey('tourism') || tags.containsKey('historic')) return 4;
    if (amenity == 'police' || amenity == 'fire_station') return 5;
    return 6;
  }

  static double _haversineMeters(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Performs geocoding search using OpenStreetMap's Nominatim service.
  /// Follows Nominatim usage policies (identifying User-Agent, max 1 req/sec client rate, limit=5).
  static Future<List<SearchResult>> searchDestination(
    String query, {
    LatLng? userLocation,
    http.Client? client,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.length < 2) {
      return [];
    }

    final httpClient = client ?? http.Client();

    final queryParams = {
      'q': trimmedQuery,
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '5',
      'accept-language': 'en',
    };

    // If user's current GPS position is available, bias results to their local region (bounded=0)
    if (userLocation != null) {
      const delta = 0.5; // roughly ~55 km radius box
      queryParams['viewbox'] =
          '${userLocation.longitude - delta},${userLocation.latitude - delta},${userLocation.longitude + delta},${userLocation.latitude + delta}';
      queryParams['bounded'] = '0';
    }

    final uri = Uri.parse(_nominatimBaseUrl).replace(queryParameters: queryParams);

    try {
      final response = await httpClient
          .get(
            uri,
            headers: {
              'User-Agent': _userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => SearchResult.fromJson(item as Map<String, dynamic>)).toList();
      } else if (response.statusCode == 429) {
        throw GeocodingException('Search rate limit reached. Please wait a moment before searching again.');
      } else {
        throw GeocodingException('Nominatim service returned status: ${response.statusCode}');
      }
    } on SocketException {
      throw GeocodingException('No internet connection. Please check your network to search destinations.');
    } on TimeoutException {
      throw GeocodingException('Destination search timed out. Please try again.');
    } on FormatException {
      throw GeocodingException('Unexpected response from search service.');
    } catch (e) {
      if (e is GeocodingException) rethrow;
      throw GeocodingException('Search failed: $e');
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }
}
