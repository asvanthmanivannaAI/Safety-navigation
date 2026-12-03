// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'ai_assistant_service.dart';

/// Metadata describing one supported SafeRoute interface language.
class SupportedLanguageOption {
  final String code;
  final String shortBadge;
  final String nativeName;
  final String englishName;

  const SupportedLanguageOption({
    required this.code,
    required this.shortBadge,
    required this.nativeName,
    required this.englishName,
  });

  /// Exact display format requested: "English" or `"<Native> (<English>)"`.
  String get displayName =>
      code == 'en' ? englishName : '$nativeName ($englishName)';
}

/// Ordered list of all six languages supported by SafeRoute.
const List<SupportedLanguageOption> kSupportedLanguages = [
  SupportedLanguageOption(
    code: 'en',
    shortBadge: 'EN',
    nativeName: 'English',
    englishName: 'English',
  ),
  SupportedLanguageOption(
    code: 'ta',
    shortBadge: 'TA',
    nativeName: 'தமிழ்',
    englishName: 'Tamil',
  ),
  SupportedLanguageOption(
    code: 'hi',
    shortBadge: 'HI',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
  ),
  SupportedLanguageOption(
    code: 'te',
    shortBadge: 'TE',
    nativeName: 'తెలుగు',
    englishName: 'Telugu',
  ),
  SupportedLanguageOption(
    code: 'ml',
    shortBadge: 'ML',
    nativeName: 'മലയാളം',
    englishName: 'Malayalam',
  ),
  SupportedLanguageOption(
    code: 'kn',
    shortBadge: 'KN',
    nativeName: 'ಕನ್ನಡ',
    englishName: 'Kannada',
  ),
];

/// Persistent app-wide locale controller managing validation, SharedPreferences
/// storage, live UI updates, and AI assistant language synchronization.
class LocaleController extends ChangeNotifier {
  static const String storageKey = 'saferoute_app_language_code';
  static const String defaultLanguageCode = 'en';

  static final Set<String> supportedCodes =
      kSupportedLanguages.map((e) => e.code).toSet();

  static final List<Locale> supportedLocales =
      kSupportedLanguages.map((e) => Locale(e.code)).toList(growable: false);

  /// Global shared instance initialized before `runApp` in `main.dart`.
  static final LocaleController instance = LocaleController();

  final Future<SharedPreferences> Function() _prefsLoader;
  final AiAssistantService _assistantService;

  String _languageCode = defaultLanguageCode;
  bool _hasLoaded = false;

  LocaleController({
    Future<SharedPreferences> Function()? prefsLoader,
    AiAssistantService? assistantService,
  })  : _prefsLoader = prefsLoader ?? SharedPreferences.getInstance,
        _assistantService = assistantService ?? AiAssistantService.session;

  String get languageCode => _languageCode;
  Locale get locale => Locale(_languageCode);
  bool get hasLoaded => _hasLoaded;
  SupportedLanguageOption get currentLanguage => optionFor(_languageCode);

  /// Returns whether [code] matches one of the 6 supported SafeRoute locales.
  static bool isSupported(String? code) {
    if (code == null) return false;
    return supportedCodes.contains(code.trim().toLowerCase());
  }

  /// Resolves metadata for [code], falling back cleanly to English.
  static SupportedLanguageOption optionFor(String? code) {
    final normalized = code?.trim().toLowerCase() ?? defaultLanguageCode;
    return kSupportedLanguages.firstWhere(
      (opt) => opt.code == normalized,
      orElse: () => kSupportedLanguages.first,
    );
  }

  /// Resolves [AppLocalizations] safely even in bare widget tests without delegates.
  static AppLocalizations l10nOf(
    BuildContext context, {
    LocaleController? controller,
  }) {
    final activeController = controller ?? instance;
    return AppLocalizations.of(context) ??
        lookupAppLocalizations(activeController.locale);
  }

  /// Loads any previously saved language before app startup, defaulting safely to `en`.
  Future<void> loadSavedLanguage() async {
    String resolved = defaultLanguageCode;
    try {
      final prefs = await _prefsLoader();
      final saved = prefs.getString(storageKey);
      if (isSupported(saved)) {
        resolved = saved!.trim().toLowerCase();
      }
    } catch (_) {
      // Storage unavailable or corrupted -> keep English default safely.
      resolved = defaultLanguageCode;
    }

    _hasLoaded = true;
    final changed = _languageCode != resolved;
    _languageCode = resolved;
    _assistantService.setLanguageCode(resolved);
    if (changed) {
      notifyListeners();
    }
  }

  /// Validates and switches the active language immediately, syncing AI & storage.
  /// Returns `false` without mutating state if [code] is invalid.
  Future<bool> setLanguage(String code) async {
    final normalized = code.trim().toLowerCase();
    if (!isSupported(normalized)) {
      return false;
    }

    final changed = _languageCode != normalized;
    _languageCode = normalized;
    _assistantService.setLanguageCode(normalized);
    if (changed) {
      notifyListeners();
    }

    try {
      final prefs = await _prefsLoader();
      await prefs.setString(storageKey, normalized);
    } catch (_) {
      // Ignore storage write errors so the active session remains responsive.
    }

    return true;
  }

  /// Resets in-memory state back to English (useful for isolated tests).
  @visibleForTesting
  void resetForTest() {
    _languageCode = defaultLanguageCode;
    _hasLoaded = false;
    _assistantService.setLanguageCode(defaultLanguageCode);
    notifyListeners();
  }
}
