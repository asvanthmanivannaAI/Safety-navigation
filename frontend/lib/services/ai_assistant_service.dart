import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_service.dart';
import 'help_points_service.dart';
import 'offline_safety_assistant.dart';

enum AiReplySource {
  onlineAi,
  offlineGuidance,
}

class AiChatMessage {
  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final AiReplySource source;
  final String? sourceLabel;
  final String? fallbackReason;
  final String? disclaimer;
  final List<HelpPoint> nearbyHelpPoints;
  final String? nearbyHelpNotice;
  final DateTime timestamp;

  const AiChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.source,
    this.sourceLabel,
    this.fallbackReason,
    this.disclaimer,
    this.nearbyHelpPoints = const [],
    this.nearbyHelpNotice,
    required this.timestamp,
  });

  bool get isUser => role == 'user';
  bool get isOfflineFallback => source == AiReplySource.offlineGuidance;

  Map<String, String> toHistoryJson() => {
        'role': role,
        'content': content.length > 1200 ? content.substring(0, 1200) : content,
      };
}

class AiBackendStatus {
  final bool backendReachable;
  final bool onlineAiConfigured;
  final String provider;
  final String model;
  final String notice;

  const AiBackendStatus({
    required this.backendReachable,
    required this.onlineAiConfigured,
    required this.provider,
    required this.model,
    required this.notice,
  });
}

/// Service handling backend AI Safety Assistant calls, session-only chat memory,
/// privacy/consent gating, and automatic fallback to OfflineSafetyAssistant.
/// Never invokes GPS, SOS, SMS, phone dialer, or external navigation actions.
class AiAssistantService {
  static const int _maxHistoryMessages = 8;

  final http.Client _httpClient;
  final Duration timeout;
  final String? baseUrlOverride;

  final List<AiChatMessage> _sessionMessages = [];
  bool _includeNearbyHelp = false;
  bool _locationConsentConfirmed = false;
  String _languageCode = 'en';
  int _messageCounter = 0;

  AiAssistantService({
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
    this.baseUrlOverride,
  }) : _httpClient = client ?? http.Client();

  /// Shared in-memory singleton for the current app session.
  static final AiAssistantService session = AiAssistantService();

  String get _baseUrl => baseUrlOverride ?? ApiService.baseUrl;

  /// Read-only view of chat messages held in RAM for the current app session only.
  List<AiChatMessage> get history => List.unmodifiable(_sessionMessages);

  /// Location sharing stays OFF by default unless explicitly opted in.
  bool get includeNearbyHelp => _includeNearbyHelp;
  bool get locationConsentConfirmed => _locationConsentConfirmed;
  String get languageCode => _languageCode;

  void setLanguageCode(String code) {
    final trimmed = code.trim();
    if (trimmed.isNotEmpty) {
      _languageCode = trimmed;
    }
  }

  /// Explicitly toggles opt-in nearby OSM lookup. Defaults to OFF and disables consent if unchecked.
  void setNearbyHelpOptIn({
    required bool enabled,
    required bool consentConfirmed,
  }) {
    if (!enabled || !consentConfirmed) {
      _includeNearbyHelp = false;
      _locationConsentConfirmed = false;
      return;
    }
    _includeNearbyHelp = true;
    _locationConsentConfirmed = true;
  }

  /// Clears in-memory session chat history and resets consent toggles.
  void clearSession() {
    _sessionMessages.clear();
    _includeNearbyHelp = false;
    _locationConsentConfirmed = false;
  }

  Future<AiBackendStatus> checkStatus() async {
    final uri = Uri.parse('$_baseUrl/assistant/status');
    try {
      final response = await _httpClient.get(uri).timeout(timeout);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AiBackendStatus(
          backendReachable: true,
          onlineAiConfigured: data['online_ai_configured'] as bool? ?? false,
          provider: data['provider']?.toString() ?? 'gemini',
          model: data['model']?.toString() ?? 'gemini-2.5-flash',
          notice: data['notice']?.toString() ?? '',
        );
      }
      return AiBackendStatus(
        backendReachable: false,
        onlineAiConfigured: false,
        provider: 'offline',
        model: 'offline_guidance',
        notice: 'Backend assistant status returned HTTP ${response.statusCode}.',
      );
    } on TimeoutException {
      return const AiBackendStatus(
        backendReachable: false,
        onlineAiConfigured: false,
        provider: 'offline',
        model: 'offline_guidance',
        notice: 'Assistant status check timed out; offline guidance ready.',
      );
    } catch (_) {
      return const AiBackendStatus(
        backendReachable: false,
        onlineAiConfigured: false,
        provider: 'offline',
        model: 'offline_guidance',
        notice: 'Backend unreachable; offline safety guidance ready.',
      );
    }
  }

  /// Sends a user query to the backend AI gateway and automatically falls back
  /// to OfflineSafetyAssistant if network/timeout/unconfigured/server errors occur.
  Future<AiChatMessage> sendMessage(
    String message, {
    bool? includeNearbyHelp,
    bool? locationConsentConfirmed,
    double? approxLat,
    double? approxLng,
    String? helpCategory,
    String? languageCode,
  }) async {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) {
      throw ArgumentError('Message cannot be empty.');
    }

    final effectiveLanguage = (languageCode ?? _languageCode).trim();
    final wantNearbyHelp = includeNearbyHelp ?? _includeNearbyHelp;
    final hasConsent = locationConsentConfirmed ?? _locationConsentConfirmed;
    final canAttachApproxLocation =
        wantNearbyHelp && hasConsent && approxLat != null && approxLng != null;

    // Capture bounded prior conversation turns before appending the new turn.
    final recentHistory = _sessionMessages.length <= _maxHistoryMessages
        ? _sessionMessages
        : _sessionMessages.sublist(_sessionMessages.length - _maxHistoryMessages);
    final historyPayload = recentHistory.map((m) => m.toHistoryJson()).toList();

    final userMsg = AiChatMessage(
      id: _nextId('u'),
      role: 'user',
      content: cleanMessage,
      source: AiReplySource.onlineAi,
      timestamp: DateTime.now(),
    );
    _sessionMessages.add(userMsg);

    final requestBody = <String, dynamic>{
      'message': cleanMessage.length > 600
          ? cleanMessage.substring(0, 600)
          : cleanMessage,
      'history': historyPayload,
      'language_code': effectiveLanguage.isEmpty ? 'en' : effectiveLanguage,
      // Strict privacy guarantee: never send coordinates unless explicitly opted in & consented.
      'include_nearby_help': canAttachApproxLocation,
      'location_consent_confirmed': canAttachApproxLocation,
      if (canAttachApproxLocation) 'approx_lat': approxLat,
      if (canAttachApproxLocation) 'approx_lng': approxLng,
      if (canAttachApproxLocation && helpCategory != null)
        'help_category': helpCategory,
    };

    final uri = Uri.parse('$_baseUrl/assistant/chat');
    try {
      final response = await _httpClient
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final onlineUsed = data['online_ai_used'] as bool? ?? false;
        final mode = data['mode']?.toString() ?? 'fallback_required';
        final parsedPlaces = _parseHelpPoints(data['nearby_help_points']);
        final helpNotice = data['nearby_help_notice']?.toString();
        final disclaimer = data['disclaimer']?.toString();

        if (onlineUsed && mode == 'online_ai') {
          final reply = AiChatMessage(
            id: _nextId('a'),
            role: 'assistant',
            content: data['reply']?.toString().trim() ?? '',
            source: AiReplySource.onlineAi,
            sourceLabel: 'LIVE AI',
            disclaimer: disclaimer,
            nearbyHelpPoints: parsedPlaces,
            nearbyHelpNotice: helpNotice,
            timestamp: DateTime.now(),
          );
          _sessionMessages.add(reply);
          return reply;
        }

        // Backend indicated unconfigured key or upstream provider error -> local offline guidance.
        final reason = data['fallback_reason']?.toString() ?? 'not_configured';
        return _recordOfflineReply(
          cleanMessage,
          fallbackReason: reason,
          languageCode: effectiveLanguage,
          nearbyHelpPoints: parsedPlaces,
          nearbyHelpNotice: helpNotice,
        );
      }

      return _recordOfflineReply(
        cleanMessage,
        fallbackReason: 'backend_error',
        languageCode: effectiveLanguage,
      );
    } on TimeoutException {
      return _recordOfflineReply(
        cleanMessage,
        fallbackReason: 'provider_timeout',
        languageCode: effectiveLanguage,
      );
    } on SocketException {
      return _recordOfflineReply(
        cleanMessage,
        fallbackReason: 'network_unavailable',
        languageCode: effectiveLanguage,
      );
    } on http.ClientException {
      return _recordOfflineReply(
        cleanMessage,
        fallbackReason: 'network_unavailable',
        languageCode: effectiveLanguage,
      );
    } catch (_) {
      return _recordOfflineReply(
        cleanMessage,
        fallbackReason: 'backend_error',
        languageCode: effectiveLanguage,
      );
    }
  }

  AiChatMessage _recordOfflineReply(
    String userQuery, {
    required String fallbackReason,
    required String languageCode,
    List<HelpPoint> nearbyHelpPoints = const [],
    String? nearbyHelpNotice,
  }) {
    final offline = OfflineSafetyAssistant.respond(
      userQuery,
      fallbackReason: fallbackReason,
      languageCode: languageCode,
    );
    final msg = AiChatMessage(
      id: _nextId('a'),
      role: 'assistant',
      content: offline.reply,
      source: AiReplySource.offlineGuidance,
      sourceLabel: offline.label,
      fallbackReason: fallbackReason,
      disclaimer: OfflineSafetyAssistant.disclaimerFor(languageCode),
      nearbyHelpPoints: nearbyHelpPoints,
      nearbyHelpNotice: nearbyHelpNotice,
      timestamp: DateTime.now(),
    );
    _sessionMessages.add(msg);
    return msg;
  }

  List<HelpPoint> _parseHelpPoints(dynamic rawList) {
    if (rawList is! List) return const [];
    final items = <HelpPoint>[];
    for (final entry in rawList) {
      if (entry is Map<String, dynamic>) {
        try {
          items.add(HelpPoint.fromJson(entry));
        } catch (_) {
          // Ignore malformed items defensively
        }
      }
    }
    return items;
  }

  String _nextId(String prefix) {
    _messageCounter += 1;
    return '${prefix}_$_messageCounter';
  }
}
