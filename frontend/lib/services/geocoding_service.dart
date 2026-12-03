import 'dart:async';
import 'dart:convert';
import 'dart:io';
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

class GeocodingService {
  // Nominatim requires a descriptive User-Agent header with application name & identifier
  static const String _userAgent = 'SafeRoute-WomenSafetyApp/1.0 (com.saferoute.saferoute_app)';
  static const String _nominatimBaseUrl = 'https://nominatim.openstreetmap.org/search';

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
