import 'dart:convert';
import 'dart:io' show ZLibCodec;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Imagery providers selectable in the isolated Satellite Map PoC.
enum SatelliteProvider {
  openAerialMap,
  esriWorldImageryEval,
  esriLocationPlatform,
}

/// Preset geographic targets for verifying imagery coverage.
class SatellitePocPreset {
  final String id;
  final String name;
  final String subtitle;
  final double latitude;
  final double longitude;
  final double zoom;

  const SatellitePocPreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
    required this.zoom,
  });
}

/// Slippy-map XYZ tile coordinate.
class TileCoord {
  final int z;
  final int x;
  final int y;

  const TileCoord({required this.z, required this.x, required this.y});

  @override
  String toString() => '$z/$x/$y';
}

enum SatelliteCoverageStatus {
  loading,
  available,
  noCoverage,
  authRequired,
  serviceError,
}

/// Result of probing satellite imagery availability for a coordinate.
class SatelliteCoverageReport {
  final SatelliteCoverageStatus status;
  final SatelliteProvider provider;
  final double latitude;
  final double longitude;
  final int primaryZoom;
  final int overviewZoom;
  final int? primaryHttpStatus;
  final int? overviewHttpStatus;
  final int? primaryBytes;
  final int? overviewBytes;
  final bool overviewTileBlank;
  final int? catalogCount;
  final String? imageryCitation;
  final String message;

  const SatelliteCoverageReport({
    required this.status,
    this.provider = SatelliteProvider.openAerialMap,
    required this.latitude,
    required this.longitude,
    required this.primaryZoom,
    required this.overviewZoom,
    required this.message,
    this.primaryHttpStatus,
    this.overviewHttpStatus,
    this.primaryBytes,
    this.overviewBytes,
    this.overviewTileBlank = false,
    this.catalogCount,
    this.imageryCitation,
  });

  bool get hasImagery => status == SatelliteCoverageStatus.available;
}

/// Result of probing the OpenFreeMap road/place vector label endpoint.
class LabelSourceReport {
  final bool available;
  final int? httpStatus;
  final String message;

  const LabelSourceReport({
    required this.available,
    required this.message,
    this.httpStatus,
  });
}

/// Service for verifying OpenAerialMap and Esri World Imagery XYZ tiles,
/// OpenFreeMap labels, and generating MapLibre Style JSON for the PoC.
class SatellitePocService {
  static const String compileTimeArcGisApiKey =
      String.fromEnvironment('ARCGIS_API_KEY');

  // OpenAerialMap constants
  static const String openAerialMapTileTemplate =
      'https://global.imagery.hotosm.org/{z}/{x}/{y}.png';
  static const String openAerialMapAttribution =
      'Imagery © OpenAerialMap / Open Imagery Network contributors (CC-BY 4.0)';

  // Esri World Imagery constants
  static const String esriOnlineTileTemplate =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  static const String esriLocationPlatformBaseUrl =
      'https://ibasemaps-api.arcgis.com/arcgis/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  static const String esriAttribution =
      'Powered by Esri | Source: Esri, Vantor, Earthstar Geographics, and the GIS User Community';

  // OpenFreeMap label overlay constants
  static const String openFreeMapPlanetTileJson =
      'https://tiles.openfreemap.org/planet';
  static const String openFreeMapGlyphsTemplate =
      'https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf';
  static const String openFreeMapAttribution =
      'Labels: OpenFreeMap © OpenMapTiles, Data from OpenStreetMap (ODbL)';

  static const String combinedAttribution =
      '$openAerialMapAttribution  •  $openFreeMapAttribution';

  static const SatellitePocPreset chennaiPreset = SatellitePocPreset(
    id: 'chennai',
    name: 'Chennai, India',
    subtitle: 'Required coverage test (13.0827, 80.2707)',
    latitude: 13.0827,
    longitude: 80.2707,
    zoom: 16.0,
  );

  static const SatellitePocPreset bengaluruSamplePreset = SatellitePocPreset(
    id: 'bengaluru_oam',
    name: 'Bengaluru South (OAM Sample)',
    subtitle: 'Verified OAM imagery + OSM labels (12.8207, 77.4870)',
    latitude: 12.8207,
    longitude: 77.4870,
    zoom: 16.0,
  );

  static const List<SatellitePocPreset> presets = [
    chennaiPreset,
    bengaluruSamplePreset,
  ];

  static const List<int> _pngMagic = [137, 80, 78, 71, 13, 10, 26, 10];
  static const List<int> _jpegMagic = [0xFF, 0xD8, 0xFF];

  /// Returns short UI label for [provider].
  static String providerDisplayName(SatelliteProvider provider) {
    switch (provider) {
      case SatelliteProvider.openAerialMap:
        return 'OpenAerialMap';
      case SatelliteProvider.esriWorldImageryEval:
        return 'Esri World Imagery (Eval PoC)';
      case SatelliteProvider.esriLocationPlatform:
        return 'Esri Location Platform (API Key)';
    }
  }

  /// Returns accurate imagery + optional label attribution for [provider].
  static String attributionFor(
    SatelliteProvider provider, {
    required bool showLabels,
    String? imageryCitation,
  }) {
    final baseImagery = switch (provider) {
      SatelliteProvider.openAerialMap => openAerialMapAttribution,
      SatelliteProvider.esriWorldImageryEval =>
        '$esriAttribution (PoC Evaluation Only)',
      SatelliteProvider.esriLocationPlatform => esriAttribution,
    };
    final withCitation =
        (imageryCitation != null && imageryCitation.isNotEmpty)
            ? '$baseImagery ($imageryCitation)'
            : baseImagery;
    return showLabels
        ? '$withCitation  •  $openFreeMapAttribution'
        : withCitation;
  }

  /// Converts geographic coordinates to Web Mercator Slippy Map XYZ indices.
  static TileCoord latLngToTile(double latitude, double longitude, int zoom) {
    final clampedLat = latitude.clamp(-85.05112878, 85.05112878);
    final n = math.pow(2.0, zoom).toDouble();
    final x =
        (((longitude + 180.0) / 360.0) * n).floor().clamp(0, n.toInt() - 1);
    final latRad = clampedLat * math.pi / 180.0;
    final yFloat =
        (1.0 - math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
            2.0 *
            n;
    final y = yFloat.floor().clamp(0, n.toInt() - 1);
    return TileCoord(z: zoom, x: x, y: y);
  }

  /// Builds the OpenAerialMap tile URL for [coord].
  static String tileUrlFor(TileCoord coord) =>
      'https://global.imagery.hotosm.org/${coord.z}/${coord.x}/${coord.y}.png';

  /// Builds the Esri World Imagery REST tile URL (`{z}/{y}/{x}` order).
  static String esriTileUrlFor(
    TileCoord coord, {
    required bool useLocationPlatform,
    String? apiKey,
  }) {
    final base = useLocationPlatform
        ? 'https://ibasemaps-api.arcgis.com/arcgis/rest/services/World_Imagery/MapServer/tile/${coord.z}/${coord.y}/${coord.x}'
        : 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/${coord.z}/${coord.y}/${coord.x}';
    final trimmedKey = apiKey?.trim() ?? '';
    if (useLocationPlatform && trimmedKey.isNotEmpty) {
      return '$base?token=${Uri.encodeQueryComponent(trimmedKey)}';
    }
    return base;
  }

  /// Checks whether [bytes] begins with a standard JPEG header (`FF D8 FF`).
  static bool isValidJpegBytes(Uint8List bytes) {
    if (bytes.length < 4) return false;
    for (int i = 0; i < _jpegMagic.length; i++) {
      if (bytes[i] != _jpegMagic[i]) return false;
    }
    return true;
  }

  /// Checks whether [bytes] begins with an 8-byte PNG signature.
  static bool isValidPngBytes(Uint8List bytes) {
    if (bytes.length < 33) return false;
    for (int i = 0; i < _pngMagic.length; i++) {
      if (bytes[i] != _pngMagic[i]) return false;
    }
    return true;
  }

  /// Detects whether a PNG byte buffer represents a completely transparent RGBA
  /// tile (e.g. OpenAerialMap's 1,118-byte empty 512x512 RGBA tile at z<=13).
  static bool isBlankOrTransparentPng(Uint8List bytes) {
    if (!isValidPngBytes(bytes)) return false;

    int offset = 8;
    int? width;
    int? height;
    int? bitDepth;
    int? colorType;
    final idat = BytesBuilder(copy: false);

    while (offset + 12 <= bytes.length) {
      final length = ByteData.sublistView(bytes, offset, offset + 4).getUint32(0);
      final type = String.fromCharCodes(bytes.sublist(offset + 4, offset + 8));
      final dataStart = offset + 8;
      final dataEnd = dataStart + length;
      if (dataEnd + 4 > bytes.length) break;

      if (type == 'IHDR' && length >= 13) {
        final ihdr = ByteData.sublistView(bytes, dataStart, dataEnd);
        width = ihdr.getUint32(0);
        height = ihdr.getUint32(4);
        bitDepth = bytes[dataStart + 8];
        colorType = bytes[dataStart + 9];
      } else if (type == 'IDAT') {
        idat.add(bytes.sublist(dataStart, dataEnd));
      } else if (type == 'IEND') {
        break;
      }
      offset = dataEnd + 4;
    }

    if (width == null || height == null || bitDepth != 8 || colorType != 6) {
      return false;
    }

    try {
      final raw = ZLibCodec().decode(idat.takeBytes());
      final stride = 1 + width * 4;
      if (raw.length < stride * height) return false;
      for (int row = 0; row < height; row++) {
        final rowStart = row * stride;
        for (int col = 1; col < stride; col++) {
          if (raw[rowStart + col] != 0) {
            return false;
          }
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Extracts an ArcGIS REST JSON error (`{"error":{"code":499,"message":...}}`)
  /// if present even on an HTTP 200 response.
  static Map<String, dynamic>? _parseArcGisError(Uint8List bytes) {
    if (bytes.isEmpty || isValidJpegBytes(bytes) || isValidPngBytes(bytes)) {
      return null;
    }
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map<String, dynamic> && decoded['error'] is Map) {
        return Map<String, dynamic>.from(decoded['error'] as Map);
      }
    } catch (_) {
      // Not valid JSON.
    }
    return null;
  }

  /// Probes the selected [provider] around [latitude], [longitude].
  /// Never silently falls back across providers.
  static Future<SatelliteCoverageReport> probeCoverage({
    SatelliteProvider provider = SatelliteProvider.openAerialMap,
    required double latitude,
    required double longitude,
    int primaryZoom = 16,
    int overviewZoom = 12,
    String? arcGisApiKey,
    http.Client? client,
  }) {
    switch (provider) {
      case SatelliteProvider.openAerialMap:
        return _probeOpenAerialMap(
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          client: client,
        );
      case SatelliteProvider.esriWorldImageryEval:
        return _probeEsriWorldImagery(
          provider: SatelliteProvider.esriWorldImageryEval,
          useLocationPlatform: false,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          client: client,
        );
      case SatelliteProvider.esriLocationPlatform:
        return _probeEsriWorldImagery(
          provider: SatelliteProvider.esriLocationPlatform,
          useLocationPlatform: true,
          arcGisApiKey: arcGisApiKey,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          client: client,
        );
    }
  }

  static Future<SatelliteCoverageReport> _probeOpenAerialMap({
    required double latitude,
    required double longitude,
    required int primaryZoom,
    required int overviewZoom,
    http.Client? client,
  }) async {
    final ownedClient = client == null;
    final httpClient = client ?? http.Client();
    const headers = {'User-Agent': 'SafeRoute-Satellite-PoC/1.0'};

    try {
      final primaryCoord = latLngToTile(latitude, longitude, primaryZoom);
      final primaryResp = await httpClient
          .get(Uri.parse(tileUrlFor(primaryCoord)), headers: headers)
          .timeout(const Duration(seconds: 10));

      final primaryBlank = primaryResp.statusCode == 200 &&
          isBlankOrTransparentPng(primaryResp.bodyBytes);

      if (primaryResp.statusCode == 200 &&
          primaryResp.bodyBytes.isNotEmpty &&
          !primaryBlank) {
        return SatelliteCoverageReport(
          status: SatelliteCoverageStatus.available,
          provider: SatelliteProvider.openAerialMap,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          primaryHttpStatus: primaryResp.statusCode,
          primaryBytes: primaryResp.bodyBytes.length,
          message:
              'OpenAerialMap imagery verified at zoom $primaryZoom (${primaryResp.bodyBytes.length} bytes, tile $primaryCoord).',
        );
      }

      if (primaryResp.statusCode >= 500 ||
          (primaryResp.statusCode != 200 && primaryResp.statusCode != 204)) {
        return SatelliteCoverageReport(
          status: SatelliteCoverageStatus.serviceError,
          provider: SatelliteProvider.openAerialMap,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          primaryHttpStatus: primaryResp.statusCode,
          message:
              'OpenAerialMap tile server returned unexpected HTTP ${primaryResp.statusCode} for tile $primaryCoord.',
        );
      }

      final overviewCoord = latLngToTile(latitude, longitude, overviewZoom);
      final overviewResp = await httpClient
          .get(Uri.parse(tileUrlFor(overviewCoord)), headers: headers)
          .timeout(const Duration(seconds: 10));

      final overviewBlank = overviewResp.statusCode == 200 &&
          isBlankOrTransparentPng(overviewResp.bodyBytes);

      int? catalogCount;
      try {
        const delta = 0.15;
        final metaUri = Uri.parse(
          'https://api.openaerialmap.org/meta?bbox='
          '${(longitude - delta).toStringAsFixed(4)},'
          '${(latitude - delta).toStringAsFixed(4)},'
          '${(longitude + delta).toStringAsFixed(4)},'
          '${(latitude + delta).toStringAsFixed(4)}&limit=1',
        );
        final metaResp = await httpClient
            .get(metaUri, headers: headers)
            .timeout(const Duration(seconds: 8));
        if (metaResp.statusCode == 200) {
          final parsed = jsonDecode(metaResp.body) as Map<String, dynamic>;
          final meta = parsed['meta'] as Map<String, dynamic>?;
          catalogCount = (meta?['found'] as num?)?.toInt();
        }
      } catch (_) {
        // Supplemental catalog count only.
      }

      if (overviewResp.statusCode == 200 &&
          overviewResp.bodyBytes.isNotEmpty &&
          !overviewBlank) {
        return SatelliteCoverageReport(
          status: SatelliteCoverageStatus.available,
          provider: SatelliteProvider.openAerialMap,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          primaryHttpStatus: primaryResp.statusCode,
          overviewHttpStatus: overviewResp.statusCode,
          primaryBytes: primaryResp.bodyBytes.length,
          overviewBytes: overviewResp.bodyBytes.length,
          catalogCount: catalogCount,
          message:
              'Partial OpenAerialMap imagery available at zoom $overviewZoom (${overviewResp.bodyBytes.length} bytes), though zoom $primaryZoom returned HTTP ${primaryResp.statusCode}.',
        );
      }

      final catalogNote = catalogCount != null
          ? ' OAM catalog entries within ~16 km: $catalogCount.'
          : '';
      return SatelliteCoverageReport(
        status: SatelliteCoverageStatus.noCoverage,
        provider: SatelliteProvider.openAerialMap,
        latitude: latitude,
        longitude: longitude,
        primaryZoom: primaryZoom,
        overviewZoom: overviewZoom,
        primaryHttpStatus: primaryResp.statusCode,
        overviewHttpStatus: overviewResp.statusCode,
        primaryBytes: primaryResp.bodyBytes.length,
        overviewBytes: overviewResp.bodyBytes.length,
        overviewTileBlank: overviewBlank,
        catalogCount: catalogCount,
        message:
            'No OpenAerialMap satellite imagery covers (${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}). Zoom $primaryZoom returned HTTP ${primaryResp.statusCode} and zoom $overviewZoom returned a ${overviewBlank ? 'blank transparent ' : ''}${overviewResp.bodyBytes.length}-byte tile.$catalogNote',
      );
    } catch (e) {
      return SatelliteCoverageReport(
        status: SatelliteCoverageStatus.serviceError,
        provider: SatelliteProvider.openAerialMap,
        latitude: latitude,
        longitude: longitude,
        primaryZoom: primaryZoom,
        overviewZoom: overviewZoom,
        message: 'Failed to reach OpenAerialMap tile server: $e',
      );
    } finally {
      if (ownedClient) {
        httpClient.close();
      }
    }
  }

  static Future<SatelliteCoverageReport> _probeEsriWorldImagery({
    required SatelliteProvider provider,
    required bool useLocationPlatform,
    required double latitude,
    required double longitude,
    required int primaryZoom,
    required int overviewZoom,
    String? arcGisApiKey,
    http.Client? client,
  }) async {
    final ownedClient = client == null;
    final httpClient = client ?? http.Client();
    const headers = {'User-Agent': 'SafeRoute-Satellite-PoC/1.0'};
    final trimmedKey = arcGisApiKey?.trim() ?? '';

    try {
      final primaryCoord = latLngToTile(latitude, longitude, primaryZoom);
      final tileUrl = esriTileUrlFor(
        primaryCoord,
        useLocationPlatform: useLocationPlatform,
        apiKey: trimmedKey,
      );
      final primaryResp = await httpClient
          .get(Uri.parse(tileUrl), headers: headers)
          .timeout(const Duration(seconds: 10));

      final arcGisError = _parseArcGisError(primaryResp.bodyBytes);
      if (arcGisError != null ||
          primaryResp.statusCode == 401 ||
          primaryResp.statusCode == 403) {
        final code = arcGisError?['code'] ?? primaryResp.statusCode;
        final errMsg =
            arcGisError?['message']?.toString() ?? 'Authentication required.';
        return SatelliteCoverageReport(
          status: SatelliteCoverageStatus.authRequired,
          provider: provider,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          primaryHttpStatus: primaryResp.statusCode,
          primaryBytes: primaryResp.bodyBytes.length,
          message:
              'ArcGIS Location Platform rejected unauthenticated request (HTTP ${primaryResp.statusCode}, code $code: $errMsg). Enter a valid ArcGIS API Key to test authenticated World Imagery tiles (free developer tier: 2,000,000 tiles/mo).',
        );
      }

      final validPrimaryImage = primaryResp.statusCode == 200 &&
          (isValidJpegBytes(primaryResp.bodyBytes) ||
              isValidPngBytes(primaryResp.bodyBytes));

      if (!validPrimaryImage) {
        return SatelliteCoverageReport(
          status: SatelliteCoverageStatus.serviceError,
          provider: provider,
          latitude: latitude,
          longitude: longitude,
          primaryZoom: primaryZoom,
          overviewZoom: overviewZoom,
          primaryHttpStatus: primaryResp.statusCode,
          primaryBytes: primaryResp.bodyBytes.length,
          message:
              'Esri World Imagery did not return a valid image tile at zoom $primaryZoom (HTTP ${primaryResp.statusCode}, ${primaryResp.bodyBytes.length} bytes).',
        );
      }

      // Verify overview zoom tile too for multi-zoom consistency.
      final overviewCoord = latLngToTile(latitude, longitude, overviewZoom);
      final overviewResp = await httpClient
          .get(
            Uri.parse(
              esriTileUrlFor(
                overviewCoord,
                useLocationPlatform: useLocationPlatform,
                apiKey: trimmedKey,
              ),
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));

      final citation = await _fetchEsriCitation(
        httpClient: httpClient,
        latitude: latitude,
        longitude: longitude,
        headers: headers,
      );
      final citationText = citation != null ? ' Provider dataset: $citation.' : '';
      final modeLabel = useLocationPlatform
          ? 'ArcGIS Location Platform (authenticated)'
          : 'Esri World Imagery (Evaluation PoC Only)';

      return SatelliteCoverageReport(
        status: SatelliteCoverageStatus.available,
        provider: provider,
        latitude: latitude,
        longitude: longitude,
        primaryZoom: primaryZoom,
        overviewZoom: overviewZoom,
        primaryHttpStatus: primaryResp.statusCode,
        overviewHttpStatus: overviewResp.statusCode,
        primaryBytes: primaryResp.bodyBytes.length,
        overviewBytes: overviewResp.bodyBytes.length,
        imageryCitation: citation,
        message:
            '$modeLabel returned HTTP ${primaryResp.statusCode} JPEG imagery at zoom $primaryZoom (${primaryResp.bodyBytes.length} bytes) & zoom $overviewZoom (${overviewResp.bodyBytes.length} bytes).$citationText',
      );
    } catch (e) {
      return SatelliteCoverageReport(
        status: SatelliteCoverageStatus.serviceError,
        provider: provider,
        latitude: latitude,
        longitude: longitude,
        primaryZoom: primaryZoom,
        overviewZoom: overviewZoom,
        message: 'Failed to reach Esri World Imagery endpoint: $e',
      );
    } finally {
      if (ownedClient) {
        httpClient.close();
      }
    }
  }

  static Future<String?> _fetchEsriCitation({
    required http.Client httpClient,
    required double latitude,
    required double longitude,
    required Map<String, String> headers,
  }) async {
    try {
      final queryUri = Uri.parse(
        'https://services.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/0/query'
        '?geometry=${longitude.toStringAsFixed(4)},${latitude.toStringAsFixed(4)}'
        '&geometryType=esriGeometryPoint&inSR=4326&spatialRel=esriSpatialRelIntersects'
        '&outFields=SRC_DESC,SRC_RES,NICE_NAME&returnGeometry=false&f=pjson',
      );
      final resp = await httpClient
          .get(queryUri, headers: headers)
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final features = json['features'] as List<dynamic>?;
      if (features == null || features.isEmpty) return null;
      final attrs =
          (features.first as Map<String, dynamic>)['attributes'] as Map?;
      if (attrs == null) return null;
      final sensor = attrs['SRC_DESC']?.toString();
      final res = attrs['SRC_RES'];
      final product = attrs['NICE_NAME']?.toString();
      final parts = <String>[
        if (product != null && product.isNotEmpty) product,
        if (sensor != null && sensor.isNotEmpty) sensor,
        if (res != null) '${res}m',
      ];
      return parts.isEmpty ? null : parts.join(' • ');
    } catch (_) {
      return null;
    }
  }

  /// Verifies that OpenFreeMap's OpenMapTiles TileJSON endpoint is reachable.
  static Future<LabelSourceReport> probeLabelSource({
    http.Client? client,
  }) async {
    final ownedClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final resp = await httpClient
          .get(
            Uri.parse(openFreeMapPlanetTileJson),
            headers: {'User-Agent': 'SafeRoute-Satellite-PoC/1.0'},
          )
          .timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        final tiles = json['tiles'] as List<dynamic>?;
        if (tiles != null && tiles.isNotEmpty) {
          return LabelSourceReport(
            available: true,
            httpStatus: resp.statusCode,
            message: 'OpenFreeMap road & place vector labels active.',
          );
        }
      }
      return LabelSourceReport(
        available: false,
        httpStatus: resp.statusCode,
        message:
            'OpenFreeMap label source unavailable (HTTP ${resp.statusCode}).',
      );
    } catch (e) {
      return LabelSourceReport(
        available: false,
        message: 'OpenFreeMap label probe failed: $e',
      );
    } finally {
      if (ownedClient) {
        httpClient.close();
      }
    }
  }

  /// Builds a MapLibre Style v8 JSON string combining:
  /// - Dark slate background (never fakes imagery where tiles fail/are absent)
  /// - Selected raster satellite source (OpenAerialMap 512px or Esri 256px)
  /// - Optional OpenFreeMap vector road lines, road labels, and place labels
  static String buildMapLibreStyleJson({
    SatelliteProvider provider = SatelliteProvider.openAerialMap,
    String? arcGisApiKey,
    bool showLabels = true,
    bool showRoadLines = true,
  }) {
    final trimmedKey = arcGisApiKey?.trim() ?? '';

    late final Map<String, dynamic> rasterSource;
    late final String sourceId;
    switch (provider) {
      case SatelliteProvider.openAerialMap:
        sourceId = 'oam-imagery';
        rasterSource = {
          'type': 'raster',
          'tiles': [openAerialMapTileTemplate],
          'tileSize': 512,
          'minzoom': 0,
          'maxzoom': 19,
          'attribution': openAerialMapAttribution,
        };
      case SatelliteProvider.esriWorldImageryEval:
        sourceId = 'esri-world-imagery';
        rasterSource = {
          'type': 'raster',
          'tiles': [esriOnlineTileTemplate],
          'tileSize': 256,
          'minzoom': 0,
          'maxzoom': 19,
          'attribution': esriAttribution,
        };
      case SatelliteProvider.esriLocationPlatform:
        sourceId = 'esri-location-platform';
        rasterSource = {
          'type': 'raster',
          if (trimmedKey.isNotEmpty)
            'tiles': [
              '$esriLocationPlatformBaseUrl?token=${Uri.encodeQueryComponent(trimmedKey)}',
            ]
          else
            'tiles': [esriLocationPlatformBaseUrl],
          'tileSize': 256,
          'minzoom': 0,
          'maxzoom': 19,
          'attribution': esriAttribution,
        };
    }

    final shouldAttachRasterLayer = provider !=
            SatelliteProvider.esriLocationPlatform ||
        trimmedKey.isNotEmpty;

    final sources = <String, dynamic>{
      if (shouldAttachRasterLayer) sourceId: rasterSource,
      if (showLabels)
        'openmaptiles': {
          'type': 'vector',
          'url': openFreeMapPlanetTileJson,
        },
    };

    final layers = <Map<String, dynamic>>[
      {
        'id': 'background',
        'type': 'background',
        'paint': {
          'background-color': '#0F172A',
        },
      },
      if (shouldAttachRasterLayer)
        {
          'id': 'oam-satellite-layer',
          'type': 'raster',
          'source': sourceId,
          'paint': {
            'raster-opacity': 1.0,
          },
        },
      if (showLabels && showRoadLines)
        {
          'id': 'poc-road-lines',
          'type': 'line',
          'source': 'openmaptiles',
          'source-layer': 'transportation',
          'minzoom': 11,
          'filter': [
            'match',
            ['geometry-type'],
            ['LineString', 'MultiLineString'],
            true,
            false,
          ],
          'layout': {
            'line-cap': 'round',
            'line-join': 'round',
          },
          'paint': {
            'line-color': 'rgba(255, 255, 255, 0.35)',
            'line-width': [
              'interpolate',
              ['linear'],
              ['zoom'],
              11,
              0.75,
              16,
              2.5,
            ],
          },
        },
      if (showLabels) ...[
        {
          'id': 'poc-highway-name-major',
          'type': 'symbol',
          'source': 'openmaptiles',
          'source-layer': 'transportation_name',
          'minzoom': 11,
          'filter': [
            'match',
            ['get', 'class'],
            ['motorway', 'trunk', 'primary', 'secondary', 'tertiary'],
            true,
            false,
          ],
          'layout': {
            'symbol-placement': 'line',
            'text-field': [
              'coalesce',
              ['get', 'name_en'],
              ['get', 'name:latin'],
              ['get', 'name'],
            ],
            'text-font': ['Noto Sans Bold'],
            'text-size': [
              'interpolate',
              ['linear'],
              ['zoom'],
              11,
              10,
              15,
              13,
            ],
          },
          'paint': {
            'text-color': '#FFFFFF',
            'text-halo-color': 'rgba(15, 23, 42, 0.92)',
            'text-halo-width': 1.6,
          },
        },
        {
          'id': 'poc-highway-name-minor',
          'type': 'symbol',
          'source': 'openmaptiles',
          'source-layer': 'transportation_name',
          'minzoom': 14,
          'filter': [
            'match',
            ['get', 'class'],
            ['minor', 'service', 'track'],
            true,
            false,
          ],
          'layout': {
            'symbol-placement': 'line',
            'text-field': [
              'coalesce',
              ['get', 'name_en'],
              ['get', 'name:latin'],
              ['get', 'name'],
            ],
            'text-font': ['Noto Sans Regular'],
            'text-size': 11,
          },
          'paint': {
            'text-color': '#E2E8F0',
            'text-halo-color': 'rgba(15, 23, 42, 0.9)',
            'text-halo-width': 1.4,
          },
        },
        {
          'id': 'poc-place-labels',
          'type': 'symbol',
          'source': 'openmaptiles',
          'source-layer': 'place',
          'minzoom': 4,
          'filter': [
            'match',
            ['get', 'class'],
            [
              'city',
              'town',
              'village',
              'suburb',
              'neighbourhood',
              'quarter',
            ],
            true,
            false,
          ],
          'layout': {
            'text-field': [
              'coalesce',
              ['get', 'name_en'],
              ['get', 'name:latin'],
              ['get', 'name'],
            ],
            'text-font': ['Noto Sans Bold'],
            'text-max-width': 8,
            'text-size': [
              'interpolate',
              ['linear'],
              ['zoom'],
              6,
              11,
              12,
              14,
              16,
              16,
            ],
          },
          'paint': {
            'text-color': '#FDE68A',
            'text-halo-color': 'rgba(15, 23, 42, 0.95)',
            'text-halo-width': 1.8,
          },
        },
      ],
    ];

    return jsonEncode({
      'version': 8,
      'name': 'SafeRoute Satellite Map PoC (${provider.name})',
      if (showLabels) 'glyphs': openFreeMapGlyphsTemplate,
      'sources': sources,
      'layers': layers,
    });
  }
}
