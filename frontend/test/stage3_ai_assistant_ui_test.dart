// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

import 'package:saferoute_app/screens/ai_assistant_screen.dart';
import 'package:saferoute_app/screens/home_screen.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/services/ai_assistant_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/services/offline_safety_assistant.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  testWidgets(
    'Home floating AI button opens AiAssistantScreen and MainNavigation preserves all 4 tabs',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/assistant/status')) {
          return http.Response(
            jsonEncode({
              'status': 'online_ready',
              'online_ai_configured': true,
              'provider': 'gemini',
              'model': 'gemini-2.5-flash',
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'status': 'healthy'}), 200);
      });
      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: HomeScreen(
              healthChecker: () async => {'success': true, 'data': {}},
              assistantService: service,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final fab = find.byKey(const ValueKey('home_ai_assistant_fab'));
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await tester.pumpAndSettle();

      expect(find.byType(AiAssistantScreen), findsOneWidget);
      expect(find.text('Safety Assistant'), findsOneWidget);
      expect(find.text('LIVE AI'), findsOneWidget);
      expect(find.text('How does my safety score work?'), findsOneWidget);
      expect(find.text('How do I use SOS?'), findsOneWidget);
      expect(find.text('How can I find nearby help?'), findsOneWidget);
      expect(find.text('Give me some safety tips.'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      // Verify all 4 bottom-navigation destinations remain intact in MainNavigation
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigation(),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('main_bottom_navigation')), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Map'), findsOneWidget);
      expect(find.text('SOS'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.byKey(const ValueKey('home_ai_assistant_fab')), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pump();
      expect(find.text('Trusted Emergency Contacts'), findsOneWidget);

      await tester.tap(find.text('SOS'));
      await tester.pump();
      expect(find.text('Emergency SOS Center'), findsOneWidget);
    },
  );

  testWidgets(
    'AiAssistantScreen sends suggested question, displays LIVE AI reply & retains session history',
    (WidgetTester tester) async {
      final completer = Completer<http.Response>();

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/assistant/status')) {
          return http.Response(
            jsonEncode({
              'status': 'online_ready',
              'online_ai_configured': true,
              'provider': 'gemini',
              'model': 'gemini-2.5-flash',
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/assistant/chat')) {
          return completer.future;
        }
        return http.Response('Not found', 404);
      });

      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AiAssistantScreen(assistantService: service),
        ),
      );
      await tester.pumpAndSettle();

      // Tap suggested question chip
      final chip0 = find.byKey(const ValueKey('ai_chip_0'));
      await tester.ensureVisible(chip0);
      await tester.tap(chip0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));

      // Typing indicator visible while awaiting response
      expect(find.byKey(const ValueKey('ai_typing_indicator')), findsOneWidget);

      completer.complete(
        http.Response(
          jsonEncode({
            'reply': 'Your route score combines lighting, reports, road type, help points, and data coverage.',
            'mode': 'online_ai',
            'online_ai_used': true,
          }),
          200,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ai_typing_indicator')), findsNothing);
      expect(find.text('How does my safety score work?'), findsWidgets);
      expect(
        find.text('Your route score combines lighting, reports, road type, help points, and data coverage.'),
        findsOneWidget,
      );
      expect(find.text('LIVE AI'), findsWidgets);

      // Re-mount screen with same session service and verify session history persists
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AiAssistantScreen(assistantService: service),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Your route score combines lighting, reports, road type, help points, and data coverage.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'AiAssistantScreen shows OFFLINE GUIDANCE — NOT LIVE AI when offline and supports clearing chat',
    (WidgetTester tester) async {
      final offlineClient = MockClient((request) async {
        throw const SocketException('Offline');
      });
      final service = AiAssistantService(
        client: offlineClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AiAssistantScreen(assistantService: service),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('OFFLINE GUIDANCE'), findsOneWidget);

      // Send a manual message via TextField + Send button
      await tester.enterText(
        find.byKey(const ValueKey('ai_chat_input')),
        'How do I use SOS?',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai_send_btn')));
      await tester.pumpAndSettle();

      expect(find.text(OfflineSafetyAssistant.offlineLabel), findsOneWidget);
      expect(
        find.textContaining('YOU must press Send inside your SMS app'),
        findsOneWidget,
      );

      // Clear chat button resets transcript cleanly
      await tester.tap(find.byKey(const ValueKey('ai_clear_chat_btn')));
      await tester.pumpAndSettle();

      expect(service.history, isEmpty);
      expect(find.text(OfflineSafetyAssistant.offlineLabel), findsNothing);
      expect(find.text('Conversation cleared for this session.'), findsOneWidget);
    },
  );

  testWidgets(
    'Nearby location toggle stays OFF by default and requires explicit consent dialog before reading GPS',
    (WidgetTester tester) async {
      int gpsCalls = 0;
      Map<String, dynamic>? sentPayload;

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/assistant/status')) {
          return http.Response(
            jsonEncode({
              'status': 'online_ready',
              'online_ai_configured': true,
            }),
            200,
          );
        }
        sentPayload = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'reply': 'Nearby OpenStreetMap stations are shown below.',
            'mode': 'online_ai',
            'online_ai_used': true,
            'nearby_help_included': true,
            'nearby_help_notice': 'Locations sourced from OpenStreetMap contributors.',
            'nearby_help_points': [
              {
                'osm_id': 'node/1',
                'name': 'Central Help Station',
                'category': 'Police Station',
                'latitude': 12.9718,
                'longitude': 77.5950,
                'distance_meters': 340.0,
                'location_text': 'MG Road',
              },
            ],
          }),
          200,
        );
      });

      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: AiAssistantScreen(
            assistantService: service,
            locationFetcher: () async {
              gpsCalls += 1;
              return LocationResult(
                success: true,
                position: const LatLng(12.9716, 77.5946),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // OFF by default, zero GPS calls
      final toggleFinder = find.byKey(const ValueKey('ai_nearby_location_toggle'));
      expect(tester.widget<Switch>(toggleFinder).value, isFalse);
      expect(gpsCalls, 0);

      // Tap toggle -> decline dialog -> still OFF and 0 GPS calls
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai_location_consent_dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ai_location_consent_cancel')));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggleFinder).value, isFalse);
      expect(gpsCalls, 0);

      // Tap toggle -> explicitly confirm -> reads location once & renders verified OSM card
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai_location_consent_allow')));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggleFinder).value, isTrue);
      expect(gpsCalls, 1);

      final chip2 = find.byKey(const ValueKey('ai_chip_2'));
      await tester.ensureVisible(chip2);
      await tester.pump();
      await tester.tap(chip2);
      await tester.pumpAndSettle();
      expect(sentPayload?['include_nearby_help'], isTrue);
      expect(sentPayload?['location_consent_confirmed'], isTrue);
      expect(find.text('Central Help Station'), findsOneWidget);
    },
  );
}
