// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:io' show ZLibCodec;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import 'package:saferoute_app/screens/satellite_poc_screen.dart';
import 'package:saferoute_app/services/satellite_poc_service.dart';

Uint8List _buildTestPng({required bool transparent}) {
  const width = 4;
  const height = 4;
  final raw = Uint8List(height * (1 + width * 4));
  if (!transparent) {
    // Set an opaque pixel in row 0, col 0.
    raw[1] = 120;
    raw[2] = 180;
    raw[3] = 200;
    raw[4] = 255;
  }
  final compressed = ZLibCodec().encode(raw);

  final bytes = BytesBuilder();
  // PNG signature
  bytes.add(const [137, 80, 78, 71, 13, 10, 26, 10]);

  void addChunk(String type, List<int> data) {
    final len = ByteData(4)..setUint32(0, data.length);
    bytes.add(len.buffer.asUint8List());
    bytes.add(type.codeUnits);
    bytes.add(data);
    bytes.add(const [0, 0, 0, 0]); // dummy CRC for parser test
  }

  final ihdr = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, 6); // RGBA
  addChunk('IHDR', ihdr.buffer.asUint8List());
  addChunk('IDAT', compressed);
  addChunk('IEND', const []);
  return bytes.takeBytes();
}

void main() {
  test('latLngToTile computes expected Chennai XYZ tile indices', () {
    final z12 = SatellitePocService.latLngToTile(13.0827, 80.2707, 12);
    expect(z12.x, 2961);
    expect(z12.y, 1897);

    final z16 = SatellitePocService.latLngToTile(13.0827, 80.2707, 16);
    expect(z16.x, 47380);
    expect(z16.y, 30365);
  });

  test('isBlankOrTransparentPng distinguishes transparent tiles from imagery',
      () {
    final blankPng = _buildTestPng(transparent: true);
    final imageryPng = _buildTestPng(transparent: false);

    expect(SatellitePocService.isBlankOrTransparentPng(blankPng), isTrue);
    expect(SatellitePocService.isBlankOrTransparentPng(imageryPng), isFalse);
  });

  test(
      'probeCoverage reports noCoverage when z16 returns 204 and z12 is transparent',
      () async {
    final blankPng = _buildTestPng(transparent: true);
    final client = MockClient((request) async {
      if (request.url.host == 'global.imagery.hotosm.org') {
        if (request.url.path.startsWith('/16/')) {
          return http.Response('', 204);
        }
        return http.Response.bytes(blankPng, 200);
      }
      if (request.url.host == 'api.openaerialmap.org') {
        return http.Response(
          jsonEncode({
            'meta': {'found': 0},
            'results': [],
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final report = await SatellitePocService.probeCoverage(
      latitude: 13.0827,
      longitude: 80.2707,
      client: client,
    );

    expect(report.status, SatelliteCoverageStatus.noCoverage);
    expect(report.primaryHttpStatus, 204);
    expect(report.overviewHttpStatus, 200);
    expect(report.overviewTileBlank, isTrue);
    expect(report.catalogCount, 0);
    expect(report.message, contains('HTTP 204'));
  });

  test('probeCoverage reports available imagery for populated OAM tile',
      () async {
    final imageryPng = _buildTestPng(transparent: false);
    final client = MockClient((request) async {
      return http.Response.bytes(imageryPng, 200);
    });

    final report = await SatellitePocService.probeCoverage(
      latitude: 12.8207,
      longitude: 77.4870,
      client: client,
    );

    expect(report.status, SatelliteCoverageStatus.available);
    expect(report.hasImagery, isTrue);
    expect(report.primaryHttpStatus, 200);
  });

  test('probeCoverage reports serviceError when OpenAerialMap returns HTTP 503',
      () async {
    final client = MockClient((_) async => http.Response('Unavailable', 503));

    final report = await SatellitePocService.probeCoverage(
      latitude: 13.0827,
      longitude: 80.2707,
      client: client,
    );

    expect(report.status, SatelliteCoverageStatus.serviceError);
    expect(report.message, contains('503'));
  });

  test('probeLabelSource parses OpenFreeMap planet TileJSON', () async {
    final client = MockClient((request) async {
      expect(
        request.url.toString(),
        SatellitePocService.openFreeMapPlanetTileJson,
      );
      return http.Response(
        jsonEncode({
          'tiles': [
            'https://tiles.openfreemap.org/planet/20261122_124456_pt/{z}/{x}/{y}.pbf',
          ],
        }),
        200,
      );
    });

    final report = await SatellitePocService.probeLabelSource(client: client);
    expect(report.available, isTrue);
  });

  test('buildMapLibreStyleJson creates 512px OAM raster + OpenFreeMap labels',
      () {
    final withLabels = jsonDecode(
      SatellitePocService.buildMapLibreStyleJson(
        showLabels: true,
        showRoadLines: true,
      ),
    ) as Map<String, dynamic>;

    final sources = withLabels['sources'] as Map<String, dynamic>;
    expect(sources.containsKey('oam-imagery'), isTrue);
    expect(sources['oam-imagery']['tileSize'], 512);
    expect(sources.containsKey('openmaptiles'), isTrue);
    expect(
      withLabels['glyphs'],
      SatellitePocService.openFreeMapGlyphsTemplate,
    );

    final layerIds = (withLabels['layers'] as List<dynamic>)
        .map((l) => (l as Map<String, dynamic>)['id'])
        .toList();
    expect(layerIds, contains('oam-satellite-layer'));
    expect(layerIds, contains('poc-road-lines'));
    expect(layerIds, contains('poc-highway-name-major'));
    expect(layerIds, contains('poc-place-labels'));

    final withoutLabels = jsonDecode(
      SatellitePocService.buildMapLibreStyleJson(showLabels: false),
    ) as Map<String, dynamic>;
    expect(
      (withoutLabels['sources'] as Map<String, dynamic>)
          .containsKey('openmaptiles'),
      isFalse,
    );
  });

  testWidgets(
      'SatellitePocScreen displays honest Chennai unavailability, switches preset, and shows attribution',
      (WidgetTester tester) async {
    String? latestStyle;

    await tester.pumpWidget(
      MaterialApp(
        home: SatellitePocScreen(
          initialProvider: SatelliteProvider.openAerialMap,
          coverageProbe: (preset) async {
            if (preset.id == 'chennai') {
              return const SatelliteCoverageReport(
                status: SatelliteCoverageStatus.noCoverage,
                latitude: 13.0827,
                longitude: 80.2707,
                primaryZoom: 15,
                overviewZoom: 12,
                catalogCount: 0,
                message:
                    'No OpenAerialMap satellite imagery covers (13.0827, 80.2707).',
              );
            }
            return const SatelliteCoverageReport(
              status: SatelliteCoverageStatus.available,
              latitude: 12.8207,
              longitude: 77.4870,
              primaryZoom: 16,
              overviewZoom: 12,
              primaryHttpStatus: 200,
              primaryBytes: 38352,
              message:
                  'OpenAerialMap imagery verified at zoom 16 (38352 bytes).',
            );
          },
          labelProbe: () async => const LabelSourceReport(
            available: true,
            httpStatus: 200,
            message: 'OpenFreeMap road & place vector labels active.',
          ),
          mapBuilder: ({
            required String styleString,
            required SatellitePocPreset initialPreset,
            required void Function(MapLibreMapController controller) onMapCreated,
            required VoidCallback onStyleLoaded,
          }) {
            latestStyle = styleString;
            return Container(
              key: const ValueKey('mock_maplibre_canvas'),
              color: const Color(0xFF0F172A),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('mock_maplibre_canvas')), findsOneWidget);
    expect(find.text('No Imagery Coverage'), findsOneWidget);
    expect(
      find.textContaining('OpenAerialMap / Open Imagery Network contributors'),
      findsOneWidget,
    );
    expect(
      find.textContaining('OpenFreeMap © OpenMapTiles'),
      findsOneWidget,
    );
    expect(latestStyle, contains('openmaptiles'));

    // Toggle labels off and verify style updates cleanly
    await tester.tap(find.text('Road & Place Labels'));
    await tester.pumpAndSettle();
    expect(latestStyle, isNot(contains('openmaptiles')));

    // Switch to Bengaluru verified OAM preset
    await tester.tap(find.text('Bengaluru South (OAM Sample)'));
    await tester.pumpAndSettle();
    expect(find.text('OpenAerialMap Imagery Available'), findsOneWidget);
  });

  test('esriTileUrlFor formats ArcGIS {z}/{y}/{x} order and optional token',
      () {
    final coord = SatellitePocService.latLngToTile(13.0827, 80.2707, 16);
    expect(
      SatellitePocService.esriTileUrlFor(coord, useLocationPlatform: false),
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/16/30365/47380',
    );
    expect(
      SatellitePocService.esriTileUrlFor(
        coord,
        useLocationPlatform: true,
        apiKey: 'demo_token_123',
      ),
      'https://ibasemaps-api.arcgis.com/arcgis/rest/services/World_Imagery/MapServer/tile/16/30365/47380?token=demo_token_123',
    );
  });

  test(
      'probeCoverage enforces auth on ArcGIS Location Platform without bypassing or falling back',
      () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'ibasemaps-api.arcgis.com');
      return http.Response(
        jsonEncode({
          'error': {
            'code': 499,
            'message': 'Token Required.',
            'details': [],
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final report = await SatellitePocService.probeCoverage(
      provider: SatelliteProvider.esriLocationPlatform,
      latitude: 13.0827,
      longitude: 80.2707,
      client: client,
    );

    expect(report.status, SatelliteCoverageStatus.authRequired);
    expect(report.provider, SatelliteProvider.esriLocationPlatform);
    expect(report.hasImagery, isFalse);
    expect(report.message, contains('499'));
    expect(report.message, contains('Token Required'));
  });

  test(
      'probeCoverage verifies Esri Chennai multi-zoom JPEG tiles and provider citation',
      () async {
    final fakeJpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
    final client = MockClient((request) async {
      if (request.url.host == 'ibasemaps-api.arcgis.com') {
        expect(request.url.queryParameters['token'], 'valid_key');
        expect(request.url.path, contains('/World_Imagery/MapServer/tile/'));
        return http.Response.bytes(fakeJpeg, 200);
      }
      if (request.url.host == 'services.arcgisonline.com') {
        return http.Response(
          jsonEncode({
            'features': [
              {
                'attributes': {
                  'NICE_NAME': 'Vivid Advanced',
                  'SRC_DESC': 'WV03',
                  'SRC_RES': 0.31,
                },
              },
            ],
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final report = await SatellitePocService.probeCoverage(
      provider: SatelliteProvider.esriLocationPlatform,
      latitude: 13.0827,
      longitude: 80.2707,
      primaryZoom: 16,
      overviewZoom: 12,
      arcGisApiKey: 'valid_key',
      client: client,
    );

    expect(report.status, SatelliteCoverageStatus.available);
    expect(report.hasImagery, isTrue);
    expect(report.imageryCitation, 'Vivid Advanced • WV03 • 0.31m');
    expect(report.message, contains('HTTP 200 JPEG'));
  });

  test(
      'probeCoverage for Esri Eval handles service failure honestly without OpenAerialMap fallback',
      () async {
    final requestedHosts = <String>[];
    final client = MockClient((request) async {
      requestedHosts.add(request.url.host);
      return http.Response('Service Unavailable', 503);
    });

    final report = await SatellitePocService.probeCoverage(
      provider: SatelliteProvider.esriWorldImageryEval,
      latitude: 13.0827,
      longitude: 80.2707,
      client: client,
    );

    expect(report.status, SatelliteCoverageStatus.serviceError);
    expect(report.hasImagery, isFalse);
    expect(requestedHosts, isNot(contains('global.imagery.hotosm.org')));
  });

  test('buildMapLibreStyleJson configures Esri sources and avoids unauthenticated tiles',
      () {
    final evalStyle = jsonDecode(
      SatellitePocService.buildMapLibreStyleJson(
        provider: SatelliteProvider.esriWorldImageryEval,
        showLabels: true,
      ),
    ) as Map<String, dynamic>;
    final evalSources = evalStyle['sources'] as Map<String, dynamic>;
    expect(evalSources['esri-world-imagery']['tileSize'], 256);
    expect(
      evalSources['esri-world-imagery']['tiles'][0],
      SatellitePocService.esriOnlineTileTemplate,
    );
    expect(evalSources.containsKey('openmaptiles'), isTrue);

    final unauthPlatformStyle = jsonDecode(
      SatellitePocService.buildMapLibreStyleJson(
        provider: SatelliteProvider.esriLocationPlatform,
        arcGisApiKey: '',
        showLabels: true,
      ),
    ) as Map<String, dynamic>;
    final unauthSources = unauthPlatformStyle['sources'] as Map<String, dynamic>;
    expect(unauthSources.containsKey('esri-location-platform'), isFalse);

    final authPlatformStyle = jsonDecode(
      SatellitePocService.buildMapLibreStyleJson(
        provider: SatelliteProvider.esriLocationPlatform,
        arcGisApiKey: 'my_key',
        showLabels: true,
      ),
    ) as Map<String, dynamic>;
    final authSources = authPlatformStyle['sources'] as Map<String, dynamic>;
    expect(
      authSources['esri-location-platform']['tiles'][0],
      contains('?token=my_key'),
    );
  });

  testWidgets(
      'SatellitePocScreen renders Esri Chennai imagery + citation, labels, and Location Platform auth prompt',
      (WidgetTester tester) async {
    String? latestStyle;

    await tester.pumpWidget(
      MaterialApp(
        home: SatellitePocScreen(
          initialProvider: SatelliteProvider.esriWorldImageryEval,
          providerCoverageProbe: (provider, preset, zoom, apiKey) async {
            if (provider == SatelliteProvider.esriLocationPlatform &&
                (apiKey == null || apiKey.isEmpty)) {
              return SatelliteCoverageReport(
                status: SatelliteCoverageStatus.authRequired,
                provider: provider,
                latitude: preset.latitude,
                longitude: preset.longitude,
                primaryZoom: zoom,
                overviewZoom: 12,
                primaryHttpStatus: 200,
                message: 'ArcGIS Location Platform error 499: Token Required.',
              );
            }
            return SatelliteCoverageReport(
              status: SatelliteCoverageStatus.available,
              provider: provider,
              latitude: preset.latitude,
              longitude: preset.longitude,
              primaryZoom: zoom,
              overviewZoom: 12,
              primaryHttpStatus: 200,
              primaryBytes: 22822,
              imageryCitation: 'Vivid Advanced • WV03 • 0.31m',
              message: 'Esri JPEG imagery verified at zoom $zoom.',
            );
          },
          labelProbe: () async => const LabelSourceReport(
            available: true,
            httpStatus: 200,
            message: 'OpenFreeMap road & place vector labels active.',
          ),
          mapBuilder: ({
            required String styleString,
            required SatellitePocPreset initialPreset,
            required void Function(MapLibreMapController controller) onMapCreated,
            required VoidCallback onStyleLoaded,
          }) {
            latestStyle = styleString;
            return Container(
              key: const ValueKey('mock_maplibre_canvas'),
              color: const Color(0xFF0F172A),
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Esri World Imagery Available'), findsOneWidget);
    expect(find.textContaining('Powered by Esri'), findsOneWidget);
    expect(find.textContaining('Vivid Advanced • WV03 • 0.31m'), findsOneWidget);
    expect(latestStyle, contains('esri-world-imagery'));
    expect(latestStyle, contains('openmaptiles'));

    // Switch to Esri Location Platform without key -> honest auth required prompt
    final platformChip = find.text('Esri Location Platform (API Key)');
    await tester.ensureVisible(platformChip);
    await tester.tap(platformChip);
    await tester.pumpAndSettle();
    expect(find.text('ArcGIS API Key Required'), findsOneWidget);
    expect(latestStyle, isNot(contains('esri-location-platform')));
  });
}
