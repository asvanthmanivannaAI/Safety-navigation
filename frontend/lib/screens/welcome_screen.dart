// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/emergency_contacts_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';
import '../widgets/language_selector_sheet.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'main_navigation.dart';

class WelcomeScreen extends StatelessWidget {
  final LocaleController? localeController;

  const WelcomeScreen({super.key, this.localeController});

  @override
  Widget build(BuildContext context) {
    final activeCtrl = localeController ?? LocaleController.instance;

    return ListenableBuilder(
      listenable: activeCtrl,
      builder: (ctx, _) {
        final l10n = LocaleController.l10nOf(ctx, controller: activeCtrl);
        final highlights = [
          (
            icon: Icons.alt_route_rounded,
            color: AppTheme.accentTeal,
            title: l10n.welcomeFeature1Title,
            description: l10n.welcomeFeature1Desc,
          ),
          (
            icon: Icons.emergency_rounded,
            color: AppTheme.alertRed,
            title: l10n.welcomeFeature2Title,
            description: l10n.welcomeFeature2Desc,
          ),
          (
            icon: Icons.local_police_rounded,
            color: AppTheme.primaryNavy,
            title: l10n.welcomeFeature3Title,
            description: l10n.welcomeFeature3Desc,
          ),
        ];

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Bar: Brand context on left + active language selector on right
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: SafeStatusPill(
                              label: l10n.welcomePill,
                              tone: SafeStatusTone.teal,
                              icon: Icons.verified_user_outlined,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Onboarding language selector
                          Semantics(
                            button: true,
                            label: l10n.languageChangeButtonTooltip,
                            child: Material(
                              key: const ValueKey('welcome_language_slot'),
                              color: AppTheme.surfaceWhite,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: const BorderSide(
                                  color: AppTheme.borderHairline,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => showLanguageSelectorSheet(
                                  ctx,
                                  controller: activeCtrl,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.language_rounded,
                                        size: 15,
                                        color: AppTheme.accentTealDark,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        activeCtrl.currentLanguage.shortBadge,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryNavy,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 15,
                                        color: AppTheme.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // Hero Brand Emblem & Headings
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.accentTeal.withValues(alpha: 0.25),
                              width: 2,
                            ),
                            boxShadow: AppTheme.subtleCardShadow,
                          ),
                          child: Center(
                            child: Container(
                              width: 66,
                              height: 66,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.primaryNavy,
                                    AppTheme.accentTeal,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.shield_rounded,
                                size: 36,
                                color: AppTheme.surfaceWhite,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        l10n.appTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNavy,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.welcomeHeroSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accentTealDark,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),

                      SafeSurfaceCard(
                        elevated: false,
                        backgroundColor: AppTheme.surfaceWhite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Text(
                          l10n.welcomeTagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 13.5,
                            color: AppTheme.textMuted,
                            height: 1.35,
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Feature Highlights
                      ...highlights.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SafeSurfaceCard(
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: item.color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.radiusControl,
                                    ),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    color: item.color,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primaryNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.description,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textMuted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Primary & Secondary CTAs
                      ElevatedButton(
                        key: const ValueKey('welcome_get_started_btn'),
                        onPressed: () {
                          Navigator.push(
                            ctx,
                            safeFadeSlideRoute(const RegisterScreen()),
                          );
                        },
                        child: Text(l10n.welcomeGetStarted),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const ValueKey('welcome_login_btn'),
                        onPressed: () {
                          Navigator.push(
                            ctx,
                            safeFadeSlideRoute(const LoginScreen()),
                          );
                        },
                        child: Text(l10n.welcomeAlreadyAccount),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        key: const ValueKey('welcome_guest_btn'),
                        onPressed: () {
                          if (AuthService.instance.currentSession != null) {
                            AuthService.instance.clearSession();
                            unawaited(AuthService.instance.logout());
                          }
                          unawaited(
                            EmergencyContactsService.instance.setAuthContext(
                              userId: null,
                              isOfflineDemo: false,
                              syncFromBackend: false,
                            ),
                          );
                          Navigator.pushReplacement(
                            ctx,
                            safeFadeSlideRoute(const MainNavigation()),
                          );
                        },
                        child: Text(
                          l10n.welcomeExploreGuest,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.accentTealDark,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
