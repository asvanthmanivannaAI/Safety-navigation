// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;
import '../l10n/l10n_helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';
import '../services/language_service.dart';
import '../services/routing_service.dart';
import '../services/safety_service.dart';
import '../services/community_reports_service.dart';
import '../services/help_points_service.dart';
import '../services/maplibre_overlay_builder.dart';
import '../widgets/report_hazard_dialog.dart';
import '../widgets/stage9_map_sheets.dart';

typedef MapScreenWidgetBuilder = Widget Function({
  required String styleString,
  required ml.LatLng initialTarget,
  required double initialZoom,
  required void Function(ml.MapLibreMapController controller) onMapCreated,
  required VoidCallback onStyleLoaded,
  required void Function(math.Point<double> point, ml.LatLng coordinates) onMapClick,
});

class MapScreen extends StatefulWidget {
  final ValueNotifier<String?>? mapActionNotifier;
  final http.Client? httpClient;
  final Future<LocationResult> Function()? locationFetcher;
  final Future<DirectionsLaunchResult> Function(HelpPoint)? directionsLauncher;
  final MapScreenWidgetBuilder? mapBuilder;

  const MapScreen({
    super.key,
    this.mapActionNotifier,
    this.httpClient,
    this.locationFetcher,
    this.directionsLauncher,
    this.mapBuilder,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  ml.MapLibreMapController? _mapLibreController;
  bool _styleLoaded = false;
  bool _layersInitialized = false;
  bool _featureTapBound = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Map state
  static const LatLng _defaultCenter = LatLng(12.9716, 77.5946); // Fallback center (Bangalore)
  LatLng? _userLocation;
  double? _accuracy;
  bool _isLocationFallbackOrPoor = false;
  String _locationSource = 'gps_high';
  bool _isLoadingLocation = true;
  Future<void>? _activeLocationFuture;
  LocationResult? _locationErrorResult;
  String? _locationErrorMessage;
  LocationErrorType? _locationErrorType;
  double _currentZoom = 15.0;

  // Search & Geocoding state (Stage 4)
  Timer? _debounceTimer;
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;
  String? _searchErrorMessage;
  SearchResult? _selectedDestination;
  bool _showSuggestions = false;

  // Multi-Route Generation & Alternative Selection state (Stage 5 & Stage 7)
  List<RouteResult> _availableRoutes = [];
  int _selectedRouteIndex = 0;
  bool _isLoadingRoutes = false;
  String? _routeErrorMessage;

  // AI-Based Safety Scoring & Route Comparison state (Stage 6 & Stage 7)
  RouteComparisonResult? _comparisonResult;
  bool _isLoadingComparison = false;
  bool _showSafetyDetails = false;
  bool _isRoutePanelExpanded = false;
  String? _userLocationLabel;
  bool _isResolvingPlaceName = false;
  LatLng? _lastReverseGeocodedPos;
  int _routeRequestSeq = 0;
  static const Distance _geoDistance = Distance();

  // Stage 9: Community Reports & Nearby Help Points state
  NearbyReportsResult? _reportsResult;
  final bool _showReportMarkers = true;
  bool _showRiskZones = true;

  NearbyHelpPointsResult? _helpPointsResult;
  bool _isLoadingHelpPoints = false;
  String? _helpPointsCategoryFilter;
  HelpPoint? _selectedHelpPoint;
  final bool _showHelpMarkers = true;

  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Reports', 'Police', 'Hospitals', 'Safe Routes', 'Well-Lit'];

  @override
  void initState() {
    super.initState();
    widget.mapActionNotifier?.addListener(_onExternalMapAction);
    _detectLocation();
  }

  @override
  void dispose() {
    widget.mapActionNotifier?.removeListener(_onExternalMapAction);
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _mapLibreController = null;
    super.dispose();
  }

  static bool get _isFlutterTestEnv =>
      Platform.environment['FLUTTER_TEST'] == 'true';

  ml.LatLng _toMl(LatLng point) => ml.LatLng(point.latitude, point.longitude);

  void _moveCamera(LatLng target, double zoom) {
    final controller = _mapLibreController;
    if (controller == null) return;
    controller.animateCamera(
      ml.CameraUpdate.newLatLngZoom(_toMl(target), zoom),
    );
  }

  void _onMapLibreCreated(ml.MapLibreMapController controller) {
    _mapLibreController = controller;
    _styleLoaded = false;
    _layersInitialized = false;
    if (!_featureTapBound) {
      _featureTapBound = true;
      controller.onFeatureTapped.add((point, latLng, id, layerId, annotation) {
        if (!mounted) return;
        if (id.startsWith('report:')) {
          final reportId = id.substring('report:'.length);
          final matches = (_reportsResult?.reports ?? const <CommunityReport>[])
              .where((r) => r.id == reportId);
          if (matches.isNotEmpty) {
            _openReportDetails(matches.first);
          }
        } else if (id.startsWith('help:')) {
          final osmId = id.substring('help:'.length);
          final matches = (_helpPointsResult?.places ?? const <HelpPoint>[])
              .where((p) => p.osmId == osmId);
          if (matches.isNotEmpty) {
            final place = matches.first;
            setState(() => _selectedHelpPoint = place);
            _moveCamera(place.point, 16.5);
            _syncMapLibreData();
          }
        }
      });
    }
  }

  Future<void> _onMapLibreStyleLoaded() async {
    _styleLoaded = true;
    await _initAndSyncMapLibreLayers();
  }

  Future<void> _initAndSyncMapLibreLayers() async {
    final controller = _mapLibreController;
    if (!mounted || controller == null || !_styleLoaded) return;

    try {
      if (!_layersInitialized) {
        final empty = MapLibreOverlayBuilder.emptyFeatureCollection();
        await controller.addGeoJsonSource('sr_risk_zones_src', empty);
        await controller.addGeoJsonSource('sr_user_accuracy_src', empty);
        await controller.addGeoJsonSource('sr_route_connectors_src', empty);
        await controller.addGeoJsonSource('sr_routes_alt_src', empty);
        await controller.addGeoJsonSource('sr_routes_active_src', empty);
        await controller.addGeoJsonSource('sr_markers_src', empty);

        await controller.addFillLayer(
          'sr_risk_zones_src',
          'sr_risk_zones_fill',
          const ml.FillLayerProperties(
            fillColor: ['get', 'fillColor'],
            fillOpacity: ['get', 'fillOpacity'],
          ),
        );
        await controller.addLineLayer(
          'sr_risk_zones_src',
          'sr_risk_zones_border',
          const ml.LineLayerProperties(
            lineColor: ['get', 'fillColor'],
            lineOpacity: ['get', 'borderOpacity'],
            lineWidth: 1.5,
          ),
        );
        await controller.addFillLayer(
          'sr_user_accuracy_src',
          'sr_user_accuracy_fill',
          const ml.FillLayerProperties(
            fillColor: ['get', 'fillColor'],
            fillOpacity: ['get', 'fillOpacity'],
          ),
        );
        await controller.addLineLayer(
          'sr_user_accuracy_src',
          'sr_user_accuracy_border',
          const ml.LineLayerProperties(
            lineColor: ['get', 'fillColor'],
            lineOpacity: ['get', 'borderOpacity'],
            lineWidth: 1.4,
          ),
        );
        await controller.addLineLayer(
          'sr_route_connectors_src',
          'sr_route_connectors_line',
          const ml.LineLayerProperties(
            lineColor: '#475569',
            lineWidth: 3.0,
            lineDasharray: [2.0, 2.0],
            lineCap: 'round',
          ),
        );
        await controller.addLineLayer(
          'sr_routes_alt_src',
          'sr_routes_alt_casing',
          const ml.LineLayerProperties(
            lineColor: '#0D1B2A',
            lineOpacity: 0.25,
            lineWidth: 6.0,
            lineCap: 'round',
            lineJoin: 'round',
          ),
        );
        await controller.addLineLayer(
          'sr_routes_alt_src',
          'sr_routes_alt_line',
          const ml.LineLayerProperties(
            lineColor: ['get', 'color'],
            lineOpacity: 0.78,
            lineWidth: 3.8,
            lineCap: 'round',
            lineJoin: 'round',
          ),
        );
        await controller.addLineLayer(
          'sr_routes_active_src',
          'sr_routes_active_outer',
          const ml.LineLayerProperties(
            lineColor: '#FFFFFF',
            lineOpacity: 0.92,
            lineWidth: 9.0,
            lineCap: 'round',
            lineJoin: 'round',
          ),
        );
        await controller.addLineLayer(
          'sr_routes_active_src',
          'sr_routes_active_navy',
          const ml.LineLayerProperties(
            lineColor: '#0D1B2A',
            lineOpacity: 0.70,
            lineWidth: 7.0,
            lineCap: 'round',
            lineJoin: 'round',
          ),
        );
        await controller.addLineLayer(
          'sr_routes_active_src',
          'sr_routes_active_core',
          const ml.LineLayerProperties(
            lineColor: ['get', 'color'],
            lineWidth: 5.0,
            lineCap: 'round',
            lineJoin: 'round',
          ),
        );
        await controller.addCircleLayer(
          'sr_markers_src',
          'sr_markers_circle',
          const ml.CircleLayerProperties(
            circleColor: ['get', 'color'],
            circleRadius: ['get', 'radius'],
            circleOpacity: ['get', 'opacity'],
            circleStrokeColor: '#FFFFFF',
            circleStrokeWidth: 2.2,
          ),
        );
        await controller.addSymbolLayer(
          'sr_markers_src',
          'sr_markers_label',
          const ml.SymbolLayerProperties(
            textField: ['get', 'label'],
            textFont: ['Noto Sans Regular'],
            textSize: 11.5,
            textColor: '#0D1B2A',
            textHaloColor: '#FFFFFF',
            textHaloWidth: 1.5,
            textOffset: [0.0, -1.5],
            textAnchor: 'bottom',
            textAllowOverlap: false,
            textOptional: true,
          ),
        );
        // Enhance OpenFreeMap Liberty local street & building/POI labels at zoom 14–15+
        try {
          await controller.addSymbolLayer(
            'openmaptiles',
            'sr_local_street_labels',
            const ml.SymbolLayerProperties(
              textField: [
                'coalesce',
                ['get', 'name:en'],
                ['get', 'name:latin'],
                ['get', 'name'],
              ],
              textFont: ['Noto Sans Regular'],
              textSize: 10.5,
              textColor: '#475569',
              textHaloColor: '#FFFFFF',
              textHaloWidth: 1.2,
              symbolPlacement: 'line',
              textAllowOverlap: false,
            ),
            sourceLayer: 'transportation_name',
            belowLayerId: 'sr_risk_zones_fill',
            minzoom: 14.0,
          );
          await controller.addSymbolLayer(
            'openmaptiles',
            'sr_local_poi_labels',
            const ml.SymbolLayerProperties(
              textField: [
                'coalesce',
                ['get', 'name:en'],
                ['get', 'name:latin'],
                ['get', 'name'],
              ],
              textFont: ['Noto Sans Regular'],
              textSize: 11.0,
              textColor: '#334155',
              textHaloColor: '#FFFFFF',
              textHaloWidth: 1.3,
              textAllowOverlap: false,
              textOptional: true,
            ),
            sourceLayer: 'poi',
            belowLayerId: 'sr_risk_zones_fill',
            minzoom: 15.0,
          );
        } catch (_) {
          // Non-OpenMapTiles styles safely skip vector source label layers
        }
        _layersInitialized = true;
      }

      await _syncMapLibreData();
    } catch (_) {
      // Style may be reloading or controller disposed cleanly
    }
  }

  Future<void> _syncMapLibreData() async {
    final controller = _mapLibreController;
    if (!mounted || controller == null || !_styleLoaded || !_layersInitialized) {
      return;
    }

    try {
      await controller.setGeoJsonSource(
        'sr_risk_zones_src',
        MapLibreOverlayBuilder.buildRiskZonesGeoJson(
          reports: _reportsResult?.reports ?? const [],
          showRiskZones: _showRiskZones,
        ),
      );
      await controller.setGeoJsonSource(
        'sr_user_accuracy_src',
        MapLibreOverlayBuilder.buildUserAccuracyCircleGeoJson(
          userLocation: _userLocation,
          accuracyMeters: _accuracy,
          isFallbackOrPoor: _isLocationFallbackOrPoor,
        ),
      );
      await controller.setGeoJsonSource(
        'sr_route_connectors_src',
        MapLibreOverlayBuilder.buildRouteConnectorsGeoJson(
          userLocation: _userLocation,
          destination: _selectedDestination,
          routes: _availableRoutes,
          selectedRouteIndex: _selectedRouteIndex,
        ),
      );
      await controller.setGeoJsonSource(
        'sr_routes_alt_src',
        MapLibreOverlayBuilder.buildAlternativeRoutesGeoJson(
          routes: _availableRoutes,
          selectedRouteIndex: _selectedRouteIndex,
        ),
      );
      await controller.setGeoJsonSource(
        'sr_routes_active_src',
        MapLibreOverlayBuilder.buildActiveRouteGeoJson(
          routes: _availableRoutes,
          selectedRouteIndex: _selectedRouteIndex,
          comparison: _comparisonResult,
        ),
      );
      await controller.setGeoJsonSource(
        'sr_markers_src',
        MapLibreOverlayBuilder.buildMarkersGeoJson(
          userLocation: _userLocation,
          userLocationLabel: _userLocationLabel,
          userLocationIsFallbackOrPoor: _isLocationFallbackOrPoor,
          destination: _selectedDestination,
          reports: _reportsResult?.reports ?? const [],
          showReports: _showReportMarkers,
          helpPoints: _helpPointsResult?.places ?? const [],
          showHelpPoints: _showHelpMarkers,
          helpPointsCategoryFilter: _helpPointsCategoryFilter,
          selectedHelpPoint: _selectedHelpPoint,
        ),
      );
    } catch (_) {
      // Ignore if controller/style was disposed mid-update
    }
  }

  void _onExternalMapAction() {
    final action = widget.mapActionNotifier?.value;
    if (action == null) return;
    widget.mapActionNotifier!.value = null;
    if (action == 'reports') {
      _openReportsSheet();
    } else if (action == 'help_points') {
      _openHelpPointsSheet();
    }
  }

  /// Request permissions and detect the user's current GPS location
  Future<void> _detectLocation() {
    if (_activeLocationFuture != null) {
      return _activeLocationFuture!;
    }
    final future = _detectLocationInternal();
    _activeLocationFuture = future;
    return future.whenComplete(() {
      if (identical(_activeLocationFuture, future)) {
        _activeLocationFuture = null;
      }
    });
  }

  Future<void> _detectLocationInternal() async {
    setState(() {
      _isLoadingLocation = true;
      _locationErrorMessage = null;
      _locationErrorType = null;
    });

    final fetcher = widget.locationFetcher ?? LocationService.getCurrentLocation;
    final result = await fetcher();

    if (!mounted) return;

    if (result.success && result.position != null) {
      final isFallbackOrPoor = result.isLastKnownFallback || result.isPoorAccuracy;
      setState(() {
        _isLoadingLocation = false;
        _userLocation = result.position;
        _accuracy = result.accuracy;
        _isLocationFallbackOrPoor = isFallbackOrPoor;
        _locationSource = result.source;
        _locationErrorResult = null;
        _locationErrorMessage = null;
      });

      _fetchNearbyReports(result.position!);
      _fetchUserLocationLabel(result.position!);
      if (!_isFlutterTestEnv || widget.httpClient != null) {
        _refreshHelpPointsData();
      }

      // If initial fix was a stale/last-known fallback on a real device, try one
      // non-blocking fresh high-accuracy refinement in the background.
      if (widget.locationFetcher == null && result.isLastKnownFallback) {
        _tryBackgroundFreshGpsRefinement();
      }

      // If user hasn't selected a destination, recenter map to current position
      if (_selectedDestination == null) {
        _moveCamera(result.position!, _currentZoom);
      } else if (_availableRoutes.isEmpty && !_isLoadingRoutes) {
        _fetchWalkingRoutes();
      }
      _syncMapLibreData();
    } else {
      setState(() {
        _isLoadingLocation = false;
        _locationErrorResult = result;
        _locationErrorMessage = result.errorMessage;
        _locationErrorType = result.errorType;
      });
    }
  }

  Future<void> _tryBackgroundFreshGpsRefinement() async {
    final fresh = await LocationService.getCurrentLocation(allowFallback: false);
    if (!mounted || !fresh.success || fresh.position == null) return;
    setState(() {
      _userLocation = fresh.position;
      _accuracy = fresh.accuracy;
      _isLocationFallbackOrPoor = fresh.isPoorAccuracy;
      _locationSource = fresh.source;
    });
    _fetchUserLocationLabel(fresh.position!);
    _syncMapLibreData();
  }

  Future<void> _fetchUserLocationLabel(LatLng pos) async {
    if (_lastReverseGeocodedPos != null &&
        _geoDistance.as(LengthUnit.Meter, _lastReverseGeocodedPos!, pos) < 75.0 &&
        _userLocationLabel != null) {
      return;
    }

    if (widget.httpClient == null) {
      final cached = GeocodingService.getCachedReverseGeocode(pos);
      if (cached != null) {
        if (!mounted) return;
        setState(() {
          _userLocationLabel = cached.compactLabel;
          _lastReverseGeocodedPos = pos;
        });
        _syncMapLibreData();
        return;
      }
    }

    if (mounted) {
      setState(() => _isResolvingPlaceName = true);
    }
    final rev = await GeocodingService.reverseGeocode(
      point: pos,
      client: widget.httpClient,
    );
    if (!mounted) return;
    setState(() {
      _isResolvingPlaceName = false;
      if (rev != null) {
        _userLocationLabel = rev.compactLabel;
        _lastReverseGeocodedPos = pos;
      }
    });
    if (rev != null) {
      _syncMapLibreData();
    }
  }

  /// Debounced Nominatim Geocoding Search (follows Nominatim 1 req/sec policy)
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();

    if (query.trim().length < 2) {
      setState(() {
        _searchResults = [];
        _showSuggestions = false;
        _isSearching = false;
        _searchErrorMessage = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _showSuggestions = true;
      _searchErrorMessage = null;
    });

    // 700ms debounce prevents excessive requests to OpenStreetMap Nominatim servers
    _debounceTimer = Timer(const Duration(milliseconds: 700), () async {
      try {
        final results = await GeocodingService.searchDestination(
          query,
          userLocation: _userLocation,
        );

        if (!mounted) return;

        setState(() {
          _isSearching = false;
          _searchResults = results;
          if (results.isEmpty) {
            _searchErrorMessage = mounted
                ? LocaleController.l10nOf(context).mapNoMatchesFound
                : 'No matching places found. Try another search.';
          }
        });
      } on GeocodingException catch (e) {
        if (!mounted) return;
        setState(() {
          _isSearching = false;
          _searchErrorMessage = e.message;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isSearching = false;
          _searchErrorMessage = 'Search service error: $e';
        });
      }
    });
  }

  /// Select a destination from search results
  void _selectDestination(SearchResult destination) {
    _searchFocusNode.unfocus();
    setState(() {
      _selectedDestination = destination;
      _showSuggestions = false;
      _searchController.text = destination.name;
      _availableRoutes = [];
      _selectedRouteIndex = 0;
      _comparisonResult = null;
      _routeErrorMessage = null;
      _showSafetyDetails = false;
      _isRoutePanelExpanded = false;
    });

    // Smoothly pan map camera to selected destination point
    _moveCamera(destination.point, 16.0);
    _syncMapLibreData();

    // Automatically trigger walking routes calculation if user GPS location is available
    if (_userLocation != null) {
      _fetchWalkingRoutes();
    }
  }

  /// Previews a safe walking route to a selected Help Point inside SafeRoute
  /// before offering external Google Maps handoff.
  void _previewRouteToHelpPoint(HelpPoint place) {
    final lat = place.point.latitude;
    final lng = place.point.longitude;
    if (!lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180 ||
        (lat == 0.0 && lng == 0.0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid destination coordinates for ${place.name}.'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
      return;
    }

    setState(() {
      _selectedHelpPoint = null;
    });
    _selectDestination(
      SearchResult(
        placeId: 'osm_${place.osmId}',
        name: place.name,
        displayName: '${place.name} (${place.locationText})',
        point: place.point,
        type: place.category,
      ),
    );
  }

  /// Explicitly opens external Google Maps / device map navigation for the
  /// currently previewed destination.
  Future<void> _openSelectedDestinationInGoogleMaps() async {
    final dest = _selectedDestination;
    if (dest == null) return;
    final place = HelpPoint(
      osmId: dest.placeId,
      name: dest.name,
      category: (dest.type == 'police' || dest.type == 'hospital')
          ? dest.type
          : 'destination',
      point: dest.point,
      distanceMeters: 0,
      locationText: dest.displayName,
    );
    await _launchHelpPointDirections(place);
  }

  /// Fetches multiple alternative walking routes (Stage 5 & Stage 7)
  Future<void> _fetchWalkingRoutes() async {
    if (_userLocation == null) {
      final l10n = LocaleController.l10nOf(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.mapDetectGpsFirst),
          backgroundColor: AppTheme.primaryNavy,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    if (_selectedDestination == null) return;
    final requestSeq = ++_routeRequestSeq;

    setState(() {
      _isLoadingRoutes = true;
      _routeErrorMessage = null;
      _availableRoutes = [];
      _comparisonResult = null;
      _selectedRouteIndex = 0;
      _showSafetyDetails = false;
    });

    try {
      final routes = await RoutingService.getWalkingRoutes(
        start: _userLocation!,
        destination: _selectedDestination!.point,
        client: widget.httpClient,
      );

      if (!mounted || requestSeq != _routeRequestSeq) return;

      setState(() {
        _availableRoutes = routes;
        _isLoadingRoutes = false;
      });

      // Fit map camera bounds to encompass all points across all generated routes
      _fitAllRoutesBounds(routes);
      _syncMapLibreData();

      // Evaluate AI safety scores and compare alternatives (Stage 6 & Stage 7)
      _compareRoutesWithBackend(routes, requestSeq);
    } on RoutingException catch (e) {
      if (!mounted || requestSeq != _routeRequestSeq) return;
      setState(() {
        _isLoadingRoutes = false;
        _routeErrorMessage = e.message;
      });
    } catch (e) {
      if (!mounted || requestSeq != _routeRequestSeq) return;
      setState(() {
        _isLoadingRoutes = false;
        _routeErrorMessage = 'Unexpected routing error: $e';
      });
    }
  }

  /// Compares all alternative routes using the backend safety-scoring API (Stage 7)
  Future<void> _compareRoutesWithBackend(List<RouteResult> routes, int requestSeq) async {
    setState(() {
      _isLoadingComparison = true;
    });

    try {
      final result = await SafetyService.compareWalkingRoutes(
        routes: routes,
        startName: 'Live GPS Location',
        destinationName: _selectedDestination?.name ?? 'Destination',
        client: widget.httpClient,
      );

      if (!mounted || requestSeq != _routeRequestSeq) return;

      setState(() {
        _comparisonResult = result;
        // Automatically preselect the recommended route
        _selectedRouteIndex = result.recommendedRouteIndex;
        _isLoadingComparison = false;
      });
      _syncMapLibreData();
    } catch (_) {
      if (!mounted || requestSeq != _routeRequestSeq) return;
      setState(() {
        _isLoadingComparison = false;
      });
    }
  }

  /// Fits map camera bounds to encompass all points across all route options
  void _fitAllRoutesBounds(List<RouteResult> routes) {
    if (routes.isEmpty) return;
    try {
      final allPoints = <LatLng>[];
      for (final r in routes) {
        allPoints.addAll(r.points);
      }
      if (_userLocation != null) allPoints.add(_userLocation!);
      if (_selectedDestination != null) allPoints.add(_selectedDestination!.point);

      if (allPoints.isNotEmpty) {
        double minLat = allPoints.first.latitude;
        double maxLat = allPoints.first.latitude;
        double minLng = allPoints.first.longitude;
        double maxLng = allPoints.first.longitude;
        for (final p in allPoints) {
          if (p.latitude < minLat) minLat = p.latitude;
          if (p.latitude > maxLat) maxLat = p.latitude;
          if (p.longitude < minLng) minLng = p.longitude;
          if (p.longitude > maxLng) maxLng = p.longitude;
        }
        _mapLibreController?.animateCamera(
          ml.CameraUpdate.newLatLngBounds(
            ml.LatLngBounds(
              southwest: ml.LatLng(minLat, minLng),
              northeast: ml.LatLng(maxLat, maxLng),
            ),
            left: 48,
            right: 48,
            top: 140, // Avoid top search bar & filter chips
            bottom: _isRoutePanelExpanded ? 270 : 155,
          ),
        );
      }
    } catch (_) {
      if (routes.isNotEmpty && routes.first.points.isNotEmpty) {
        _moveCamera(routes.first.points.first, 15.0);
      }
    }
  }

  /// Selects a specific route option manually and collapses the sheet (Stage 7)
  void _selectRouteOption(int index) {
    if (index < 0 || index >= _availableRoutes.length) return;
    setState(() {
      _selectedRouteIndex = index;
      _isRoutePanelExpanded = false;
    });
    _syncMapLibreData();
  }

  /// Clear the active routes while retaining the destination marker
  void _clearRoute() {
    _routeRequestSeq++;
    setState(() {
      _availableRoutes = [];
      _selectedRouteIndex = 0;
      _comparisonResult = null;
      _routeErrorMessage = null;
      _isLoadingRoutes = false;
      _isLoadingComparison = false;
      _showSafetyDetails = false;
    });

    if (_selectedDestination != null) {
      _moveCamera(_selectedDestination!.point, 16.0);
    }
    _syncMapLibreData();
  }

  /// Clear the destination marker, search query, displayed routes, and safety evaluations
  void _clearDestination() {
    _routeRequestSeq++;
    setState(() {
      _selectedDestination = null;
      _availableRoutes = [];
      _selectedRouteIndex = 0;
      _comparisonResult = null;
      _isLoadingRoutes = false;
      _isLoadingComparison = false;
      _routeErrorMessage = null;
      _showSafetyDetails = false;
      _searchController.clear();
      _searchResults = [];
      _showSuggestions = false;
      _searchErrorMessage = null;
    });

    if (_userLocation != null) {
      _moveCamera(_userLocation!, _currentZoom);
    }
    _syncMapLibreData();
  }

  /// Recenter the map onto the current user location or trigger detection
  void _recenterMap() {
    if (_userLocation != null) {
      final l10n = LocaleController.l10nOf(context);
      _moveCamera(_userLocation!, _currentZoom);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.mapCenteredGpsMsg),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      _detectLocation();
    }
  }

  void _zoomIn() {
    setState(() {
      _currentZoom = (_currentZoom + 1).clamp(3.0, 19.0);
    });
    _mapLibreController?.animateCamera(ml.CameraUpdate.zoomIn());
  }

  void _zoomOut() {
    setState(() {
      _currentZoom = (_currentZoom - 1).clamp(3.0, 19.0);
    });
    _mapLibreController?.animateCamera(ml.CameraUpdate.zoomOut());
  }

  /// Handles filter chip quick queries (Reports, Police, Hospitals, Safe Routes)
  void _handleFilterSelected(String filter) {
    setState(() => _selectedFilter = filter);
    if (filter == 'Police') {
      _openHelpPointsSheet(categoryFilter: 'police');
    } else if (filter == 'Hospitals') {
      _openHelpPointsSheet(categoryFilter: 'hospital');
    } else if (filter == 'Reports') {
      _openReportsSheet();
    } else if (filter == 'All') {
      setState(() => _helpPointsCategoryFilter = null);
    } else if (filter == 'Safe Routes') {
      if (_selectedDestination != null && _userLocation != null) {
        _fetchWalkingRoutes();
      } else {
        final l10n = LocaleController.l10nOf(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.mapSelectDestCompareMsg)),
        );
      }
    }
  }

  Future<void> _fetchNearbyReports([LatLng? centerOverride]) async {
    final center = centerOverride ?? _userLocation ?? _defaultCenter;
    final res = await CommunityReportsService.fetchNearbyReports(
      center: center,
      client: widget.httpClient,
    );
    if (!mounted) return;
    setState(() {
      _reportsResult = res;
    });
    _syncMapLibreData();
  }

  Future<void> _openSubmitReportDialog() async {
    final created = await showDialog<CommunityReport>(
      context: context,
      builder: (_) => ReportHazardDialog(
        initialLocation: _userLocation,
        locationFetcher: widget.locationFetcher,
        httpClient: widget.httpClient,
      ),
    );
    if (!mounted || created == null) return;

    await _fetchNearbyReports(created.point);
    if (!mounted) return;
    _moveCamera(created.point, _currentZoom);
    final l10n = LocaleController.l10nOf(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.mapReportSubmittedMsg(l10n.reportCategoryLabel(created.category)),
        ),
        backgroundColor: AppTheme.primaryNavy,
      ),
    );
  }

  Future<void> _openReportsSheet() async {
    final center = _userLocation ?? _defaultCenter;
    final initialReports = _reportsResult ??
        CommunityReportsService.getCachedNearbyReports(center: center);
    if (!mounted) return;
    showNearbyReportsSheet(
      context: context,
      result: initialReports,
      isLoading: initialReports == null,
      autoRefreshOnOpen: true,
      onRefresh: () async {
        await _fetchNearbyReports();
        return _reportsResult;
      },
      onOpenReportForm: _openSubmitReportDialog,
      onSelectReport: (report) {
        _moveCamera(report.point, 16.5);
        _openReportDetails(report);
      },
    );
  }

  void _openReportDetails(CommunityReport report) {
    showCommunityReportDetailsSheet(
      context: context,
      report: report,
      httpClient: widget.httpClient,
      onStatusUpdated: (updated) {
        _fetchNearbyReports();
        if (mounted) {
          final l10n = LocaleController.l10nOf(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.mapStatusUpdatedMsg(l10n.reportStatusLabel(updated.status)),
              ),
            ),
          );
        }
      },
    );
  }

  Future<NearbyHelpPointsResult?> _refreshHelpPointsData() async {
    if (_userLocation == null) {
      if (mounted) setState(() => _isLoadingHelpPoints = true);
      await _detectLocation();
      if (!mounted) return null;
    }

    if (_userLocation == null) {
      if (mounted) setState(() => _isLoadingHelpPoints = false);
      return _helpPointsResult;
    }

    final cached = HelpPointsService.getCachedNearbyHelpPoints(
      userLocation: _userLocation!,
    );
    if (cached != null && mounted) {
      setState(() {
        _helpPointsResult = cached;
      });
      _syncMapLibreData();
    } else if (mounted) {
      setState(() => _isLoadingHelpPoints = true);
    }

    final res = await HelpPointsService.fetchNearbyHelpPoints(
      userLocation: _userLocation!,
      categoryFilter: null, // Fetch both so switching tabs is instant
      client: widget.httpClient,
    );
    if (!mounted) return null;
    setState(() {
      _isLoadingHelpPoints = false;
      _helpPointsResult = res;
    });
    _syncMapLibreData();
    return res;
  }

  Future<void> _openHelpPointsSheet({String? categoryFilter}) async {
    setState(() => _helpPointsCategoryFilter = categoryFilter);
    final initialHelp = _helpPointsResult ??
        (_userLocation != null
            ? HelpPointsService.getCachedNearbyHelpPoints(userLocation: _userLocation!)
            : null);
    if (!mounted) return;

    showNearbyHelpPointsSheet(
      context: context,
      result: initialHelp,
      isLoading: initialHelp == null,
      hasLocation: _userLocation != null || _isLoadingLocation,
      categoryFilter: _helpPointsCategoryFilter,
      autoRefreshOnOpen: true,
      onFilterChanged: (cat) {
        if (mounted) {
          setState(() => _helpPointsCategoryFilter = cat);
          _syncMapLibreData();
        }
      },
      onRefresh: _refreshHelpPointsData,
      onSelectPlace: (place) {
        setState(() => _selectedHelpPoint = place);
        _moveCamera(place.point, 16.5);
        _syncMapLibreData();
      },
      onOpenDirections: _previewRouteToHelpPoint,
    );
  }

  Future<void> _launchHelpPointDirections(HelpPoint place) async {
    final launcher = widget.directionsLauncher ?? HelpPointsService.openDirections;
    final result = await launcher(place);
    if (!mounted) return;
    if (!result.success) {
      final l10n = LocaleController.l10nOf(context);
      final msg = result.errorMessage ?? l10n.mapDirectionsErrorMsg;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          action: SnackBarAction(
            label: l10n.mapCopyLink,
            onPressed: () {
              Clipboard.setData(ClipboardData(text: place.directionsUrl));
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final centerPosition = _selectedDestination?.point ?? _userLocation ?? _defaultCenter;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapScreenTitle),
        actions: [
          IconButton(
            icon: _isLoadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentTeal),
                  )
                : const Icon(Icons.my_location_rounded, color: AppTheme.primaryNavy),
            tooltip: l10n.mapRefreshGpsTooltip,
            onPressed: _isLoadingLocation ? null : _detectLocation,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxBottomOverlayHeight = math.max(200.0, constraints.maxHeight - 136);
          return Stack(
            children: [
          // 1. MapLibre Vector Map (OpenFreeMap Liberty) + Attribution
          _buildMapLibreCanvas(centerPosition),
          Positioned(
            left: 10,
            bottom: 6,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.84),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  MapLibreOverlayBuilder.attributionText,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // 2. Top Destination Search Bar & Category Filter Chips
          Positioned(
            top: 12,
            left: 14,
            right: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Destination Search Bar
                SafeSurfaceCard(
                  padding: EdgeInsets.zero,
                  borderRadius: AppTheme.radiusControl,
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(fontSize: 14, color: AppTheme.textDark),
                    decoration: InputDecoration(
                      hintText: l10n.mapSearchHint,
                      hintStyle: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
                      prefixIcon: _isSearching
                          ? const Padding(
                              padding: EdgeInsets.all(12.0),
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.accentTeal,
                                ),
                              ),
                            )
                          : const Icon(Icons.search_rounded, color: AppTheme.accentTeal),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 20),
                              onPressed: _clearDestination,
                            )
                          : const Icon(Icons.location_searching_rounded, color: AppTheme.textMuted, size: 20),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Category Filter Chips
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final filter = _filters[index];
                      final isSelected = filter == _selectedFilter;
                      return ChoiceChip(
                        label: Text(l10n.mapFilterLabel(filter)),
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppTheme.textDark,
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.primaryNavy,
                        backgroundColor: AppTheme.surfaceWhite,
                        side: BorderSide(
                          color: isSelected ? AppTheme.primaryNavy : AppTheme.borderHairline,
                        ),
                        elevation: 1,
                        shadowColor: Colors.black.withValues(alpha: 0.08),
                        onSelected: (_) => _handleFilterSelected(filter),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 3. Autocomplete Search Suggestions Dropdown Overlay
          if (_showSuggestions && (_searchResults.isNotEmpty || _searchErrorMessage != null || _isSearching))
            Positioned(
              top: 72,
              left: 14,
              right: 14,
              child: SafeSurfaceCard(
                padding: EdgeInsets.zero,
                borderRadius: AppTheme.radiusControl,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                    child: _isSearching && _searchResults.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentTeal),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.mapSearchingOsm,
                                    style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : _searchErrorMessage != null
                            ? Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline_rounded, color: AppTheme.warningAmber, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _searchErrorMessage!,
                                        style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: _searchResults.length,
                                separatorBuilder: (_, _) => const Divider(height: 1, color: AppTheme.borderHairline),
                                itemBuilder: (context, index) {
                                  final place = _searchResults[index];
                                  return ListTile(
                                    dense: true,
                                    leading: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppTheme.accentTeal.withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.location_on_rounded,
                                        color: AppTheme.accentTeal,
                                        size: 18,
                                      ),
                                    ),
                                    title: Text(
                                      place.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: AppTheme.primaryNavy,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      place.shortAddress,
                                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () => _selectDestination(place),
                                  );
                                },
                              ),
                  ),
                ),
              ),
            ),

          // 4. Location Loading Banner
          if (_isLoadingLocation && !_showSuggestions)
            Positioned(
              top: 118,
              left: 14,
              right: 14,
              child: SafeSurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                borderRadius: AppTheme.radiusControl,
                backgroundColor: AppTheme.primaryNavy,
                borderColor: AppTheme.primaryNavy,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: AppTheme.accentTeal),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.mapAcquiringGps,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // 5. Location Error Banner
          if (_locationErrorMessage != null && !_isLoadingLocation && !_showSuggestions)
            Positioned(
              top: 118,
              left: 14,
              right: 14,
              child: _buildLocationErrorBanner(),
            )
          else if (!_isLoadingLocation &&
              !_showSuggestions &&
              (_isLocationFallbackOrPoor || _isResolvingPlaceName || _isLoadingHelpPoints))
            Positioned(
              top: 118,
              left: 14,
              child: IgnorePointer(
                child: SafeStatusPill(
                  label: _isLocationFallbackOrPoor
                      ? 'GPS accuracy is low (~${(_accuracy ?? 0).round()}m). Improving location...'
                      : (_isResolvingPlaceName
                          ? 'Identifying nearby places...'
                          : 'Loading emergency help points...'),
                  tone: _isLocationFallbackOrPoor ? SafeStatusTone.amber : SafeStatusTone.blue,
                  icon: _isLocationFallbackOrPoor
                      ? Icons.gps_not_fixed_rounded
                      : Icons.explore_rounded,
                ),
              ),
            ),

          // 6 & 7. Unified Bottom Controls + Active Card Stack (prevents control/card overlap)
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxBottomOverlayHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Left Quick Actions: Community Report & Nearby Help Points
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FloatingActionButton.extended(
                              key: const ValueKey('map_report_hazard_btn'),
                              heroTag: 'btn_report_hazard',
                              onPressed: _openSubmitReportDialog,
                              backgroundColor: AppTheme.warningAmber,
                              foregroundColor: Colors.white,
                              elevation: 3,
                              icon: const Icon(Icons.add_alert_rounded, size: 18),
                              label: Text(
                                l10n.mapActionReport,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 8),
                            FloatingActionButton.extended(
                              key: const ValueKey('map_nearby_help_btn'),
                              heroTag: 'btn_nearby_help',
                              onPressed: () => _openHelpPointsSheet(),
                              backgroundColor: AppTheme.primaryNavy,
                              foregroundColor: Colors.white,
                              elevation: 3,
                              icon: _isLoadingHelpPoints
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.local_hospital_rounded, size: 18),
                              label: Text(
                                _isLoadingHelpPoints ? l10n.settingsCheckingBtn : l10n.mapActionHelpPoints,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right Map Controls: Compact Zoom Pill & Recenter Button
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SafeSurfaceCard(
                            padding: EdgeInsets.zero,
                            borderRadius: AppTheme.radiusCard,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 42,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.add, color: AppTheme.primaryNavy, size: 20),
                                    tooltip: l10n.mapZoomInTooltip,
                                    onPressed: _zoomIn,
                                  ),
                                ),
                                const Divider(height: 1, thickness: 1, color: AppTheme.borderHairline),
                                SizedBox(
                                  width: 42,
                                  height: 40,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.remove, color: AppTheme.primaryNavy, size: 20),
                                    tooltip: l10n.mapZoomOutTooltip,
                                    onPressed: _zoomOut,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildMapActionButton(
                            icon: _showRiskZones
                                ? Icons.layers_rounded
                                : Icons.layers_outlined,
                            tooltip: 'Toggle Safety Risk Zones',
                            iconColor: _showRiskZones
                                ? AppTheme.warningAmber
                                : AppTheme.textMuted,
                            onTap: () {
                              setState(() => _showRiskZones = !_showRiskZones);
                              _syncMapLibreData();
                            },
                          ),
                          const SizedBox(height: 8),
                          _buildMapActionButton(
                            icon: Icons.my_location_rounded,
                            tooltip: l10n.mapRecenterTooltip,
                            iconColor: _userLocation != null ? AppTheme.accentTeal : AppTheme.alertRed,
                            onTap: _recenterMap,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: _selectedDestination != null
                        ? _buildActiveDestinationOrMultiRouteCard()
                        : _selectedHelpPoint != null
                            ? _buildSelectedHelpPointCard(_selectedHelpPoint!)
                            : _buildCoordinatesStatusCard(),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
        },
      ),
    );
  }

  Widget _buildMapLibreCanvas(LatLng centerPosition) {
    final target = _toMl(centerPosition);
    void handleMapClick(math.Point<double> _, ml.LatLng _) {
      if (_showSuggestions) {
        setState(() => _showSuggestions = false);
        _searchFocusNode.unfocus();
      }
    }

    if (widget.mapBuilder != null) {
      return widget.mapBuilder!(
        styleString: MapLibreOverlayBuilder.libertyStyleUrl,
        initialTarget: target,
        initialZoom: _currentZoom,
        onMapCreated: _onMapLibreCreated,
        onStyleLoaded: _onMapLibreStyleLoaded,
        onMapClick: handleMapClick,
      );
    }

    if (_isFlutterTestEnv) {
      return GestureDetector(
        key: const ValueKey('maplibre_test_placeholder'),
        onTap: () => handleMapClick(const math.Point(0, 0), target),
        child: const SizedBox.expand(
          child: ColoredBox(color: Color(0xFFF1F5F9)),
        ),
      );
    }

    return ml.MapLibreMap(
      styleString: MapLibreOverlayBuilder.libertyStyleUrl,
      initialCameraPosition: ml.CameraPosition(
        target: target,
        zoom: _currentZoom,
      ),
      minMaxZoomPreference: const ml.MinMaxZoomPreference(3.0, 19.0),
      myLocationEnabled: false,
      compassEnabled: true,
      trackCameraPosition: true,
      attributionButtonPosition: ml.AttributionButtonPosition.topLeft,
      onMapCreated: _onMapLibreCreated,
      onStyleLoadedCallback: _onMapLibreStyleLoaded,
      onMapClick: handleMapClick,
      onCameraIdle: () {
        final zoom = _mapLibreController?.cameraPosition?.zoom;
        if (zoom != null && mounted) {
          _currentZoom = zoom;
        }
      },
    );
  }

  /// Bottom Card: Collapsible Mobile Route Panel + Expandable Multi-Route Sheet
  Widget _buildActiveDestinationOrMultiRouteCard() {
    final l10n = LocaleController.l10nOf(context);
    final destination = _selectedDestination!;
    final hasRoutes = _availableRoutes.isNotEmpty;
    final currentRoute = hasRoutes && _selectedRouteIndex < _availableRoutes.length
        ? _availableRoutes[_selectedRouteIndex]
        : null;

    final scoredOption = (_comparisonResult != null &&
            _selectedRouteIndex < _comparisonResult!.routes.length)
        ? _comparisonResult!.routes[_selectedRouteIndex]
        : null;

    // Default Collapsed State when routes are ready
    if (hasRoutes && currentRoute != null && !_isRoutePanelExpanded) {
      final routeCountLabel = _availableRoutes.length == 1
          ? '1 route'
          : '${_availableRoutes.length} routes';
      return SafeSurfaceCard(
        key: const ValueKey('collapsed_route_panel'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        borderRadius: AppTheme.radiusCard,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              key: const ValueKey('expand_route_panel_tap'),
              onTap: () => setState(() => _isRoutePanelExpanded = true),
              borderRadius: BorderRadius.circular(10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.alt_route_rounded,
                      color: AppTheme.accentTeal,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Available Routes',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: AppTheme.backgroundLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.borderHairline),
                              ),
                              child: Text(
                                routeCountLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          destination.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: AppTheme.primaryNavy,
                    size: 22,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SafeStatusPill(
                  label: l10n.formatRouteDistance(currentRoute.distanceMeters),
                  tone: SafeStatusTone.teal,
                  icon: Icons.straighten_rounded,
                ),
                SafeStatusPill(
                  label: l10n.formatRouteDuration(currentRoute.durationSeconds),
                  tone: SafeStatusTone.neutral,
                  icon: Icons.directions_walk_rounded,
                ),
                if (scoredOption != null)
                  SafeStatusPill(
                    label: '${scoredOption.safetyScore}/100',
                    tone: scoredOption.safetyScore >= 75
                        ? SafeStatusTone.teal
                        : (scoredOption.safetyScore >= 50
                            ? SafeStatusTone.amber
                            : SafeStatusTone.red),
                    icon: Icons.shield_rounded,
                  )
                else if (_isLoadingComparison)
                  const Text(
                    'Scoring...',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _fitAllRoutesBounds(_availableRoutes),
                  icon: const Icon(Icons.crop_free_rounded, size: 14),
                  label: Text(l10n.mapFitMap, style: const TextStyle(fontSize: 11.5)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _clearRoute,
                  icon: const Icon(Icons.layers_clear_rounded, size: 14),
                  label: Text(l10n.mapClearRoutes, style: const TextStyle(fontSize: 11.5)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textDark,
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                ElevatedButton.icon(
                  key: const ValueKey('open_google_maps_btn'),
                  onPressed: _openSelectedDestinationInGoogleMaps,
                  icon: const Icon(Icons.open_in_new_rounded, size: 14),
                  label: const Text('Open in Google Maps', style: TextStyle(fontSize: 11.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return SafeSurfaceCard(
      key: const ValueKey('expanded_route_panel'),
      padding: EdgeInsets.zero,
      borderRadius: AppTheme.radiusCard,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.54,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Destination Name, Collapse (when routes ready), and Clear Action
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.alertRedSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.location_on_rounded, color: AppTheme.alertRed, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          destination.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          destination.shortAddress,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (hasRoutes)
                    IconButton(
                      key: const ValueKey('collapse_route_panel_btn'),
                      tooltip: 'Collapse routes',
                      onPressed: () => setState(() => _isRoutePanelExpanded = false),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.primaryNavy),
                      visualDensity: VisualDensity.compact,
                    ),
                  TextButton(
                    onPressed: _clearDestination,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.alertRed,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(l10n.commonClear, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ],
              ),

              const Divider(height: 18, color: AppTheme.borderHairline),

              // State A: Multi-Route Options & Safe Route Recommendations
              if (hasRoutes && currentRoute != null) ...[
                // 1. Horizontal Route Switcher Cards (Responsive to font scaling)
                if (_availableRoutes.length > 1) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.mapAvailableRouteOptions,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.mapOptionsFound(_availableRoutes.length),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(_availableRoutes.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index == _availableRoutes.length - 1 ? 0 : 10,
                            ),
                            child: _buildRouteSelectorCard(index),
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 2. Recommendation Reason Banner
                if (_comparisonResult != null && scoredOption != null) ...[
                  _buildRecommendationBanner(scoredOption),
                  const SizedBox(height: 10),
                ],

                // 3. Distance & Duration Stat Boxes for Selected Route
                Row(
                  children: [
                    Expanded(
                      child: SafeMetricTile(
                        icon: Icons.straighten_rounded,
                        label: l10n.mapMetricDistance,
                        value: l10n.formatRouteDistance(currentRoute.distanceMeters),
                        accentColor: AppTheme.accentTeal,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SafeMetricTile(
                        icon: Icons.directions_walk_rounded,
                        label: l10n.mapMetricWalkTime,
                        value: l10n.formatRouteDuration(currentRoute.durationSeconds),
                        accentColor: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 4. AI Safety Score Card with Factor Breakdown for Active Route
                _buildSafetyScoreCard(scoredOption),

                const SizedBox(height: 10),

                // 5. Route Action Controls: Fit Map & Clear Routes
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SafeStatusPill(
                          label: l10n.mapOsrmMultiRoute,
                          tone: SafeStatusTone.teal,
                          icon: Icons.alt_route_rounded,
                          maxLines: 2,
                        ),
                        Text(
                          l10n.mapFromLiveGps,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _fitAllRoutesBounds(_availableRoutes),
                          icon: const Icon(Icons.crop_free_rounded, size: 15),
                          label: Text(l10n.mapFitMap, style: const TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _clearRoute,
                          icon: const Icon(Icons.layers_clear_rounded, size: 15),
                          label: Text(l10n.mapClearRoutes, style: const TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.textDark,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        ElevatedButton.icon(
                          key: const ValueKey('open_google_maps_btn'),
                          onPressed: _openSelectedDestinationInGoogleMaps,
                          icon: const Icon(Icons.open_in_new_rounded, size: 15),
                          label: const Text('Open in Google Maps', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryNavy,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ]
              // State B: Routes Loading
              else if (_isLoadingRoutes) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: AppTheme.accentTeal),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.mapGeneratingRoutes,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]
              // State C: Route Error
              else if (_routeErrorMessage != null) ...[
                SafeNoticeBanner(
                  message: _routeErrorMessage!,
                  tone: SafeNoticeTone.danger,
                  icon: Icons.warning_amber_rounded,
                  actionLabel: l10n.commonRetry,
                  onActionTap: _fetchWalkingRoutes,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    key: const ValueKey('open_google_maps_fallback_btn'),
                    onPressed: _openSelectedDestinationInGoogleMaps,
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: const Text('Open in Google Maps', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ]
              // State D: Destination Ready (No route requested yet)
              else ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Text(
                        _userLocation != null
                            ? l10n.mapSelectDestCompareMsg
                            : l10n.mapDetectGpsFirst,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _fetchWalkingRoutes,
                      icon: const Icon(Icons.alt_route_rounded, size: 16),
                      label: Text(l10n.mapCompareSafeRoutes, style: const TextStyle(fontSize: 12.5)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Individual Route Selection Card in horizontal switcher
  Widget _buildRouteSelectorCard(int index) {
    final l10n = LocaleController.l10nOf(context);
    final route = _availableRoutes[index];
    final isSelected = (index == _selectedRouteIndex);
    final scoredOption = (_comparisonResult != null && index < _comparisonResult!.routes.length)
        ? _comparisonResult!.routes[index]
        : null;

    final isRecommended = scoredOption?.isRecommended ?? (index == 0);
    final score = scoredOption?.safetyScore;
    final riskColor = scoredOption?.riskColor ?? AppTheme.accentTeal;

    return InkWell(
      key: ValueKey('route_selector_card_$index'),
      onTap: () => _selectRouteOption(index),
      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 196,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isRecommended ? AppTheme.accentTealSurface : AppTheme.surfaceSubtle)
              : AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
          border: Border.all(
            color: isSelected
                ? (isRecommended ? AppTheme.accentTeal : AppTheme.primaryNavy)
                : AppTheme.borderHairline,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: (isRecommended ? AppTheme.accentTeal : AppTheme.primaryNavy)
                        .withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.mapRouteNumber(index + 1),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppTheme.primaryNavy : AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: SafeStatusPill(
                    label: isRecommended ? l10n.mapBadgeSafest : l10n.mapBadgeAlt,
                    tone: isRecommended ? SafeStatusTone.teal : SafeStatusTone.neutral,
                    icon: isRecommended ? Icons.star_rounded : null,
                    solid: isRecommended,
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (score != null) ...[
                  Icon(scoredOption?.riskIcon ?? Icons.shield_rounded, size: 15, color: riskColor),
                  const SizedBox(width: 4),
                  Text(
                    '$score/100',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: riskColor),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '(${l10n.riskLevelLabel(score, scoredOption?.riskLevel)})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: riskColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                ] else ...[
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 1.5, color: AppTheme.accentTeal),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.mapScoringProgress,
                      style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.formatRouteDistance(route.distanceMeters)} • ${l10n.formatRouteDuration(route.durationSeconds)}',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Banner explaining why the selected route is recommended or how it compares to the safest route
  Widget _buildRecommendationBanner(ScoredRouteOptionModel scoredOption) {
    final l10n = LocaleController.l10nOf(context);
    final isRec = scoredOption.isRecommended;
    final bestScore = (_comparisonResult != null &&
            _comparisonResult!.recommendedRouteIndex < _comparisonResult!.routes.length)
        ? _comparisonResult!.routes[_comparisonResult!.recommendedRouteIndex].safetyScore
        : scoredOption.safetyScore;
    final rawReason = l10n.recommendationReasonLabel(scoredOption, bestScore);

    return SafeNoticeBanner(
      title: isRec ? l10n.mapRecommendedBannerTitle : l10n.mapAlternativeBannerTitle,
      message: l10n.isEnglish ? scoredOption.recommendationReason : rawReason,
      tone: isRec ? SafeNoticeTone.success : SafeNoticeTone.neutral,
      icon: isRec ? Icons.verified_user_rounded : Icons.info_outline_rounded,
      actionLabel: (!isRec && _comparisonResult != null) ? l10n.mapSwitchToSafest : null,
      onActionTap: (!isRec && _comparisonResult != null)
          ? () => _selectRouteOption(_comparisonResult!.recommendedRouteIndex)
          : null,
      padding: const EdgeInsets.all(11),
    );
  }

  /// AI-Based Safety Score Component with Factor Breakdown and Disclaimers (Stage 6 & Stage 7)
  Widget _buildSafetyScoreCard(ScoredRouteOptionModel? scoreOption) {
    final l10n = LocaleController.l10nOf(context);
    if (_isLoadingComparison) {
      return SafeSurfaceCard(
        padding: const EdgeInsets.all(12),
        borderRadius: AppTheme.radiusControl,
        elevated: false,
        backgroundColor: AppTheme.surfaceSubtle,
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentTeal),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.mapCalculatingScores,
                style: const TextStyle(fontSize: 12.5, color: AppTheme.primaryNavy, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }

    if (scoreOption == null) {
      return const SizedBox.shrink();
    }

    final riskTone = scoreOption.safetyScore >= 75
        ? SafeStatusTone.teal
        : scoreOption.safetyScore >= 50
            ? SafeStatusTone.amber
            : SafeStatusTone.red;

    return SafeSurfaceCard(
      key: ValueKey('safety_score_card_${scoreOption.routeIndex}'),
      padding: const EdgeInsets.all(14),
      borderRadius: AppTheme.radiusControl,
      elevated: false,
      backgroundColor: scoreOption.riskColor.withValues(alpha: 0.05),
      borderColor: scoreOption.riskColor.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Score Badge, Risk Pill & Breakdown Button
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scoreOption.riskColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: scoreOption.riskColor.withValues(alpha: 0.30),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${scoreOption.safetyScore}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SafeStatusPill(
                          label: l10n
                              .riskLevelLabel(
                                scoreOption.safetyScore,
                                scoreOption.riskLevel,
                              )
                              .toUpperCase(),
                          tone: riskTone,
                          icon: scoreOption.riskIcon,
                          maxLines: 2,
                        ),
                        if (_comparisonResult?.isOfflineEstimate ?? false)
                          SafeStatusPill(
                            label: l10n.mapOfflineEstimate,
                            tone: SafeStatusTone.neutral,
                            maxLines: 2,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.mapRouteSafetyIndex(
                        l10n.routeNameLabel(
                          scoreOption.routeIndex,
                          scoreOption.routeName,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 115),
                child: TextButton.icon(
                  key: const ValueKey('toggle_safety_details_button'),
                  onPressed: () {
                    setState(() => _showSafetyDetails = !_showSafetyDetails);
                  },
                  icon: Icon(
                    _showSafetyDetails ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    size: 18,
                    color: AppTheme.primaryNavy,
                  ),
                  label: Text(
                    _showSafetyDetails ? l10n.mapHideFactors : l10n.mapShowFactors,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                ),
              ),
            ],
          ),

          // Collapsible Detailed Factor Breakdown with smooth finite transition
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_showSafetyDetails
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(height: 18, color: AppTheme.borderHairline),
                      Text(
                        l10n.mapFactorContributionsHeading,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 10),

                      ...scoreOption.factors.map(
                        (factor) => _buildFactorItem(factor, scoreOption.routeIndex),
                      ),

                      const SizedBox(height: 6),

                      if (scoreOption.safetyTips.isNotEmpty) ...[
                        SafeSurfaceCard(
                          padding: const EdgeInsets.all(10),
                          borderRadius: AppTheme.radiusSmall,
                          elevated: false,
                          backgroundColor: AppTheme.surfaceWhite,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.tips_and_updates_outlined,
                                    size: 16,
                                    color: AppTheme.accentTeal,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      l10n.mapSafetyTipsHeading,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryNavy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ...scoreOption.safetyTips.map(
                                (tip) => Padding(
                                  padding: const EdgeInsets.only(bottom: 3.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '• ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.accentTeal,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          l10n.safetyTipLabel(tip),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textDark,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      SafeNoticeBanner(
                        title: l10n.mapSafetyNoticeTitle,
                        message:
                            '${l10n.safetyDisclaimerLabel(_comparisonResult?.disclaimer)}\n${l10n.safetyDataNoticeLabel(_comparisonResult?.dataNotice)}',
                        tone: SafeNoticeTone.warning,
                        icon: Icons.info_outline_rounded,
                        padding: const EdgeInsets.all(10),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// Individual factor row widget specifically key-bound to the active route
  Widget _buildFactorItem(FactorScoreModel factor, [int routeIndex = 0]) {
    final l10n = LocaleController.l10nOf(context);
    Color barColor;
    if (factor.score >= 75) {
      barColor = AppTheme.accentTeal;
    } else if (factor.score >= 50) {
      barColor = AppTheme.warningAmber;
    } else {
      barColor = AppTheme.alertRed;
    }

    return Padding(
      key: ValueKey('factor_${routeIndex}_${factor.factorId}'),
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(factor.icon, size: 15, color: AppTheme.primaryNavy),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.safetyFactorLabel(factor.factorId, factor.name),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              SafeStatusPill(
                label: l10n.mapWeightTag((factor.weight * 100).round()),
                tone: SafeStatusTone.neutral,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
              const SizedBox(width: 6),
              Text(
                '${factor.score.round()}/100',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: barColor),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              key: ValueKey('progress_${routeIndex}_${factor.factorId}'),
              value: (factor.score / 100.0).clamp(0.0, 1.0),
              backgroundColor: AppTheme.borderHairline,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            l10n.safetyFactorDetailsLabel(factor),
            style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  /// Default Bottom Card displaying GPS position and Map Attribution
  Widget _buildCoordinatesStatusCard() {
    final l10n = LocaleController.l10nOf(context);
    final gpsAcquired = _userLocation != null;
    return SafeSurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: AppTheme.radiusCard,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 13.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  gpsAcquired ? Icons.gps_fixed_rounded : Icons.gps_not_fixed_rounded,
                  color: gpsAcquired ? AppTheme.accentTeal : AppTheme.warningAmber,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    gpsAcquired ? l10n.mapLiveGpsActive : l10n.mapGpsPositionPending,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 135),
                  child: SafeStatusPill(
                    label: gpsAcquired ? l10n.mapStatusAcquired : l10n.mapStatusPending,
                    tone: gpsAcquired ? SafeStatusTone.teal : SafeStatusTone.amber,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (gpsAcquired && _userLocationLabel != null && _userLocationLabel!.isNotEmpty) ...[
              Text(
                _userLocationLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              gpsAcquired
                  ? '${l10n.mapCoordsAccuracy(
                      _userLocation!.latitude.toStringAsFixed(5),
                      _userLocation!.longitude.toStringAsFixed(5),
                      (_accuracy ?? 0).round(),
                    )} • ${_locationSource == 'last_known' ? 'Last-known' : (_isLocationFallbackOrPoor ? 'Low accuracy' : 'Fresh GPS')}'
                  : l10n.mapDetectGpsHint,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                const Text(
                  'Map & Routing © OpenStreetMap & SafeRoute AI',
                  style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                ),
                SafeStatusPill(
                  label: l10n.mapOsmAttribution,
                  tone: SafeStatusTone.teal,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Selected OpenStreetMap Police Station or Hospital details card
  Widget _buildSelectedHelpPointCard(HelpPoint place) {
    final l10n = LocaleController.l10nOf(context);
    final badgeColor = place.isPolice ? AppTheme.infoBlue : AppTheme.alertRed;
    return SafeSurfaceCard(
      key: const ValueKey('selected_help_point_card'),
      padding: EdgeInsets.zero,
      borderRadius: AppTheme.radiusCard,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    place.isPolice ? Icons.local_police_rounded : Icons.local_hospital_rounded,
                    color: badgeColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${l10n.helpCategoryLabel(place.category)} • ${l10n.formatDistanceAway(place.distanceMeters)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: AppTheme.textMuted),
                  onPressed: () => setState(() => _selectedHelpPoint = null),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              place.locationText,
              style: const TextStyle(fontSize: 12.5, color: AppTheme.textDark),
            ),
            if (place.openingHours != null) ...[
              const SizedBox(height: 3),
              Text(
                l10n.mapOsmHoursLabel(place.openingHours!),
                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            ],
            const SizedBox(height: 8),
            SafeNoticeBanner(
              message: l10n.helpSourceNoticeDefault,
              tone: SafeNoticeTone.neutral,
              icon: Icons.public_rounded,
              padding: const EdgeInsets.all(9),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ElevatedButton.icon(
                  key: const ValueKey('help_point_directions_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentTeal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _previewRouteToHelpPoint(place),
                  icon: const Icon(Icons.alt_route_rounded, size: 18),
                  label: Text(l10n.mapCompareSafeRoutes, style: const TextStyle(fontSize: 13)),
                ),
                OutlinedButton(
                  onPressed: () => _openHelpPointsSheet(categoryFilter: _helpPointsCategoryFilter),
                  child: Text(l10n.mapAllHelpPoints, style: const TextStyle(fontSize: 12.5)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Floating map tool button
  Widget _buildMapActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color iconColor = AppTheme.primaryNavy,
  }) {
    return SizedBox(
      width: 42,
      height: 42,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.borderHairline),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryNavy.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(icon, color: iconColor, size: 20),
          tooltip: tooltip,
          onPressed: onTap,
        ),
      ),
    );
  }

  /// Error banner when location permission is denied or GPS is disabled
  Widget _buildLocationErrorBanner() {
    final l10n = LocaleController.l10nOf(context);
    final displayLocError = _locationErrorResult != null
        ? l10n.localizeLocationError(_locationErrorResult!)
        : (_locationErrorMessage ?? l10n.mapWaitingGpsFix);

    return SafeSurfaceCard(
      padding: const EdgeInsets.all(14),
      borderRadius: AppTheme.radiusControl,
      backgroundColor: AppTheme.alertRedSurface,
      borderColor: AppTheme.alertRed.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: AppTheme.alertRed, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.mapLocationAccessRequired,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppTheme.alertRed),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.close_rounded, size: 18, color: AppTheme.alertRed),
                onPressed: () => setState(() => _locationErrorMessage = null),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            displayLocError,
            style: const TextStyle(fontSize: 12.5, color: AppTheme.textDark, height: 1.35),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_locationErrorType == LocationErrorType.serviceDisabled)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  onPressed: () async {
                    await LocationService.openLocationSettings();
                    _detectLocation();
                  },
                  child: Text(l10n.mapEnableGps, style: const TextStyle(fontSize: 12.5)),
                )
              else if (_locationErrorType == LocationErrorType.permissionDeniedForever)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  onPressed: () async {
                    await LocationService.openAppSettings();
                    _detectLocation();
                  },
                  child: Text(l10n.mapAppSettings, style: const TextStyle(fontSize: 12.5)),
                )
              else
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  onPressed: _detectLocation,
                  child: Text(l10n.mapRetryLocation, style: const TextStyle(fontSize: 12.5)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
