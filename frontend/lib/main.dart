// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'screens/main_navigation.dart';
import 'screens/welcome_screen.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/developer_mode_service.dart';
import 'services/language_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.loadSavedBaseUrlOverride();
  await DeveloperModeService.instance.load();
  await LocaleController.instance.loadSavedLanguage();
  await AuthService.instance.restoreSession();
  runApp(SafeRouteApp(localeController: LocaleController.instance));
}

class SafeRouteApp extends StatelessWidget {
  final LocaleController? localeController;

  const SafeRouteApp({super.key, this.localeController});

  @override
  Widget build(BuildContext context) {
    final controller = localeController ?? LocaleController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (ctx) =>
              LocaleController.l10nOf(ctx, controller: controller).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: controller.locale,
          supportedLocales: LocaleController.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: AuthService.instance.isAuthenticated
              ? const MainNavigation()
              : WelcomeScreen(localeController: controller),
        );
      },
    );
  }
}
