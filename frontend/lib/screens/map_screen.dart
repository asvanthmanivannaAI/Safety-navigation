// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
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
import '../widgets/report_hazard_dialog.dart';
import '../widgets/stage9_map_sheets.dart';

class MapScreen extends StatefulWidget {
  final ValueNotifier<String?>? mapActionNotifier;
  final http.Client? httpClient;
  final Future<LocationResult> Function()? locationFetcher;
  final Future<DirectionsLaunchResult> Function(HelpPoint)? directionsLauncher;

  const MapScreen({
    super.key,
    this.mapActionNotifier,
    this.httpClient,
    this.locationFetcher,
    this.directionsLauncher,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Map state
  static const LatLng _defaultCenter = LatLng(12.9716, 77.5946); // Fallback center (Bangalore)
  LatLng? _userLocation;
  double? _accuracy;
  bool _isLoadingLocation = true;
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

  // Stage 9: Community Reports & Nearby Help Points state
  NearbyReportsResult? _reportsResult;
  bool _isLoadingReports = false;
  final bool _showReportMarkers = true;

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
    _mapController.dispose();
    super.dispose();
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
  Future<void> _detectLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationErrorMessage = null;
      _locationErrorType = null;
    });

    final fetcher = widget.locationFetcher ?? LocationService.getCurrentLocation;
    final result = await fetcher();

    if (!mounted) return;

    if (result.success && result.position != null) {
      setState(() {
        _isLoadingLocation = false;
        _userLocation = result.position;
        _accuracy = result.accuracy;
        _locationErrorResult = null;
        _locationErrorMessage = null;
      });

      _fetchNearbyReports(result.position!);

      // If user hasn't selected a destination, recenter map to current position
      if (_selectedDestination == null) {
        _mapController.move(result.position!, _currentZoom);
      } else if (_availableRoutes.isEmpty && !_isLoadingRoutes) {
        _fetchWalkingRoutes();
      }
    } else {
      setState(() {
        _isLoadingLocation = false;
        _locationErrorResult = result;
        _locationErrorMessage = result.errorMessage;
        _locationErrorType = result.errorType;
      });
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
    });

    // Smoothly pan map camera to selected destination point
    _mapController.move(destination.point, 16.0);

    // Automatically trigger walking routes calculation if user GPS location is available
    if (_userLocation != null) {
      _fetchWalkingRoutes();
    }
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
      );

      if (!mounted) return;

      setState(() {
        _availableRoutes = routes;
        _isLoadingRoutes = false;
      });

      // Fit map camera bounds to encompass all points across all generated routes
      _fitAllRoutesBounds(routes);

      // Evaluate AI safety scores and compare alternatives (Stage 6 & Stage 7)
      _compareRoutesWithBackend(routes);
    } on RoutingException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingRoutes = false;
        _routeErrorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingRoutes = false;
        _routeErrorMessage = 'Unexpected routing error: $e';
      });
    }
  }

  /// Compares all alternative routes using the backend safety-scoring API (Stage 7)
  Future<void> _compareRoutesWithBackend(List<RouteResult> routes) async {
    setState(() {
      _isLoadingComparison = true;
    });

    try {
      final result = await SafetyService.compareWalkingRoutes(
        routes: routes,
        startName: 'Live GPS Location',
        destinationName: _selectedDestination?.name ?? 'Destination',
      );

      if (!mounted) return;

      setState(() {
        _comparisonResult = result;
        // Automatically preselect the recommended route
        _selectedRouteIndex = result.recommendedRouteIndex;
        _isLoadingComparison = false;
      });
    } catch (_) {
      if (!mounted) return;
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
        final bounds = LatLngBounds.fromPoints(allPoints);
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.only(
              left: 48,
              right: 48,
              top: 140, // Avoid top search bar & filter chips
              bottom: 270, // Avoid bottom route comparison card
            ),
          ),
        );
      }
    } catch (_) {
      if (routes.isNotEmpty && routes.first.points.isNotEmpty) {
        _mapController.move(routes.first.points.first, 15.0);
      }
    }
  }

  /// Selects a specific route option manually (Stage 7)
  void _selectRouteOption(int index) {
    if (index < 0 || index >= _availableRoutes.length) return;
    setState(() {
      _selectedRouteIndex = index;
    });
  }

  /// Clear the active routes while retaining the destination marker
  void _clearRoute() {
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
      _mapController.move(_selectedDestination!.point, 16.0);
    }
  }

  /// Clear the destination marker, search query, displayed routes, and safety evaluations
  void _clearDestination() {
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
      _mapController.move(_userLocation!, _currentZoom);
    }
  }

  /// Recenter the map onto the current user location or trigger detection
  void _recenterMap() {
    if (_userLocation != null) {
      final l10n = LocaleController.l10nOf(context);
      _mapController.move(_userLocation!, _currentZoom);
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
    _mapController.move(_mapController.camera.center, _currentZoom);
  }

  void _zoomOut() {
    setState(() {
      _currentZoom = (_currentZoom - 1).clamp(3.0, 19.0);
    });
    _mapController.move(_mapController.camera.center, _currentZoom);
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
    setState(() => _isLoadingReports = true);
    final res = await CommunityReportsService.fetchNearbyReports(
      center: center,
      client: widget.httpClient,
    );
    if (!mounted) return;
    setState(() {
      _isLoadingReports = false;
      _reportsResult = res;
    });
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
    _mapController.move(created.point, _currentZoom);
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
    await _fetchNearbyReports();
    if (!mounted) return;
    showNearbyReportsSheet(
      context: context,
      result: _reportsResult,
      isLoading: _isLoadingReports,
      onRefresh: () async {
        await _fetchNearbyReports();
        return _reportsResult;
      },
      onOpenReportForm: _openSubmitReportDialog,
      onSelectReport: (report) {
        _mapController.move(report.point, 16.5);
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
    if (mounted) {
      setState(() => _isLoadingHelpPoints = true);
    }

    if (_userLocation == null) {
      await _detectLocation();
      if (!mounted) return null;
    }

    if (_userLocation == null) {
      setState(() => _isLoadingHelpPoints = false);
      return _helpPointsResult;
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
    return res;
  }

  Future<void> _openHelpPointsSheet({String? categoryFilter}) async {
    setState(() => _helpPointsCategoryFilter = categoryFilter);

    final refreshed = await _refreshHelpPointsData();
    if (!mounted) return;

    showNearbyHelpPointsSheet(
      context: context,
      result: refreshed ?? _helpPointsResult,
      isLoading: false,
      hasLocation: _userLocation != null,
      categoryFilter: _helpPointsCategoryFilter,
      onFilterChanged: (cat) {
        if (mounted) {
          setState(() => _helpPointsCategoryFilter = cat);
        }
      },
      onRefresh: _refreshHelpPointsData,
      onSelectPlace: (place) {
        setState(() => _selectedHelpPoint = place);
        _mapController.move(place.point, 16.5);
      },
      onOpenDirections: _launchHelpPointDirections,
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
          // 1. OpenStreetMap Tile Layer, Multi-Route Polylines & Markers
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: centerPosition,
              initialZoom: _currentZoom,
              minZoom: 3.0,
              maxZoom: 19.0,
              onTap: (_, _) {
                // Tapping map dismisses suggestion dropdown and unfocuses search
                if (_showSuggestions) {
                  setState(() => _showSuggestions = false);
                  _searchFocusNode.unfocus();
                }
              },
              onPositionChanged: (camera, hasGesture) {
                if (hasGesture) {
                  _currentZoom = camera.zoom;
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.saferoute.saferoute_app',
                maxZoom: 19,
              ),

              // Stage 7: Multi-Route Polyline Layer (Displays All Available Routes in Distinct Colors)
              if (_availableRoutes.isNotEmpty)
                PolylineLayer(
                  polylines: _buildMultiRoutePolylines(),
                ),

              // Markers Layer: User GPS, Community Reports, Nearby Help Points & Destination Pin
              MarkerLayer(
                markers: [
                  // User Live GPS Marker
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 64,
                      height: 64,
                      child: _buildLiveUserMarker(),
                    ),

                  // Stage 9: Community Safety Report Markers (Unverified)
                  if (_showReportMarkers && _reportsResult != null)
                    ..._reportsResult!.reports.map(
                      (report) => Marker(
                        point: report.point,
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => _openReportDetails(report),
                          child: Opacity(
                            opacity: report.isStale ? 0.65 : 1.0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: categoryInfoFor(report.category).color,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Icon(
                                categoryInfoFor(report.category).icon,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Stage 9: Nearby OpenStreetMap Help Points (Police & Hospitals)
                  if (_showHelpMarkers && _helpPointsResult != null)
                    ..._helpPointsResult!.places.where((p) {
                      if (_helpPointsCategoryFilter == 'police') return p.isPolice;
                      if (_helpPointsCategoryFilter == 'hospital') return !p.isPolice;
                      return true;
                    }).map((place) {
                      final isSelected = _selectedHelpPoint?.osmId == place.osmId;
                      final bgColor = place.isPolice ? AppTheme.infoBlue : AppTheme.alertRed;
                      return Marker(
                        point: place.point,
                        width: isSelected ? 48 : 40,
                        height: isSelected ? 48 : 40,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedHelpPoint = place);
                            _mapController.move(place.point, 16.5);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: bgColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryNavy : Colors.white,
                                width: isSelected ? 3 : 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.24),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              place.isPolice ? Icons.local_police_rounded : Icons.local_hospital_rounded,
                              color: Colors.white,
                              size: isSelected ? 22 : 18,
                            ),
                          ),
                        ),
                      );
                    }),

                  // Destination Marker
                  if (_selectedDestination != null)
                    Marker(
                      point: _selectedDestination!.point,
                      width: 140,
                      height: 80,
                      child: _buildDestinationMarker(_selectedDestination!),
                    ),
                ],
              ),
            ],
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
                              onPressed: _isLoadingHelpPoints ? null : () => _openHelpPointsSheet(),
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

  /// Builds polylines for all available route options using clearly distinguishable colors (Stage 7)
  List<Polyline> _buildMultiRoutePolylines() {
    final polylines = <Polyline>[];

    // Colors for unselected alternative paths
    final alternativeColors = [
      const Color(0xFF6366F1), // Indigo
      const Color(0xFF64748B), // Slate
      const Color(0xFF0284C7), // Sky Blue
    ];

    // 1. Draw all UNSELECTED alternative routes first (underneath)
    for (int i = 0; i < _availableRoutes.length; i++) {
      if (i == _selectedRouteIndex) continue;
      final route = _availableRoutes[i];
      final color = alternativeColors[i % alternativeColors.length];

      // Muted border line
      polylines.add(
        Polyline(
          points: route.points,
          strokeWidth: 5.5,
          color: AppTheme.primaryNavy.withValues(alpha: 0.35),
        ),
      );
      // Muted route line
      polylines.add(
        Polyline(
          points: route.points,
          strokeWidth: 3.5,
          color: color.withValues(alpha: 0.75),
        ),
      );
    }

    // 2. Draw the CURRENTLY SELECTED route ON TOP with prominent highlight
    if (_selectedRouteIndex < _availableRoutes.length) {
      final selectedRoute = _availableRoutes[_selectedRouteIndex];
      final scoredOption = (_comparisonResult != null &&
              _selectedRouteIndex < _comparisonResult!.routes.length)
          ? _comparisonResult!.routes[_selectedRouteIndex]
          : null;

      final highlightColor = scoredOption?.riskColor ?? AppTheme.accentTeal;

      // Outer bold navy outline for high contrast
      polylines.add(
        Polyline(
          points: selectedRoute.points,
          strokeWidth: 7.0,
          color: AppTheme.primaryNavy.withValues(alpha: 0.65),
        ),
      );
      // Vivid active route core path
      polylines.add(
        Polyline(
          points: selectedRoute.points,
          strokeWidth: 5.0,
          color: highlightColor,
        ),
      );
    }

    return polylines;
  }

  /// Live User Pulsing GPS Marker
  Widget _buildLiveUserMarker() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.accentTeal.withValues(alpha: 0.16),
          ),
        ),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.accentTeal.withValues(alpha: 0.30),
          ),
        ),
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.accentTeal,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Destination Marker with Title Chip
  Widget _buildDestinationMarker(SearchResult destination) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryNavy,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            destination.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppTheme.alertRed,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppTheme.alertRed.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.flag_rounded,
            color: Colors.white,
            size: 17,
          ),
        ),
      ],
    );
  }

  /// Bottom Card: Multi-Route Comparison, Safe Route Recommendation & Switcher (Stage 7)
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

    return SafeSurfaceCard(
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
              // Header Row: Destination Name and Clear Action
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
            Text(
              gpsAcquired
                  ? l10n.mapCoordsAccuracy(
                      _userLocation!.latitude.toStringAsFixed(5),
                      _userLocation!.longitude.toStringAsFixed(5),
                      (_accuracy ?? 0).round(),
                    )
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
                  onPressed: () => _launchHelpPointDirections(place),
                  icon: const Icon(Icons.directions_rounded, size: 18),
                  label: Text(l10n.mapOpenDirections, style: const TextStyle(fontSize: 13)),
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
