// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../services/satellite_poc_service.dart';
import '../theme/app_theme.dart';

typedef SatelliteMapWidgetBuilder = Widget Function({
  required String styleString,
  required SatellitePocPreset initialPreset,
  required void Function(MapLibreMapController controller) onMapCreated,
  required VoidCallback onStyleLoaded,
});

/// Isolated Proof of Concept screen testing MapLibre Flutter with:
/// 1) OpenAerialMap (`global.imagery.hotosm.org`)
/// 2) Esri World Imagery Evaluation (`server.arcgisonline.com`)
/// 3) Official ArcGIS Location Platform (`ibasemaps-api.arcgis.com?token=...`)
/// 4) OpenFreeMap vector road lines + road/place labels (`tiles.openfreemap.org`)
class SatellitePocScreen extends StatefulWidget {
  final SatelliteProvider initialProvider;
  final Future<SatelliteCoverageReport> Function(
    SatelliteProvider provider,
    SatellitePocPreset preset,
    int zoom,
    String? apiKey,
  )? providerCoverageProbe;
  final Future<SatelliteCoverageReport> Function(SatellitePocPreset preset)?
      coverageProbe;
  final Future<LabelSourceReport> Function()? labelProbe;
  final SatelliteMapWidgetBuilder? mapBuilder;

  const SatellitePocScreen({
    super.key,
    this.initialProvider = SatelliteProvider.esriWorldImageryEval,
    this.providerCoverageProbe,
    this.coverageProbe,
    this.labelProbe,
    this.mapBuilder,
  });

  @override
  State<SatellitePocScreen> createState() => _SatellitePocScreenState();
}

class _SatellitePocScreenState extends State<SatellitePocScreen> {
  late SatelliteProvider _selectedProvider;
  SatellitePocPreset _selectedPreset = SatellitePocService.chennaiPreset;
  int _probeZoom = 16;
  bool _showLabels = true;
  bool _showRoadLines = true;
  bool _styleLoaded = false;

  late final TextEditingController _apiKeyController;
  String _arcGisApiKey = SatellitePocService.compileTimeArcGisApiKey;

  bool _isProbing = false;
  SatelliteCoverageReport? _coverageReport;
  LabelSourceReport? _labelReport;

  MapLibreMapController? _mapController;

  static const List<int> _zoomOptions = [12, 16, 18];

  @override
  void initState() {
    super.initState();
    _selectedProvider = widget.initialProvider;
    _probeZoom = _selectedPreset.zoom.round();
    _apiKeyController = TextEditingController(text: _arcGisApiKey);
    _runProbesFor(_selectedPreset, zoomOverride: _probeZoom);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _runProbesFor(
    SatellitePocPreset preset, {
    int? zoomOverride,
  }) async {
    final targetZoom = zoomOverride ?? _probeZoom;
    setState(() {
      _isProbing = true;
    });

    final useDefaultHttp =
        (widget.providerCoverageProbe == null && widget.coverageProbe == null) ||
            widget.labelProbe == null;
    final httpClient = useDefaultHttp ? http.Client() : null;

    try {
      final Future<SatelliteCoverageReport> coverageFuture;
      if (widget.providerCoverageProbe != null) {
        coverageFuture = widget.providerCoverageProbe!(
          _selectedProvider,
          preset,
          targetZoom,
          _arcGisApiKey,
        );
      } else if (widget.coverageProbe != null) {
        coverageFuture = widget.coverageProbe!(preset);
      } else {
        coverageFuture = SatellitePocService.probeCoverage(
          provider: _selectedProvider,
          latitude: preset.latitude,
          longitude: preset.longitude,
          primaryZoom: targetZoom,
          arcGisApiKey: _arcGisApiKey,
          client: httpClient,
        );
      }

      final results = await Future.wait<Object>([
        coverageFuture,
        widget.labelProbe != null
            ? widget.labelProbe!()
            : SatellitePocService.probeLabelSource(client: httpClient),
      ]);

      if (!mounted) return;
      setState(() {
        _coverageReport = results[0] as SatelliteCoverageReport;
        _labelReport = results[1] as LabelSourceReport;
        _isProbing = false;
      });
    } finally {
      httpClient?.close();
    }
  }

  Future<void> _selectProvider(SatelliteProvider provider) async {
    setState(() {
      _selectedProvider = provider;
    });
    await _runProbesFor(_selectedPreset, zoomOverride: _probeZoom);
  }

  Future<void> _selectPreset(SatellitePocPreset preset) async {
    final zoom = preset.zoom.round();
    setState(() {
      _selectedPreset = preset;
      _probeZoom = zoom;
    });
    await _animateCamera(preset.latitude, preset.longitude, zoom.toDouble());
    await _runProbesFor(preset, zoomOverride: zoom);
  }

  Future<void> _selectZoom(int zoom) async {
    setState(() {
      _probeZoom = zoom;
    });
    await _animateCamera(
      _selectedPreset.latitude,
      _selectedPreset.longitude,
      zoom.toDouble(),
    );
    await _runProbesFor(_selectedPreset, zoomOverride: zoom);
  }

  Future<void> _animateCamera(double lat, double lng, double zoom) async {
    final controller = _mapController;
    if (controller == null) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(lat, lng), zoom),
    );
  }

  Future<void> _probeCurrentCameraCenter() async {
    final pos = _mapController?.cameraPosition;
    if (pos == null) {
      await _runProbesFor(_selectedPreset, zoomOverride: _probeZoom);
      return;
    }
    final customPreset = SatellitePocPreset(
      id: 'camera_center',
      name: 'Map Center',
      subtitle:
          '${pos.target.latitude.toStringAsFixed(4)}, ${pos.target.longitude.toStringAsFixed(4)}',
      latitude: pos.target.latitude,
      longitude: pos.target.longitude,
      zoom: pos.zoom,
    );
    await _runProbesFor(customPreset, zoomOverride: pos.zoom.round());
  }

  void _applyApiKey() {
    setState(() {
      _arcGisApiKey = _apiKeyController.text.trim();
    });
    _runProbesFor(_selectedPreset, zoomOverride: _probeZoom);
  }

  void _showLicenseDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Imagery & Label Licensing'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Esri World Imagery / ArcGIS Location Platform',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Production Endpoint: https://ibasemaps-api.arcgis.com/arcgis/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}?token=API_KEY\n'
                'Eval Endpoint: https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}\n'
                'Account & Free Tier: Free ArcGIS Location Platform account includes 2,000,000 basemap tiles/month (or 1,000 sessions/month); Pay-As-You-Go disabled by default; overage \$0.15/1,000 tiles or \$4.00/1,000 sessions.\n'
                'Commercial Apps & Attribution: Allowed under ArcGIS Location Platform Agreement using authenticated API keys + visible "Powered by Esri" and imagery source attribution (Esri, Vantor, Earthstar Geographics, GIS User Community). Unauthenticated endpoints must not be used for production commercial apps.',
                style: TextStyle(fontSize: 12, height: 1.35),
              ),
              SizedBox(height: 12),
              Text(
                'OpenAerialMap (HOT / OIN)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Endpoint: https://global.imagery.hotosm.org/{z}/{x}/{y}.png\n'
                'License: CC-BY 4.0 (Open Imagery Network contributors)\n'
                'Coverage Note: Crowdsourced/disaster imagery; currently has no datasets in Chennai.',
                style: TextStyle(fontSize: 12, height: 1.35),
              ),
              SizedBox(height: 12),
              Text(
                'Road & Place Labels (OpenFreeMap)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Endpoint: https://tiles.openfreemap.org/planet\n'
                'Attribution: OpenFreeMap © OpenMapTiles, Data from OpenStreetMap (ODbL)\n'
                'Requirement: Attribution required; free for public and commercial apps without API keys.',
                style: TextStyle(fontSize: 12, height: 1.35),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final styleString = SatellitePocService.buildMapLibreStyleJson(
      provider: _selectedProvider,
      arcGisApiKey: _arcGisApiKey,
      showLabels: _showLabels,
      showRoadLines: _showRoadLines,
    );

    final attributionText = SatellitePocService.attributionFor(
      _selectedProvider,
      showLabels: _showLabels,
      imageryCitation: _coverageReport?.imageryCitation,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Satellite Map PoC (MapLibre)'),
        actions: [
          IconButton(
            tooltip: 'Re-check coverage at current center',
            icon: const Icon(Icons.radar_rounded),
            onPressed: _isProbing ? null : _probeCurrentCameraCenter,
          ),
          IconButton(
            tooltip: 'Attribution & License Details',
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: _showLicenseDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Provider Selector
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: SatelliteProvider.values.map((provider) {
                    final selected = provider == _selectedProvider;
                    return ChoiceChip(
                      label: Text(
                        SatellitePocService.providerDisplayName(provider),
                      ),
                      selected: selected,
                      selectedColor:
                          AppTheme.primaryNavy.withValues(alpha: 0.14),
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.w500,
                        color: selected
                            ? AppTheme.primaryNavy
                            : AppTheme.textDark,
                      ),
                      onSelected: (_) => _selectProvider(provider),
                    );
                  }).toList(),
                ),

                // Optional ArcGIS API key input when Location Platform selected
                if (_selectedProvider ==
                    SatelliteProvider.esriLocationPlatform) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _apiKeyController,
                          obscureText: true,
                          style: const TextStyle(fontSize: 12),
                          decoration: const InputDecoration(
                            isDense: true,
                            hintText: 'Paste ArcGIS Location Platform API Key',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _isProbing ? null : _applyApiKey,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Apply',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 6),

                // Preset + Zoom Switcher
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ...SatellitePocService.presets.map((preset) {
                        final selected = preset.id == _selectedPreset.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(preset.name),
                            selected: selected,
                            selectedColor:
                                AppTheme.accentTeal.withValues(alpha: 0.2),
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.bold : FontWeight.w500,
                              color: selected
                                  ? AppTheme.primaryNavy
                                  : AppTheme.textDark,
                            ),
                            onSelected: (_) => _selectPreset(preset),
                          ),
                        );
                      }),
                      ..._zoomOptions.map((z) {
                        final selected = z == _probeZoom;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text('z$z'),
                            selected: selected,
                            onSelected: (_) => _selectZoom(z),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // Label Layer Toggles
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilterChip(
                      label: const Text(
                        'Road & Place Labels',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      selected: _showLabels,
                      onSelected: (v) => setState(() => _showLabels = v),
                    ),
                    if (_showLabels)
                      FilterChip(
                        label: const Text(
                          'Road Outlines',
                          style: TextStyle(fontSize: 11.5),
                        ),
                        selected: _showRoadLines,
                        onSelected: (v) => setState(() => _showRoadLines = v),
                      ),
                    Text(
                      _styleLoaded ? 'MapLibre ready' : 'Loading MapLibre...',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildStatusBanner(),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: widget.mapBuilder != null
                      ? widget.mapBuilder!(
                          styleString: styleString,
                          initialPreset: _selectedPreset,
                          onMapCreated: (c) => _mapController = c,
                          onStyleLoaded: () {
                            if (mounted) {
                              setState(() => _styleLoaded = true);
                            }
                          },
                        )
                      : MapLibreMap(
                          styleString: styleString,
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                              _selectedPreset.latitude,
                              _selectedPreset.longitude,
                            ),
                            zoom: _probeZoom.toDouble(),
                          ),
                          trackCameraPosition: true,
                          attributionEnabled: false,
                          logoEnabled: false,
                          onMapCreated: (controller) {
                            _mapController = controller;
                          },
                          onStyleLoadedCallback: () {
                            if (mounted) {
                              setState(() => _styleLoaded = true);
                            }
                          },
                        ),
                ),
                // Persistent Attribution Banner
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.76),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.copyright_rounded,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              attributionText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    if (_isProbing) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Testing satellite tiles and OpenFreeMap labels...',
                style: TextStyle(fontSize: 12, color: AppTheme.textDark),
              ),
            ),
          ],
        ),
      );
    }

    final coverage = _coverageReport;
    if (coverage == null) {
      return const SizedBox.shrink();
    }

    late final Color bgColor;
    late final Color borderColor;
    late final Color iconColor;
    late final IconData icon;
    late final String title;

    switch (coverage.status) {
      case SatelliteCoverageStatus.available:
        bgColor = const Color(0xFFECFDF5);
        borderColor = const Color(0xFF6EE7B7);
        iconColor = const Color(0xFF047857);
        icon = Icons.satellite_alt_rounded;
        title = coverage.provider == SatelliteProvider.openAerialMap
            ? 'OpenAerialMap Imagery Available'
            : 'Esri World Imagery Available';
      case SatelliteCoverageStatus.noCoverage:
        bgColor = const Color(0xFFFFFBEB);
        borderColor = const Color(0xFFFCD34D);
        iconColor = const Color(0xFFB45309);
        icon = Icons.warning_amber_rounded;
        title = 'No Imagery Coverage';
      case SatelliteCoverageStatus.authRequired:
        bgColor = const Color(0xFFEFF6FF);
        borderColor = const Color(0xFF93C5FD);
        iconColor = const Color(0xFF1D4ED8);
        icon = Icons.vpn_key_outlined;
        title = 'ArcGIS API Key Required';
      case SatelliteCoverageStatus.serviceError:
      case SatelliteCoverageStatus.loading:
        bgColor = const Color(0xFFFEF2F2);
        borderColor = const Color(0xFFFCA5A5);
        iconColor = AppTheme.alertRed;
        icon = Icons.error_outline_rounded;
        title = 'Satellite Tile Service Unavailable';
    }

    final labelIssue = (_labelReport != null && !_labelReport!.available)
        ? '\n${_labelReport!.message}'
        : '';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${coverage.message}$labelIssue',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textDark,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (coverage.status == SatelliteCoverageStatus.serviceError ||
              coverage.status == SatelliteCoverageStatus.authRequired)
            TextButton(
              onPressed: () =>
                  _runProbesFor(_selectedPreset, zoomOverride: _probeZoom),
              child: const Text('Retry', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
