// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/l10n/app_localizations.dart';
import 'package:saferoute_app/screens/ai_assistant_screen.dart';
import 'package:saferoute_app/screens/auth/login_screen.dart';
import 'package:saferoute_app/screens/auth/register_screen.dart';
import 'package:saferoute_app/screens/home_screen.dart';
import 'package:saferoute_app/screens/profile_screen.dart';
import 'package:saferoute_app/screens/settings_screen.dart';
import 'package:saferoute_app/screens/welcome_screen.dart';
import 'package:saferoute_app/services/ai_assistant_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/services/language_service.dart';
import 'package:saferoute_app/services/offline_safety_assistant.dart';
import 'package:saferoute_app/theme/app_theme.dart';
import 'package:saferoute_app/widgets/add_trusted_contact_dialog.dart';

Widget _buildLocalizedApp({
  required Locale locale,
  required Widget home,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    locale: locale,
    supportedLocales: LocaleController.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: home,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocaleController.instance.resetForTest();
  });

  group('ARB Translation Completeness across all 6 languages', () {
    final scriptPatterns = <String, RegExp>{
      'ta': RegExp(r'[\u0B80-\u0BFF]'),
      'hi': RegExp(r'[\u0900-\u097F]'),
      'te': RegExp(r'[\u0C00-\u0C7F]'),
      'ml': RegExp(r'[\u0D00-\u0D7F]'),
      'kn': RegExp(r'[\u0C80-\u0CFF]'),
    };

    test('every main screen and offline AI key is populated in all 6 locales',
        () {
      final en = lookupAppLocalizations(const Locale('en'));

      for (final code in ['en', 'ta', 'hi', 'te', 'ml', 'kn']) {
        final l10n = lookupAppLocalizations(Locale(code));
        final values = <String>[
          l10n.appTitle,
          l10n.commonCancel,
          l10n.commonSettings,
          l10n.commonShowPassword,
          l10n.commonHidePassword,
          l10n.welcomePill,
          l10n.welcomeHeroSubtitle,
          l10n.welcomeTagline,
          l10n.welcomeFeature1Title,
          l10n.welcomeFeature1Desc,
          l10n.welcomeFeature2Title,
          l10n.welcomeFeature2Desc,
          l10n.welcomeFeature3Title,
          l10n.welcomeFeature3Desc,
          l10n.welcomeGetStarted,
          l10n.welcomeAlreadyAccount,
          l10n.welcomeExploreGuest,
          l10n.loginTitle,
          l10n.loginDemoBadge,
          l10n.loginHeading,
          l10n.loginSubtitle,
          l10n.loginDemoNoticeTitle,
          l10n.loginDemoNoticeMessage,
          l10n.loginEmailLabel,
          l10n.loginEmailEmptyError,
          l10n.loginEmailInvalidError,
          l10n.loginPasswordLabel,
          l10n.loginPasswordLengthError,
          l10n.loginForgotPassword,
          l10n.loginForgotPasswordDemoMsg,
          l10n.loginNoAccountPrompt,
          l10n.loginSignUpAction,
          l10n.registerTitle,
          l10n.registerDemoBadge,
          l10n.registerHeading,
          l10n.registerSubtitle,
          l10n.registerDemoNoticeTitle,
          l10n.registerDemoNoticeMessage,
          l10n.registerFullNameLabel,
          l10n.registerFullNameHint,
          l10n.registerFullNameError,
          l10n.registerEmailHint,
          l10n.registerEmailError,
          l10n.registerPhoneLabel,
          l10n.registerPhoneHint,
          l10n.registerPhoneError,
          l10n.registerTermsAgree,
          l10n.registerTermsRequiredMsg,
          l10n.registerSubmitButton,
          l10n.registerHaveAccountPrompt,
          l10n.homeGuideTooltip,
          l10n.homeAlertsTooltip,
          l10n.homeNoActiveAlertsMsg,
          l10n.homeAiFabTooltip,
          l10n.homeAiFabLabel,
          l10n.homeGreeting,
          l10n.homeGreetingSubtitle,
          l10n.homeApiChecking,
          l10n.homeApiConnected,
          l10n.homeApiOffline,
          l10n.homeSosTitle,
          l10n.homeSosSubtitle,
          l10n.homeSearchTitle,
          l10n.homeSearchSubtitle,
          l10n.homeOverviewTitle,
          l10n.homeOverviewBadge,
          l10n.homeOverviewDesc,
          l10n.homeMetricLightingLabel,
          l10n.homeMetricLightingValue,
          l10n.homeMetricHelpLabel,
          l10n.homeMetricHelpValue,
          l10n.homeMetricReportsLabel,
          l10n.homeMetricReportsValue,
          l10n.homeFeaturesTitle,
          l10n.homeFeaturesSubtitle,
          l10n.homeFeatureRoutesTitle,
          l10n.homeFeatureRoutesSub,
          l10n.homeFeatureSosTitle,
          l10n.homeFeatureSosSub,
          l10n.homeFeatureReportsTitle,
          l10n.homeFeatureReportsSub,
          l10n.homeFeatureHelpTitle,
          l10n.homeFeatureHelpSub,
          l10n.homeGuideCardTitle,
          l10n.homeGuideCardBadge,
          l10n.homeGuideCardSub,
          l10n.homeTipTitle,
          l10n.homeTipMessage,
          l10n.profileTitle,
          l10n.profileDemoBadge,
          l10n.profileDemoIdentityNote,
          l10n.profileTrustedContactsTitle,
          l10n.profileContactsSelectedCount(2, 3),
          l10n.profileAddContact,
          l10n.profileNoContacts,
          l10n.profileAddContactPrompt,
          l10n.profileAddFirstContact,
          l10n.profileRemoveContactTooltip,
          l10n.profileSettingsSectionTitle,
          l10n.profileSettingsCardTitle,
          l10n.profileSettingsCardSub,
          l10n.profileLogout,
          l10n.contactDialogTitle,
          l10n.contactDialogNameLabel,
          l10n.contactDialogNameHint,
          l10n.contactDialogPhoneLabel,
          l10n.contactDialogRelationLabel,
          l10n.contactDialogRelationHint,
          l10n.contactDialogSave,
          l10n.settingsSafetySectionTitle,
          l10n.settingsSafetySectionSub,
          l10n.settingsAvoidDarkTitle,
          l10n.settingsAvoidDarkSub,
          l10n.settingsRequireConsentTitle,
          l10n.settingsRequireConsentSub,
          l10n.settingsShakeTitle,
          l10n.settingsShakeSub,
          l10n.settingsScopeTitle,
          l10n.settingsScopeMessage,
          l10n.settingsBackendSectionTitle,
          l10n.settingsBackendSectionSub,
          l10n.settingsApiStatusTitle,
          l10n.settingsStatusChecking,
          l10n.settingsStatusOnline,
          l10n.settingsStatusOffline,
          l10n.settingsEndpointLabel('http://127.0.0.1:8000/api/v1/health/'),
          l10n.settingsCheckingBtn,
          l10n.settingsTestConnectionBtn,
          l10n.settingsHelpSectionTitle,
          l10n.settingsHelpSectionSub,
          l10n.settingsGuideRowTitle,
          l10n.settingsGuideRowSub,
          l10n.settingsPracticeRowTitle,
          l10n.settingsPracticeRowSub,
          l10n.settingsSimulationBadge,
          l10n.settingsLabsSectionTitle,
          l10n.settingsLabsSectionSub,
          l10n.settingsSatelliteTitle,
          l10n.settingsIsolatedBadge,
          l10n.settingsSatelliteDesc,
          l10n.settingsSatelliteBtn,
          l10n.settingsPrivacyTitle,
          l10n.settingsPrivacyMessage,
          l10n.aiScreenTitle,
          l10n.aiClearChatTooltip,
          l10n.aiConversationClearedMsg,
          l10n.aiStatusCheckingPill,
          l10n.aiStatusLivePill,
          l10n.aiStatusOfflinePill,
          l10n.aiOfflineNotLiveBadge,
          l10n.aiSafetyBannerMessage,
          l10n.aiNearbyToggleTitle,
          l10n.aiNearbyToggleOnSub,
          l10n.aiNearbyToggleOffSub,
          l10n.aiConsentDialogTitle,
          l10n.aiConsentDialogBody,
          l10n.aiConsentKeepOff,
          l10n.aiConsentAllow,
          l10n.aiGpsErrorFallback,
          l10n.aiEmptyQueryError,
          l10n.aiSendErrorFallback,
          l10n.aiWelcomeTitle,
          l10n.aiWelcomeSubChecking,
          l10n.aiWelcomeSubLive,
          l10n.aiWelcomeSubOffline,
          l10n.aiWelcomeDesc,
          l10n.aiSuggestedTitle,
          l10n.aiChipSafetyScore,
          l10n.aiChipSos,
          l10n.aiChipNearbyHelp,
          l10n.aiChipTips,
          l10n.aiInputHint,
          l10n.aiSendBtn,
          l10n.aiVerifiedOsmTitle,
          l10n.aiTypingText,
          l10n.offlineReasonNotConfigured,
          l10n.offlineReasonTimeout,
          l10n.offlineReasonRateLimited,
          l10n.offlineReasonAuthError,
          l10n.offlineReasonBackendError,
          l10n.offlineReasonNetwork,
          l10n.offlineReasonDefault,
          l10n.offlineNearbyRefusalBody,
          l10n.offlineSafetyScoresBody,
          l10n.offlineSosBody,
          l10n.offlineWomensSafetyTipsBody,
          l10n.offlineGuideOverviewIntro,
          l10n.offlineGuideOverviewPrompt,
          l10n.offlineGeneralIntro,
          l10n.guideHomeTitle,
          l10n.guideHomeSubtitle,
          l10n.guideHomeBody,
          l10n.guideMapTitle,
          l10n.guideMapSubtitle,
          l10n.guideMapBody,
          l10n.guideSearchTitle,
          l10n.guideSearchSubtitle,
          l10n.guideSearchBody,
          l10n.guideRoutesTitle,
          l10n.guideRoutesSubtitle,
          l10n.guideRoutesBody,
          l10n.guideSafetyScoresTitle,
          l10n.guideSafetyScoresSubtitle,
          l10n.guideReportsTitle,
          l10n.guideReportsSubtitle,
          l10n.guideReportsBody,
          l10n.guideNearbyHelpTitle,
          l10n.guideNearbyHelpSubtitle,
          l10n.guideProfileTitle,
          l10n.guideProfileSubtitle,
          l10n.guideProfileBody,
          l10n.guideSosTitle,
          l10n.guideSosSubtitle,
        ];

        for (final val in values) {
          expect(val.trim(), isNotEmpty, reason: 'Empty key in $code');
        }

        if (code != 'en') {
          final pattern = scriptPatterns[code]!;
          expect(l10n.welcomeGetStarted, isNot(equals(en.welcomeGetStarted)));
          expect(l10n.welcomeGetStarted, matches(pattern));
          expect(l10n.loginHeading, matches(pattern));
          expect(l10n.registerSubmitButton, matches(pattern));
          expect(l10n.homeGreeting, matches(pattern));
          expect(l10n.profileTitle, matches(pattern));
          expect(l10n.settingsSafetySectionTitle, matches(pattern));
          expect(l10n.aiScreenTitle, matches(pattern));
          expect(l10n.aiOfflineNotLiveBadge, matches(pattern));
          expect(l10n.offlineSafetyScoresBody, matches(pattern));
          expect(l10n.offlineSosBody, matches(pattern));
        }
      }
    });
  });

  group('OfflineSafetyAssistant multilingual knowledge tests', () {
    test('translates all offline topics, 5 weights, SOS, and nearby refusal in all 6 languages',
        () {
      for (final code in ['en', 'ta', 'hi', 'te', 'ml', 'kn']) {
        final l10n = lookupAppLocalizations(Locale(code));

        // 1. Safety scores via localized chip
        final scoreReply = OfflineSafetyAssistant.respond(
          l10n.aiChipSafetyScore,
          fallbackReason: 'not_configured',
          languageCode: code,
        );
        expect(scoreReply.matchedTopicId, 'safety_scores');
        expect(scoreReply.label, l10n.aiOfflineNotLiveBadge);
        expect(scoreReply.reply, contains(l10n.aiOfflineNotLiveBadge));
        expect(scoreReply.reply, contains('25%'));
        expect(scoreReply.reply, contains('20%'));
        expect(scoreReply.reply, contains('10%'));
        expect(scoreReply.reply, contains('75'));
        expect(scoreReply.reply, contains('50'));

        // 2. SOS workflow via localized chip
        final sosReply = OfflineSafetyAssistant.respond(
          l10n.aiChipSos,
          fallbackReason: 'offline',
          languageCode: code,
        );
        expect(sosReply.matchedTopicId, 'emergency_sos');
        expect(sosReply.reply, contains('112'));
        expect(sosReply.reply, contains(l10n.aiOfflineNotLiveBadge));

        // 3. Nearby help refusal (no fabricated stations/hospitals)
        final nearbyReply = OfflineSafetyAssistant.respond(
          l10n.aiChipNearbyHelp,
          fallbackReason: 'network_unavailable',
          languageCode: code,
        );
        expect(nearbyReply.matchedTopicId, 'nearby_help');
        expect(nearbyReply.reply, contains('112'));
        expect(nearbyReply.reply, isNot(contains('Main Street Police')));

        // 4. Women's safety tips via localized chip
        final tipsReply = OfflineSafetyAssistant.respond(
          l10n.aiChipTips,
          languageCode: code,
        );
        expect(tipsReply.matchedTopicId, 'womens_safety_tips');
        expect(tipsReply.reply, contains(l10n.offlineWomensSafetyTipsBody));

        // 5. Empty query -> full 9-topic overview in localized language
        final overviewReply = OfflineSafetyAssistant.respond(
          '',
          languageCode: code,
        );
        expect(overviewReply.matchedTopicId, 'overview');
        expect(overviewReply.reply, contains(l10n.guideHomeTitle));
        expect(overviewReply.reply, contains(l10n.guideSafetyScoresTitle));
        expect(overviewReply.reply, contains(l10n.guideSosTitle));

        expect(
          OfflineSafetyAssistant.disclaimerFor(code),
          l10n.aiSafetyBannerMessage,
        );
      }
    });
  });

  group('Main screens localized smoke & 1.25x small-viewport overflow tests',
      () {
    void setSmallViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    for (final code in ['ta', 'ml', 'hi']) {
      testWidgets(
        'Welcome, Login, Register, Home, Profile, AddContactDialog, Settings render cleanly in $code at 1.25x on 360x640',
        (WidgetTester tester) async {
          setSmallViewport(tester);
          final l10n = lookupAppLocalizations(Locale(code));
          final ctrl = LocaleController();
          await ctrl.setLanguage(code);

          // 1. WelcomeScreen
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: WelcomeScreen(localeController: ctrl),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.welcomeGetStarted), findsOneWidget);
          expect(find.text(l10n.welcomeHeroSubtitle), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 2. LoginScreen
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: const LoginScreen(),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.loginHeading), findsOneWidget);
          expect(find.text(l10n.loginForgotPassword), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 3. RegisterScreen
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: const RegisterScreen(),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.registerHeading), findsOneWidget);
          expect(find.text(l10n.registerSubmitButton), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 4. HomeScreen
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: HomeScreen(
                healthChecker: () async => {'success': true, 'data': {}},
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.homeGreeting), findsOneWidget);
          expect(find.text(l10n.homeApiConnected), findsOneWidget);
          expect(find.text(l10n.homeAiFabLabel), findsOneWidget);
          expect(find.text(l10n.homeGuideCardTitle), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 5. ProfileScreen
          final contactsSvc = EmergencyContactsService.instance;
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: ProfileScreen(contactsService: contactsSvc),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.profileTitle), findsOneWidget);
          expect(find.text(l10n.profileTrustedContactsTitle), findsOneWidget);
          expect(find.text(l10n.profileLogout), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 5b. AddTrustedContactDialog
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: Scaffold(
                body: Builder(
                  builder: (ctx) => ElevatedButton(
                    onPressed: () => showDialog<void>(
                      context: ctx,
                      builder: (_) =>
                          AddTrustedContactDialog(contactsService: contactsSvc),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          expect(find.text(l10n.contactDialogTitle), findsOneWidget);
          expect(find.text(l10n.contactDialogSave), findsOneWidget);
          expect(tester.takeException(), isNull);

          // 6. SettingsScreen
          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: SettingsScreen(
                localeController: ctrl,
                healthChecker: () async => {'success': false},
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.settingsSafetySectionTitle), findsOneWidget);
          expect(find.text(l10n.settingsPracticeRowTitle), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'AiAssistantScreen displays translated chips/badges, syncs language code, and renders cleanly at 1.25x in Tamil and Telugu',
      (WidgetTester tester) async {
        setSmallViewport(tester);

        for (final code in ['ta', 'te']) {
          final l10n = lookupAppLocalizations(Locale(code));
          String? capturedLanguageCode;
          final ctrl = LocaleController();
          await ctrl.setLanguage(code);

          // A. Offline fallback check with 503
          final offlineClient = MockClient((request) async {
            if (request.url.path.endsWith('/assistant/status')) {
              return http.Response(
                jsonEncode({
                  'online_ai_configured': false,
                  'provider': 'gemini',
                  'model': 'gemini-2.5-flash',
                }),
                200,
              );
            }
            capturedLanguageCode =
                (jsonDecode(request.body) as Map<String, dynamic>)['language_code']
                    ?.toString();
            return http.Response(
              jsonEncode({'detail': 'offline'}),
              503,
            );
          });
          final service = AiAssistantService(
            client: offlineClient,
            baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
          );

          await tester.pumpWidget(
            _buildLocalizedApp(
              locale: Locale(code),
              textScale: 1.25,
              home: AiAssistantScreen(
                key: ValueKey('ai_screen_$code'),
                assistantService: service,
                localeController: ctrl,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(l10n.aiScreenTitle), findsOneWidget);
          expect(find.text(l10n.aiStatusOfflinePill), findsOneWidget);
          expect(find.text(l10n.aiWelcomeTitle), findsOneWidget);
          expect(find.text(l10n.aiChipSafetyScore), findsOneWidget);
          expect(find.text(l10n.aiChipSos), findsOneWidget);
          expect(find.text(l10n.aiChipNearbyHelp), findsOneWidget);
          expect(find.text(l10n.aiChipTips), findsOneWidget);
          expect(find.text(l10n.aiSendBtn), findsOneWidget);

          await tester.ensureVisible(find.byKey(const ValueKey('ai_chip_0')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('ai_chip_0')));
          await tester.pumpAndSettle();

          expect(capturedLanguageCode, code);
          expect(service.languageCode, code);
          expect(find.text(l10n.aiOfflineNotLiveBadge), findsOneWidget);
          expect(tester.takeException(), isNull);
        }

        // B. Live AI status pill localized in Kannada ('kn')
        final knL10n = lookupAppLocalizations(const Locale('kn'));
        final knCtrl = LocaleController();
        await knCtrl.setLanguage('kn');
        final onlineClient = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'online_ai_configured': true,
              'provider': 'gemini',
              'model': 'gemini-2.5-flash',
            }),
            200,
          );
        });
        await tester.pumpWidget(
          _buildLocalizedApp(
            locale: const Locale('kn'),
            textScale: 1.25,
            home: AiAssistantScreen(
              key: const ValueKey('ai_screen_kn'),
              assistantService: AiAssistantService(
                client: onlineClient,
                baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
              ),
              localeController: knCtrl,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(knL10n.aiStatusLivePill), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Switching language updates SettingsScreen and AiAssistantService live while keeping EN fallback intact',
      (WidgetTester tester) async {
        final ai = AiAssistantService(
          baseUrlOverride: 'http://127.0.0.1:8000/api/v1',
        );
        final ctrl = LocaleController(assistantService: ai);
        final enL10n = lookupAppLocalizations(const Locale('en'));
        final taL10n = lookupAppLocalizations(const Locale('ta'));

        await tester.pumpWidget(
          ListenableBuilder(
            listenable: ctrl,
            builder: (context, _) => _buildLocalizedApp(
              locale: ctrl.locale,
              home: SettingsScreen(
                localeController: ctrl,
                healthChecker: () async => {'success': true},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(enL10n.settingsSafetySectionTitle), findsOneWidget);
        expect(ai.languageCode, 'en');

        await tester.tap(find.byKey(const ValueKey('settings_language_card')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('language_option_ta')));
        await tester.pumpAndSettle();

        expect(ctrl.languageCode, 'ta');
        expect(ai.languageCode, 'ta');
        expect(find.text(taL10n.settingsSafetySectionTitle), findsOneWidget);
        expect(find.text(taL10n.settingsPracticeRowTitle), findsOneWidget);
      },
    );
  });
}
