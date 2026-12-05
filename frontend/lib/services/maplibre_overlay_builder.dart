import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import 'community_reports_service.dart';
import 'geocoding_service.dart';
import 'help_points_service.dart';
import 'routing_service.dart';
import 'safety_service.dart';

/// Builds GeoJSON FeatureCollections for MapLibre layers while preserving
/// SafeRoute's existing domain models and OSRM route geometry.
class MapLibreOverlayBuilder {
  static const String libertyStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';
  static const String attributionText =
      'OpenFreeMap · © OpenMapTiles · © OpenStreetMap contributors';

  static const double snapGapThresholdMeters = 8.0;
  static const Distance _distanceCalc = Distance();

  static Map<String, dynamic> emptyFeatureCollection() => <String, dynamic>{
        'type': 'FeatureCollection',
        'features': <Map<String, dynamic>>[],
      };

  static String _colorToHex(int argb) {
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// Generates geodesic polygon circles in GeoJSON for Community Report Risk Zones.
  static Map<String, dynamic> buildRiskZonesGeoJson({
    required List<CommunityReport> reports,
    required bool showRiskZones,
  }) {
    if (!showRiskZones || reports.isEmpty) {
      return emptyFeatureCollection();
    }

    final features = <Map<String, dynamic>>[];
    for (final report in reports) {
      final radiusMeters = report.isStale ? 90.0 : 140.0;
      final baseHex = _colorToHex(categoryInfoFor(report.category).color.toARGB32());
      final ring = _circlePolygonRing(report.point, radiusMeters, steps: 24);
      features.add({
        'type': 'Feature',
        'id': 'zone_${report.id}',
        'properties': {
          'fillColor': baseHex,
          'fillOpacity': report.isStale ? 0.10 : 0.18,
          'borderOpacity': report.isStale ? 0.28 : 0.48,
        },
        'geometry': {
          'type': 'Polygon',
          'coordinates': [ring],
        },
      });
    }

    return {'type': 'FeatureCollection', 'features': features};
  }

  /// Generates a geodesic horizontal accuracy circle around the user's GPS position.
  static Map<String, dynamic> buildUserAccuracyCircleGeoJson({
    required LatLng? userLocation,
    required double? accuracyMeters,
    bool isFallbackOrPoor = false,
  }) {
    if (userLocation == null || accuracyMeters == null || accuracyMeters <= 0) {
      return emptyFeatureCollection();
    }
    final clampedRadius = accuracyMeters.clamp(12.0, 500.0);
    final hex = isFallbackOrPoor ? '#F59E0B' : '#00A896';
    return {
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'id': 'user_accuracy_ring',
          'properties': {
            'fillColor': hex,
            'fillOpacity': isFallbackOrPoor ? 0.14 : 0.11,
            'borderOpacity': isFallbackOrPoor ? 0.55 : 0.40,
          },
          'geometry': {
            'type': 'Polygon',
            'coordinates': [_circlePolygonRing(userLocation, clampedRadius, steps: 32)],
          },
        },
      ],
    };
  }

  /// Computes honest dashed approach connectors ONLY where OSRM snapped the
  /// start or end coordinate onto a nearby road node (> 8m from GPS/pin).
  /// Never modifies or fabricates OSRM route geometry.
  static Map<String, dynamic> buildRouteConnectorsGeoJson({
    required LatLng? userLocation,
    required SearchResult? destination,
    required List<RouteResult> routes,
    required int selectedRouteIndex,
  }) {
    if (routes.isEmpty ||
        selectedRouteIndex < 0 ||
        selectedRouteIndex >= routes.length) {
      return emptyFeatureCollection();
    }

    final selected = routes[selectedRouteIndex];
    if (selected.points.isEmpty) {
      return emptyFeatureCollection();
    }

    final features = <Map<String, dynamic>>[];

    if (userLocation != null) {
      final startSnapDist =
          _distanceCalc.as(LengthUnit.Meter, userLocation, selected.points.first);
      if (startSnapDist.isFinite && startSnapDist > snapGapThresholdMeters) {
        features.add({
          'type': 'Feature',
          'id': 'connector_start',
          'properties': {'kind': 'start_approach', 'gapMeters': startSnapDist},
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              [userLocation.longitude, userLocation.latitude],
              [selected.points.first.longitude, selected.points.first.latitude],
            ],
          },
        });
      }
    }

    if (destination != null) {
      final endSnapDist =
          _distanceCalc.as(LengthUnit.Meter, selected.points.last, destination.point);
      if (endSnapDist.isFinite && endSnapDist > snapGapThresholdMeters) {
        features.add({
          'type': 'Feature',
          'id': 'connector_end',
          'properties': {'kind': 'end_approach', 'gapMeters': endSnapDist},
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              [selected.points.last.longitude, selected.points.last.latitude],
              [destination.point.longitude, destination.point.latitude],
            ],
          },
        });
      }
    }

    return {'type': 'FeatureCollection', 'features': features};
  }

  static List<List<double>> _sanitizeLineCoords(List<LatLng> points) {
    final coords = <List<double>>[];
    for (final p in points) {
      if (!p.latitude.isFinite ||
          !p.longitude.isFinite ||
          p.latitude < -90 ||
          p.latitude > 90 ||
          p.longitude < -180 ||
          p.longitude > 180) {
        continue;
      }
      if (coords.isNotEmpty) {
        final prev = coords.last;
        if ((prev[0] - p.longitude).abs() < 1e-7 &&
            (prev[1] - p.latitude).abs() < 1e-7) {
          continue;
        }
      }
      coords.add([p.longitude, p.latitude]);
    }
    return coords;
  }

  /// Unselected alternative OSRM walking routes drawn underneath the active route.
  static Map<String, dynamic> buildAlternativeRoutesGeoJson({
    required List<RouteResult> routes,
    required int selectedRouteIndex,
  }) {
    if (routes.length <= 1) return emptyFeatureCollection();

    const altHexColors = ['#6366F1', '#64748B', '#0284C7'];
    final features = <Map<String, dynamic>>[];

    for (int i = 0; i < routes.length; i++) {
      if (i == selectedRouteIndex) continue;
      final coords = _sanitizeLineCoords(routes[i].points);
      if (coords.length < 2) continue;
      features.add({
        'type': 'Feature',
        'id': 'alt_route_$i',
        'properties': {
          'routeIndex': i,
          'color': altHexColors[i % altHexColors.length],
        },
        'geometry': {
          'type': 'LineString',
          'coordinates': coords,
        },
      });
    }

    return {'type': 'FeatureCollection', 'features': features};
  }

  /// Active selected OSRM walking route colored by safety risk tier.
  static Map<String, dynamic> buildActiveRouteGeoJson({
    required List<RouteResult> routes,
    required int selectedRouteIndex,
    required RouteComparisonResult? comparison,
  }) {
    if (routes.isEmpty ||
        selectedRouteIndex < 0 ||
        selectedRouteIndex >= routes.length) {
      return emptyFeatureCollection();
    }

    final coords = _sanitizeLineCoords(routes[selectedRouteIndex].points);
    if (coords.length < 2) return emptyFeatureCollection();

    final scored = (comparison != null && selectedRouteIndex < comparison.routes.length)
        ? comparison.routes[selectedRouteIndex]
        : null;
    final hex = scored != null ? _colorToHex(scored.riskColor.toARGB32()) : '#00A896';

    return {
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'id': 'active_route_$selectedRouteIndex',
          'properties': {'color': hex},
          'geometry': {
            'type': 'LineString',
            'coordinates': coords,
          },
        },
      ],
    };
  }

  /// Interactive point markers for User GPS, Community Reports, Help Points, and Destination.
  static Map<String, dynamic> buildMarkersGeoJson({
    required LatLng? userLocation,
    String? userLocationLabel,
    bool userLocationIsFallbackOrPoor = false,
    required SearchResult? destination,
    required List<CommunityReport> reports,
    required bool showReports,
    required List<HelpPoint> helpPoints,
    required bool showHelpPoints,
    required String? helpPointsCategoryFilter,
    required HelpPoint? selectedHelpPoint,
  }) {
    final features = <Map<String, dynamic>>[];

    if (showReports) {
      for (final report in reports) {
        features.add({
          'type': 'Feature',
          'id': 'report:${report.id}',
          'properties': {
            'featureId': 'report:${report.id}',
            'kind': 'report',
            'color': _colorToHex(categoryInfoFor(report.category).color.toARGB32()),
            'radius': 7.5,
            'opacity': report.isStale ? 0.65 : 1.0,
            'label': '',
          },
          'geometry': {
            'type': 'Point',
            'coordinates': [report.point.longitude, report.point.latitude],
          },
        });
      }
    }

    if (showHelpPoints) {
      for (final place in helpPoints) {
        if (helpPointsCategoryFilter == 'police' && !place.isPolice) continue;
        if (helpPointsCategoryFilter == 'hospital' && place.isPolice) continue;
        final isSelected = selectedHelpPoint?.osmId == place.osmId;
        features.add({
          'type': 'Feature',
          'id': 'help:${place.osmId}',
          'properties': {
            'featureId': 'help:${place.osmId}',
            'kind': place.isPolice ? 'police' : 'hospital',
            'color': place.isPolice ? '#2563EB' : '#E63946',
            'radius': isSelected ? 11.0 : 8.5,
            'opacity': 1.0,
            'label': isSelected ? place.name : '',
          },
          'geometry': {
            'type': 'Point',
            'coordinates': [place.point.longitude, place.point.latitude],
          },
        });
      }
    }

    if (userLocation != null) {
      final cleanUserLabel = (userLocationLabel ?? '').trim();
      features.add({
        'type': 'Feature',
        'id': 'user_gps',
        'properties': {
          'featureId': 'user_gps',
          'kind': 'user',
          'color': userLocationIsFallbackOrPoor ? '#F59E0B' : '#00A896',
          'radius': 8.5,
          'opacity': 1.0,
          'label': cleanUserLabel.isNotEmpty ? 'You · $cleanUserLabel' : '',
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [userLocation.longitude, userLocation.latitude],
        },
      });
    }

    if (destination != null) {
      features.add({
        'type': 'Feature',
        'id': 'destination_pin',
        'properties': {
          'featureId': 'destination_pin',
          'kind': 'destination',
          'color': '#E63946',
          'radius': 10.5,
          'opacity': 1.0,
          'label': destination.name,
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [destination.point.longitude, destination.point.latitude],
        },
      });
    }

    return {'type': 'FeatureCollection', 'features': features};
  }

  static List<List<double>> _circlePolygonRing(
    LatLng center,
    double radiusMeters, {
    int steps = 24,
  }) {
    const earthRadius = 6378137.0;
    final latRad = center.latitude * math.pi / 180.0;
    final dLat = (radiusMeters / earthRadius) * 180.0 / math.pi;
    final dLon =
        (radiusMeters / (earthRadius * math.cos(latRad).abs().clamp(0.01, 1.0))) *
            180.0 /
            math.pi;

    final coords = <List<double>>[];
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * 2.0 * math.pi;
      coords.add([
        center.longitude + dLon * math.cos(theta),
        center.latitude + dLat * math.sin(theta),
      ]);
    }
    return coords;
  }
}
