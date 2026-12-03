import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../models/user_guide_topic.dart';
import 'language_service.dart';

/// Structured offline safety guidance reply returned when live AI is unavailable.
class OfflineAssistantReply {
  final String reply;
  final String label;
  final String matchedTopicId;
  final List<String> guideTopicsReferenced;

  const OfflineAssistantReply({
    required this.reply,
    this.label = OfflineSafetyAssistant.offlineLabel,
    required this.matchedTopicId,
    this.guideTopicsReferenced = const [],
  });
}

/// Deterministic, prewritten safety & app-help fallback engine.
/// Never invents police stations, hospitals, or live service availability,
/// and never accesses GPS, SOS, SMS, dialer, or navigation APIs.
class OfflineSafetyAssistant {
  static const String offlineLabel = 'OFFLINE GUIDANCE — NOT LIVE AI';

  static const String offlineDisclaimer =
      'Informational guidance only — never guarantees safety, contacts police, or triggers SOS/SMS. In danger, dial 112.';

  static String _resolveLanguageCode(String languageCode) {
    final normalized = languageCode.trim().toLowerCase();
    if (normalized.isEmpty) return LocaleController.defaultLanguageCode;
    final baseCode = normalized.split(RegExp('[-_]')).first;
    if (LocaleController.isSupported(baseCode)) {
      return baseCode;
    }
    return LocaleController.defaultLanguageCode;
  }

  static String disclaimerFor(String languageCode) {
    final code = _resolveLanguageCode(languageCode);
    return lookupAppLocalizations(Locale(code)).aiSafetyBannerMessage;
  }

  static String labelFor(String languageCode) {
    final code = _resolveLanguageCode(languageCode);
    return lookupAppLocalizations(Locale(code)).aiOfflineNotLiveBadge;
  }

  static OfflineAssistantReply respond(
    String query, {
    String? fallbackReason,
    String languageCode = 'en',
  }) {
    final resolvedCode = _resolveLanguageCode(languageCode);
    final l10n = lookupAppLocalizations(Locale(resolvedCode));
    final normalized = query.trim().toLowerCase();
    final statusNote = _formatReasonNote(l10n, fallbackReason);

    if (normalized.isEmpty) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'overview',
        guideTopicsReferenced: kSafeRouteGuideTopics.map((t) => t.id).toList(),
        body: _buildOverviewBody(l10n),
      );
    }

    // 1. Nearby police / hospitals must NEVER invent or fabricate locations offline.
    if (normalized == l10n.aiChipNearbyHelp.toLowerCase() ||
        _matchesAny(normalized, const [
          'police',
          'hospital',
          'clinic',
          'help point',
          'help points',
          'nearest',
          'station',
          'thana',
          'doctor',
          'ambulance',
          'nearby help',
          'காவல்',
          'போலீஸ்',
          'மருத்துவமனை',
          'அருகிலுள்ள உதவி',
          'पुलिस',
          'थाना',
          'अस्पताल',
          'डॉक्टर',
          'पास की मदद',
          'नजदीकी मदद',
          'పోలీస్',
          'పోలీసు',
          'ఆసుపత్రి',
          'ఆస్పత్రి',
          'సమీప సహాయం',
          'సమీప',
          'പോലീസ്',
          'ആശുപത്രി',
          'അടുത്തുള്ള സഹായം',
          'സമീപ',
          'ಪೊಲೀಸ್',
          'ಆಸ್ಪತ್ರೆ',
          'ಹತ್ತಿರದ ಸಹಾಯ',
        ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'nearby_help',
        guideTopicsReferenced: const ['nearby_help'],
        body: l10n.offlineNearbyRefusalBody,
      );
    }

    // 2. Safety scoring methodology and all 5 weighted factors.
    if (normalized == l10n.aiChipSafetyScore.toLowerCase() ||
        _matchesAny(normalized, const [
          'safety score',
          'score',
          'factor',
          'factors',
          'weight',
          'weights',
          'lighting',
          'alternative',
          'compare',
          'safest route',
          'methodology',
          'பாதுகாப்பு மதிப்பெண்',
          'மதிப்பெண்',
          'காரணி',
          'விளக்கு',
          'सुरक्षा स्कोर',
          'स्कोर',
          'कारक',
          'रोशनी',
          'स्ट्रीट लाइट',
          'భద్రతా స్కోర్',
          'స్కోర్',
          'అంశాలు',
          'లైటింగ్',
          'వీధి దీపాలు',
          'സുരക്ഷാ സ്കോർ',
          'സ്കോർ',
          'ഘടകങ്ങൾ',
          'വെളിച്ചം',
          'തെരുവുവിളക്ക്',
          'ಸುರಕ್ಷತಾ ಸ್ಕೋರ್',
          'ಸ್ಕೋರ್',
          'ಅಂಶಗಳು',
          'ಬೆಳಕು',
        ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'safety_scores',
        guideTopicsReferenced: const ['safety_scores'],
        body: l10n.offlineSafetyScoresBody,
      );
    }

    // 3. Emergency SOS workflow (must clearly explain consent + manual SMS Send).
    if (normalized == l10n.aiChipSos.toLowerCase() ||
        _matchesAny(normalized, const [
          'sos',
          'emergency',
          'sms',
          'send alert',
          'siren',
          'consent',
          'practice',
          'panic',
          '112',
          'அவசர',
          'எஸ்ஓஎஸ்',
          'எஸ்எம்எஸ்',
          'ஒப்புதல்',
          'पैनिक',
          'आपातकाल',
          'आपातकालीन',
          'एसओएस',
          'एसएमएस',
          'सहमति',
          'अत्यावश्यक',
          'అత్యవసర',
          'ఎస్ఓఎస్',
          'ఎస్ఎంఎస్',
          'సమ్మతి',
          'അടിയന്തര',
          'എസ്ഒഎസ്',
          'എസ്എംഎസ്',
          'സമ്മതം',
          'ತುರ್ತು',
          'ಎಸ್ಒಎಸ್',
          'ಎಸ್ಎಂಎಸ್',
          'ಒಪ್ಪಿಗೆ',
        ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'emergency_sos',
        guideTopicsReferenced: const ['emergency_sos', 'profile_contacts'],
        body: l10n.offlineSosBody,
      );
    }

    // 4. Individual Interactive User Guide topics (all remaining topics).
    if (_matchesAny(normalized, const [
      'home',
      'dashboard',
      'shortcut',
      'status pill',
      'முகப்பு',
      'होम',
      'డ్యాష్',
      'హోమ్',
      'ഹോം',
      'ಹೋಮ್',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'home_dashboard',
        guideTopicsReferenced: const ['home_dashboard'],
        body: l10n.guideHomeBody,
      );
    }
    if (_matchesAny(normalized, const [
      'gps',
      'current location',
      'my location',
      'recenter',
      'map tile',
      'ஜிபிஎஸ்',
      'வரைபடம்',
      'जीपीएस',
      'मानचित्र',
      'జీపీఎస్',
      'మ్యాప్',
      'ജിപിഎസ്',
      'മാപ്പ്',
      'ಜಿಪಿಎಸ್',
      'ಮ್ಯಾಪ್',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'map_location',
        guideTopicsReferenced: const ['map_location'],
        body: l10n.guideMapBody,
      );
    }
    if (_matchesAny(normalized, const [
      'search',
      'destination',
      'nominatim',
      'landmark',
      'place',
      'தேடல்',
      'இலக்கு',
      'खोज',
      'गंतव्य',
      'శోధన',
      'గమ్యస్థానం',
      'തിരയൽ',
      'ലക്ഷ്യസ്ഥാനം',
      'ಹುಡುಕಾಟ',
      'ಗಮ್ಯಸ್ಥಾನ',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'destination_search',
        guideTopicsReferenced: const ['destination_search'],
        body: l10n.guideSearchBody,
      );
    }
    if (_matchesAny(normalized, const [
      'walking route',
      'osrm',
      'directions',
      'walk time',
      'route generation',
      'நடைபாதை',
      'வழித்தடம்',
      'पैदल मार्ग',
      'रास्ता',
      'నడక మార్గం',
      'നടപ്പാത',
      'നടക്കൽ',
      'ನಡಿಗೆ ಮಾರ್ಗ',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'walking_routes',
        guideTopicsReferenced: const ['walking_routes'],
        body: l10n.guideRoutesBody,
      );
    }
    if (_matchesAny(normalized, const [
      'community',
      'report',
      'reports',
      'hazard',
      'dark road',
      'streetlight',
      'harassment',
      'anonymous',
      'புகார்',
      'அறிக்கை',
      'சமூக',
      'रिपोर्ट',
      'खतरा',
      'शिकायत',
      'నివేదిక',
      'కమ్యూనిటీ',
      'റിപ്പോർട്ട്',
      'പരാതി',
      'ವರದಿ',
      'ಸಮುದಾಯ',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'community_reports',
        guideTopicsReferenced: const ['community_reports'],
        body: l10n.guideReportsBody,
      );
    }
    if (_matchesAny(normalized, const [
      'profile',
      'contact',
      'contacts',
      'trusted',
      'phone number',
      'add contact',
      'சுயவிவரம்',
      'தொடர்பு',
      'நம்பகமான',
      'प्रोफ़ाइल',
      'संपर्क',
      'भरोसेमंद',
      'ప్రొఫైల్',
      'కాంటాక్ట్',
      'విశ్వసనీయ',
      'പ്രൊഫൈൽ',
      'കോൺടാക്റ്റ്',
      'വിശ്വസ്ത',
      'ಪ್ರೊಫೈಲ್',
      'ಸಂಪರ್ಕ',
      'ನಂಬಿಕಸ್ತ',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'profile_contacts',
        guideTopicsReferenced: const ['profile_contacts'],
        body: l10n.guideProfileBody,
      );
    }
    if (_matchesAny(normalized, const [
      'guide',
      'tutorial',
      'feature',
      'features',
      'how to use',
      'map',
      'வழிகாட்டி',
      'அம்சம்',
      'गाइड',
      'फीचर',
      'గైడ్',
      'ఫీచర్',
      'ഗൈഡ്',
      'ഫീച്ചർ',
      'ಗೈಡ್',
      'ಮಾರ್ಗದರ್ಶಿ',
    ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'user_guide_all',
        guideTopicsReferenced: kSafeRouteGuideTopics.map((t) => t.id).toList(),
        body: _buildOverviewBody(l10n),
      );
    }

    // 5. Women's practical walking safety tips.
    if (normalized == l10n.aiChipTips.toLowerCase() ||
        _matchesAny(normalized, const [
          'woman',
          'women',
          'safety tip',
          'tips',
          'night',
          'dark',
          'alone',
          'unsafe',
          'followed',
          'follow',
          'late',
          'walk',
          'cab',
          'auto',
          'குறிப்பு',
          'இரவு',
          'பெண்',
          'நடை',
          'सुरक्षा सुझाव',
          'सुझाव',
          'टिप्स',
          'रात',
          'महिला',
          'अकेले',
          'భద్రతా చిట్కాలు',
          'చిట్కా',
          'రాత్రి',
          'మహిళ',
          'സുരക്ഷാ നിർദ്ദേശങ്ങൾ',
          'നുറുങ്ങ്',
          'രാത്രി',
          'സ്ത്രീ',
          'ಸುರಕ್ಷತಾ ಸಲಹೆ',
          'ಸಲಹೆ',
          'ರಾತ್ರಿ',
          'ಮಹಿಳ',
        ])) {
      return _wrapReply(
        l10n: l10n,
        statusNote: statusNote,
        matchedTopicId: 'womens_safety_tips',
        guideTopicsReferenced: const ['safety_scores', 'emergency_sos'],
        body: l10n.offlineWomensSafetyTipsBody,
      );
    }

    // 6. General fallback covering all 9 guide topics & available offline help.
    return _wrapReply(
      l10n: l10n,
      statusNote: statusNote,
      matchedTopicId: 'overview',
      guideTopicsReferenced: kSafeRouteGuideTopics.map((t) => t.id).toList(),
      body: '${l10n.offlineGeneralIntro}\n\n${_buildOverviewBody(l10n)}',
    );
  }

  static String _buildOverviewBody(AppLocalizations l10n) {
    final topicLines = <String>[
      '1. ${l10n.guideHomeTitle} — ${l10n.guideHomeSubtitle}',
      '2. ${l10n.guideMapTitle} — ${l10n.guideMapSubtitle}',
      '3. ${l10n.guideSearchTitle} — ${l10n.guideSearchSubtitle}',
      '4. ${l10n.guideRoutesTitle} — ${l10n.guideRoutesSubtitle}',
      '5. ${l10n.guideSafetyScoresTitle} — ${l10n.guideSafetyScoresSubtitle}',
      '6. ${l10n.guideReportsTitle} — ${l10n.guideReportsSubtitle}',
      '7. ${l10n.guideNearbyHelpTitle} — ${l10n.guideNearbyHelpSubtitle}',
      '8. ${l10n.guideProfileTitle} — ${l10n.guideProfileSubtitle}',
      '9. ${l10n.guideSosTitle} — ${l10n.guideSosSubtitle}',
    ];
    return '${l10n.offlineGuideOverviewIntro}\n'
        '${topicLines.join('\n')}\n\n'
        '${l10n.offlineGuideOverviewPrompt}';
  }

  static OfflineAssistantReply _wrapReply({
    required AppLocalizations l10n,
    required String statusNote,
    required String matchedTopicId,
    required List<String> guideTopicsReferenced,
    required String body,
  }) {
    final badge = l10n.aiOfflineNotLiveBadge;
    final header = statusNote.isNotEmpty
        ? '$badge\n$statusNote\n\n'
        : '$badge\n\n';
    return OfflineAssistantReply(
      reply: '$header$body',
      label: badge,
      matchedTopicId: matchedTopicId,
      guideTopicsReferenced: guideTopicsReferenced,
    );
  }

  static bool _matchesAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }

  static String _formatReasonNote(AppLocalizations l10n, String? reason) {
    switch (reason) {
      case 'not_configured':
        return l10n.offlineReasonNotConfigured;
      case 'provider_timeout':
        return l10n.offlineReasonTimeout;
      case 'provider_rate_limited':
        return l10n.offlineReasonRateLimited;
      case 'provider_auth_error':
        return l10n.offlineReasonAuthError;
      case 'backend_error':
      case 'provider_error':
        return l10n.offlineReasonBackendError;
      case 'network_unavailable':
      case 'offline':
        return l10n.offlineReasonNetwork;
      default:
        return l10n.offlineReasonDefault;
    }
  }
}
