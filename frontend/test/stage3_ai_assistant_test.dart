import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saferoute_app/models/user_guide_topic.dart';
import 'package:saferoute_app/services/ai_assistant_service.dart';
import 'package:saferoute_app/services/offline_safety_assistant.dart';

void main() {
  group('OfflineSafetyAssistant knowledge & safety checks', () {
    test('labels every fallback reply as OFFLINE GUIDANCE — NOT LIVE AI', () {
      final reply = OfflineSafetyAssistant.respond(
        'How should I walk safely at night?',
        fallbackReason: 'network_unavailable',
      );
      expect(reply.label, OfflineSafetyAssistant.offlineLabel);
      expect(reply.reply, contains('OFFLINE GUIDANCE — NOT LIVE AI'));
      expect(reply.matchedTopicId, 'womens_safety_tips');
      expect(reply.reply, contains('never guarantee personal safety'));
    });

    test('covers all 5 safety scoring factors and exact weights', () {
      final reply = OfflineSafetyAssistant.respond(
        'Explain route safety score factors and weights',
      );
      expect(reply.matchedTopicId, 'safety_scores');
      expect(reply.reply, contains('Street Lighting & Visibility — 25%'));
      expect(reply.reply, contains('Community Safety Reports — 25%'));
      expect(reply.reply, contains('Road & Area Characteristics — 20%'));
      expect(reply.reply, contains('Nearby Emergency Services — 20%'));
      expect(reply.reply, contains('Data Availability & Reliability — 10%'));
      expect(reply.reply, contains('Low Risk >= 75'));
    });

    test('explains real SOS behavior accurately including manual SMS Send', () {
      final reply = OfflineSafetyAssistant.respond(
        'How does Emergency SOS work?',
      );
      expect(reply.matchedTopicId, 'emergency_sos');
      expect(reply.reply, contains('YOU must press Send inside your SMS app'));
      expect(reply.reply, contains('explicit consent'));
      expect(reply.reply, contains('112'));
      expect(reply.reply, contains('Start Safe SOS Simulation'));
    });

    test('covers all 9 User Guide topics individually and in overview', () {
      final overview = OfflineSafetyAssistant.respond('Show app guide features');
      for (final topic in kSafeRouteGuideTopics) {
        expect(overview.reply, contains(topic.title));
        expect(overview.guideTopicsReferenced, contains(topic.id));
      }

      final topicQueries = <String, String>{
        'home_dashboard': 'Explain the Home Dashboard shortcuts',
        'map_location': 'How does GPS current location on the map work?',
        'destination_search': 'How do I use destination search?',
        'walking_routes': 'Explain walking route generation and OSRM',
        'safety_scores': 'Tell me about alternative routes and safety scores',
        'community_reports': 'How do community hazard reports work?',
        'nearby_help': 'How do nearby police stations and hospitals work?',
        'profile_contacts': 'How do I add trusted contacts in profile?',
        'emergency_sos': 'Explain the Emergency SOS process',
      };

      expect(topicQueries.length, 9);
      for (final entry in topicQueries.entries) {
        final res = OfflineSafetyAssistant.respond(entry.value);
        expect(res.guideTopicsReferenced, contains(entry.key),
            reason: 'Expected ${entry.key} for query "${entry.value}"');
        expect(res.reply, contains('OFFLINE GUIDANCE — NOT LIVE AI'));
      }
    });

    test('refuses to invent nearby police stations or hospitals when offline', () {
      final reply = OfflineSafetyAssistant.respond(
        'Find the nearest police station and hospital right now',
        fallbackReason: 'offline',
      );
      expect(reply.matchedTopicId, 'nearby_help');
      expect(reply.reply, contains('OFFLINE GUIDANCE — NOT LIVE AI'));
      expect(
        reply.reply.toLowerCase(),
        contains('cannot check or invent any nearby police stations, hospitals'),
      );
      expect(reply.reply, contains('112'));
      // Must not hallucinate fictional station names or addresses
      expect(reply.reply, isNot(contains('Main Street Police')));
      expect(reply.reply, isNot(contains('City General Hospital')));
    });
  });

  group('AiAssistantService backend integration, privacy & fallback', () {
    test('parses assistant status and online chat reply including OSM help points', () async {
      Map<String, dynamic>? capturedRequestBody;

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/assistant/status')) {
          return http.Response(
            jsonEncode({
              'status': 'online_ready',
              'online_ai_configured': true,
              'provider': 'gemini',
              'model': 'gemini-2.5-flash',
              'notice': 'Online AI is ready via gemini (gemini-2.5-flash).',
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/assistant/chat')) {
          capturedRequestBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'reply': 'Walk along well-lit main streets. Nearby OpenStreetMap places are listed below.',
              'mode': 'online_ai',
              'online_ai_used': true,
              'provider': 'gemini',
              'model': 'gemini-2.5-flash',
              'language_code': 'hi',
              'disclaimer': 'Informational guidance only.',
              'nearby_help_included': true,
              'nearby_help_notice': 'Locations sourced from OpenStreetMap contributors.',
              'nearby_help_points': [
                {
                  'osm_id': 'node/101',
                  'name': 'Cubbon Park Police Station',
                  'category': 'Police Station',
                  'latitude': 12.9750,
                  'longitude': 77.5990,
                  'distance_meters': 520.0,
                  'location_text': 'Kasturba Road',
                  'source': 'OpenStreetMap',
                  'is_verified_open': false,
                },
              ],
              'safety_guarantees_made': false,
              'can_trigger_actions': false,
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      final status = await service.checkStatus();
      expect(status.backendReachable, isTrue);
      expect(status.onlineAiConfigured, isTrue);
      expect(status.model, 'gemini-2.5-flash');

      service.setNearbyHelpOptIn(enabled: true, consentConfirmed: true);
      final msg = await service.sendMessage(
        'Nearby police in simple Hindi',
        approxLat: 12.9716,
        approxLng: 77.5946,
        languageCode: 'hi',
      );

      expect(msg.source, AiReplySource.onlineAi);
      expect(msg.sourceLabel, 'LIVE AI');
      expect(msg.isOfflineFallback, isFalse);
      expect(msg.nearbyHelpPoints.length, 1);
      expect(msg.nearbyHelpPoints.first.name, 'Cubbon Park Police Station');
      expect(msg.nearbyHelpNotice, contains('OpenStreetMap'));
      expect(capturedRequestBody?['include_nearby_help'], isTrue);
      expect(capturedRequestBody?['location_consent_confirmed'], isTrue);
      expect(capturedRequestBody?['approx_lat'], 12.9716);
      expect(capturedRequestBody?['language_code'], 'hi');
    });

    test('does not share location by default even if coords passed without consent', () async {
      Map<String, dynamic>? capturedRequestBody;

      final mockClient = MockClient((request) async {
        capturedRequestBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'reply': 'Safety score explanation.',
            'mode': 'online_ai',
            'online_ai_used': true,
          }),
          200,
        );
      });

      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      expect(service.includeNearbyHelp, isFalse);
      expect(service.locationConsentConfirmed, isFalse);

      // Even if coordinates are supplied accidentally, default consent=false blocks transmission.
      await service.sendMessage(
        'Explain safety score',
        approxLat: 12.9716,
        approxLng: 77.5946,
      );

      expect(capturedRequestBody?['include_nearby_help'], isFalse);
      expect(capturedRequestBody?['location_consent_confirmed'], isFalse);
      expect(capturedRequestBody?.containsKey('approx_lat'), isFalse);
      expect(capturedRequestBody?.containsKey('approx_lng'), isFalse);
    });

    test('falls back automatically when backend reports unconfigured AI', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'reply': 'Not configured',
            'mode': 'fallback_required',
            'online_ai_used': false,
            'fallback_reason': 'not_configured',
          }),
          200,
        );
      });

      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      final reply = await service.sendMessage('How does SOS work?');
      expect(reply.source, AiReplySource.offlineGuidance);
      expect(reply.isOfflineFallback, isTrue);
      expect(reply.sourceLabel, 'OFFLINE GUIDANCE — NOT LIVE AI');
      expect(reply.fallbackReason, 'not_configured');
      expect(reply.content, contains('OFFLINE GUIDANCE — NOT LIVE AI'));
      expect(reply.content, contains('press Send inside your SMS app'));
    });

    test('handles backend timeouts, HTTP errors, and offline sockets gracefully', () async {
      // 1. TimeoutException
      final timeoutClient = MockClient((request) async {
        throw TimeoutException('Simulated timeout');
      });
      final timeoutService = AiAssistantService(
        client: timeoutClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );
      final timeoutStatus = await timeoutService.checkStatus();
      expect(timeoutStatus.backendReachable, isFalse);
      final timeoutReply = await timeoutService.sendMessage('Explain 5 factors');
      expect(timeoutReply.isOfflineFallback, isTrue);
      expect(timeoutReply.fallbackReason, 'provider_timeout');
      expect(timeoutReply.content, contains('Street Lighting & Visibility — 25%'));

      // 2. SocketException (offline network)
      final offlineClient = MockClient((request) async {
        throw const SocketException('Network unreachable');
      });
      final offlineService = AiAssistantService(
        client: offlineClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );
      final offlineReply = await offlineService.sendMessage('Nearest police station?');
      expect(offlineReply.isOfflineFallback, isTrue);
      expect(offlineReply.fallbackReason, 'network_unavailable');
      expect(offlineReply.content, contains('OFFLINE GUIDANCE — NOT LIVE AI'));
      expect(offlineReply.content.toLowerCase(), contains('cannot check or invent'));

      // 3. HTTP 500 Backend Error
      final errorClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });
      final errorService = AiAssistantService(
        client: errorClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );
      final errorReply = await errorService.sendMessage('Walking safety tips');
      expect(errorReply.isOfflineFallback, isTrue);
      expect(errorReply.fallbackReason, 'backend_error');
      expect(errorReply.content, contains('Practical Walking Safety Guidance'));
    });

    test('maintains bounded in-memory session history and supports clearSession', () async {
      final sentHistories = <List<dynamic>>[];

      final mockClient = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        sentHistories.add(body['history'] as List<dynamic>);
        return http.Response(
          jsonEncode({
            'reply': 'Reply for: ${body['message']}',
            'mode': 'online_ai',
            'online_ai_used': true,
          }),
          200,
        );
      });

      final service = AiAssistantService(
        client: mockClient,
        baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
      );

      for (var i = 1; i <= 5; i++) {
        await service.sendMessage('Question $i');
      }

      // 5 user + 5 assistant = 10 messages held in RAM for current session
      expect(service.history.length, 10);
      // Turn 5 should send bounded prior history (8 messages max, not 9)
      expect(sentHistories.last.length, 8);
      expect(sentHistories.first, isEmpty);

      // clearSession resets both chat memory and location opt-in flags
      service.setNearbyHelpOptIn(enabled: true, consentConfirmed: true);
      service.clearSession();
      expect(service.history, isEmpty);
      expect(service.includeNearbyHelp, isFalse);
      expect(service.locationConsentConfirmed, isFalse);
    });
  });
}
