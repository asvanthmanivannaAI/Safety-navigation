// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:saferoute_app/l10n/app_localizations.dart';
import 'package:saferoute_app/main.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/settings_screen.dart';
import 'package:saferoute_app/services/ai_assistant_service.dart';
import 'package:saferoute_app/services/language_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocaleController.instance.resetForTest();
  });

  group('LocaleController unit & persistence tests', () {
    test('defaults to English and recognizes all six supported locales', () async {
      final ai = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
      final controller = LocaleController(assistantService: ai);

      expect(controller.languageCode, 'en');
      expect(controller.locale, const Locale('en'));
      expect(ai.languageCode, 'en');
      expect(LocaleController.supportedCodes, {'en', 'ta', 'hi', 'te', 'ml', 'kn'});
      expect(LocaleController.supportedLocales.length, 6);

      await controller.loadSavedLanguage();
      expect(controller.languageCode, 'en');
      expect(controller.hasLoaded, isTrue);

      for (final code in ['en', 'ta', 'hi', 'te', 'ml', 'kn']) {
        expect(AppLocalizations.delegate.isSupported(Locale(code)), isTrue);
        final loc = lookupAppLocalizations(Locale(code));
        expect(loc.languageAndRegionTitle, isNotEmpty);
        expect(loc.appLanguageLabel, isNotEmpty);
        expect(loc.languageActiveBadge, isNotEmpty);
      }
    });

    test('rejects invalid language codes and falls back cleanly on corrupt storage', () async {
      SharedPreferences.setMockInitialValues({
        LocaleController.storageKey: 'fr_invalid',
      });
      final ai = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
      final controller = LocaleController(assistantService: ai);

      await controller.loadSavedLanguage();
      expect(controller.languageCode, 'en');
      expect(ai.languageCode, 'en');

      expect(await controller.setLanguage('fr'), isFalse);
      expect(await controller.setLanguage('   '), isFalse);
      expect(await controller.setLanguage('de-DE'), isFalse);
      expect(controller.languageCode, 'en');
    });

    test('persists, restores, and syncs all six languages to AI service across restarts', () async {
      for (final code in ['en', 'ta', 'hi', 'te', 'ml', 'kn']) {
        SharedPreferences.setMockInitialValues({});
        final aiFirst = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
        final firstRun = LocaleController(assistantService: aiFirst);

        final accepted = await firstRun.setLanguage(code);
        expect(accepted, isTrue);
        expect(firstRun.languageCode, code);
        expect(aiFirst.languageCode, code);

        // Simulate cold restart with a fresh LocaleController + AiAssistantService
        final aiRestart = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
        final secondRun = LocaleController(assistantService: aiRestart);
        await secondRun.loadSavedLanguage();
        expect(secondRun.languageCode, code);
        expect(secondRun.locale, Locale(code));
        expect(aiRestart.languageCode, code);
      }
    });

    test('handles SharedPreferences storage errors safely without crashing', () async {
      final ai = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
      final controller = LocaleController(
        prefsLoader: () async => throw Exception('Disk error'),
        assistantService: ai,
      );

      await controller.loadSavedLanguage();
      expect(controller.languageCode, 'en');

      final switched = await controller.setLanguage('ml');
      expect(switched, isTrue);
      expect(controller.languageCode, 'ml');
      expect(ai.languageCode, 'ml');
    });
  });

  group('Welcome, Settings & Navigation integration widget tests', () {
    testWidgets('WelcomeScreen language selector displays all 6 options and switches locale live', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ai = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
      final controller = LocaleController(assistantService: ai);

      await tester.pumpWidget(SafeRouteApp(localeController: controller));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('welcome_language_slot')), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('welcome_language_slot')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('language_selector_sheet')), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('தமிழ் (Tamil)'), findsOneWidget);
      expect(find.text('हिन्दी (Hindi)'), findsOneWidget);
      expect(find.text('తెలుగు (Telugu)'), findsOneWidget);
      expect(find.text('മലയാളം (Malayalam)'), findsOneWidget);
      expect(find.text('ಕನ್ನಡ (Kannada)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('language_option_ta')));
      await tester.pumpAndSettle();

      expect(controller.languageCode, 'ta');
      expect(ai.languageCode, 'ta');
      expect(find.text('TA'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SettingsScreen language selector switches locale live without restarting', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ai = AiAssistantService(baseUrlOverride: 'http://127.0.0.1:8000/api/v1');
      final controller = LocaleController(assistantService: ai);

      await tester.pumpWidget(
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              locale: controller.locale,
              supportedLocales: LocaleController.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: SettingsScreen(
                localeController: controller,
                healthChecker: () async => {'success': true, 'data': {}},
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Language & Region'), findsOneWidget);
      expect(find.text('App Language'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings_language_card')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language_option_hi')));
      await tester.pumpAndSettle();

      expect(controller.languageCode, 'hi');
      expect(ai.languageCode, 'hi');
      expect(find.text('भाषा और क्षेत्र'), findsOneWidget);
      expect(find.text('ऐप की भाषा'), findsOneWidget);
      expect(find.text('हिन्दी (Hindi)'), findsOneWidget);
      expect(find.text('HI'), findsOneWidget);

      // Existing 4 navigation tabs remain intact when MainNavigation runs under updated locale
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          locale: controller.locale,
          supportedLocales: LocaleController.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const MainNavigation(),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('main_bottom_navigation')), findsOneWidget);
      final hi = lookupAppLocalizations(const Locale('hi'));
      expect(find.text(hi.navHome), findsOneWidget);
      expect(find.text(hi.navMap), findsOneWidget);
      expect(find.text(hi.navSos), findsOneWidget);
      expect(find.text(hi.navProfile), findsOneWidget);
    });
  });
}
