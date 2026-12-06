// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/developer_mode_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';
import '../widgets/language_selector_sheet.dart';
import 'developer_settings_screen.dart';
import 'satellite_poc_screen.dart';
import 'sos_practice_screen.dart';
import 'user_guide_screen.dart';

/// Holds session-scoped preview toggle values for the Settings screen
/// without claiming persistence or live sensor/routing hooks.
class SettingsPreviewState {
  static bool avoidDarkStreets = true;
  static bool requireConsentBeforeShare = true;
  static bool shakeShortcutPreview = false;
}

class SettingsScreen extends StatefulWidget {
  final Future<Map<String, dynamic>> Function()? healthChecker;
  final LocaleController? localeController;

  const SettingsScreen({
    super.key,
    this.healthChecker,
    this.localeController,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _avoidDarkStreets = SettingsPreviewState.avoidDarkStreets;
  bool _requireConsent = SettingsPreviewState.requireConsentBeforeShare;
  bool _shakeForSos = SettingsPreviewState.shakeShortcutPreview;

  bool _isCheckingApi = false;
  Map<String, dynamic>? _apiStatus;
  int _versionTapCount = 0;

  @override
  void initState() {
    super.initState();
    DeveloperModeService.instance.addListener(_onDeveloperModeChanged);
    _fetchApiHealth();
  }

  @override
  void dispose() {
    DeveloperModeService.instance.removeListener(_onDeveloperModeChanged);
    super.dispose();
  }

  void _onDeveloperModeChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _fetchApiHealth() async {
    setState(() => _isCheckingApi = true);
    final checker = widget.healthChecker ?? ApiService.checkHealth;
    final res = await checker();
    if (!mounted) return;
    setState(() {
      _isCheckingApi = false;
      _apiStatus = res;
    });
  }

  Future<void> _handleVersionTap() async {
    if (DeveloperModeService.instance.isEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Developer Mode is already enabled.')),
      );
      return;
    }
    _versionTapCount += 1;
    if (_versionTapCount >= 7) {
      _versionTapCount = 0;
      await DeveloperModeService.instance.setEnabled(true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Developer Mode enabled.'),
          backgroundColor: AppTheme.accentTealDark,
        ),
      );
      return;
    }
    if (_versionTapCount >= 5) {
      final remaining = 7 - _versionTapCount;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tap $remaining more ${remaining == 1 ? 'time' : 'times'} to enable Developer Mode.',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = _apiStatus?['success'] == true;
    final activeController =
        widget.localeController ?? LocaleController.instance;

    return ListenableBuilder(
      listenable: activeController,
      builder: (ctx, _) {
        final l10n = LocaleController.l10nOf(
          ctx,
          controller: activeController,
        );
        final currentLang = activeController.currentLanguage;

        return Scaffold(
          backgroundColor: AppTheme.backgroundLight,
          appBar: AppBar(
            title: Text(l10n.commonSettings),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Language & Region (Persistent selector shared with Welcome onboarding)
                      SafeSectionHeader(
                        title: l10n.languageAndRegionTitle,
                        subtitle: l10n.languageSectionSubtitle,
                      ),
                      const SizedBox(height: 10),
                      SafeSurfaceCard(
                        key: const ValueKey('settings_language_card'),
                        padding: EdgeInsets.zero,
                        onTap: () => showLanguageSelectorSheet(
                          ctx,
                          controller: activeController,
                        ),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.accentTeal.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.language_rounded,
                              color: AppTheme.accentTealDark,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            l10n.appLanguageLabel,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                          subtitle: Text(
                            currentLang.displayName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SafeStatusPill(
                                label: currentLang.shortBadge,
                                tone: SafeStatusTone.teal,
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 2. Safety Preferences (Honest UI Preview Disclosure)
                      SafeSectionHeader(
                        title: l10n.settingsSafetySectionTitle,
                        subtitle: l10n.settingsSafetySectionSub,
                      ),
                      const SizedBox(height: 10),
                      SafeSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SwitchListTile(
                              key: const ValueKey('settings_avoid_dark_switch'),
                              title: Text(
                                l10n.settingsAvoidDarkTitle,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              subtitle: Text(
                                l10n.settingsAvoidDarkSub,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              value: _avoidDarkStreets,
                              onChanged: (v) {
                                setState(() {
                                  _avoidDarkStreets = v;
                                  SettingsPreviewState.avoidDarkStreets = v;
                                });
                              },
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              key: const ValueKey('settings_consent_switch'),
                              title: Text(
                                l10n.settingsRequireConsentTitle,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              subtitle: Text(
                                l10n.settingsRequireConsentSub,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              value: _requireConsent,
                              onChanged: (v) {
                                setState(() {
                                  _requireConsent = v;
                                  SettingsPreviewState
                                      .requireConsentBeforeShare = v;
                                });
                              },
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              key: const ValueKey('settings_shake_switch'),
                              title: Text(
                                l10n.settingsShakeTitle,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              subtitle: Text(
                                l10n.settingsShakeSub,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              value: _shakeForSos,
                              onChanged: (v) {
                                setState(() {
                                  _shakeForSos = v;
                                  SettingsPreviewState.shakeShortcutPreview = v;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SafeNoticeBanner(
                        title: l10n.settingsScopeTitle,
                        message: l10n.settingsScopeMessage,
                        tone: SafeNoticeTone.neutral,
                      ),

                      const SizedBox(height: 24),

                      // 3. Backend Diagnostics
                      SafeSectionHeader(
                        title: l10n.settingsBackendSectionTitle,
                        subtitle: l10n.settingsBackendSectionSub,
                      ),
                      const SizedBox(height: 10),
                      SafeSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsApiStatusTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: AppTheme.primaryNavy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 165),
                                  child: SafeStatusPill(
                                    label: _isCheckingApi
                                        ? l10n.settingsStatusChecking
                                        : (isOnline
                                            ? l10n.settingsStatusOnline
                                            : l10n.settingsStatusOffline),
                                    tone: isOnline
                                        ? SafeStatusTone.teal
                                        : SafeStatusTone.amber,
                                    showDot: true,
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              key: const ValueKey(
                                'settings_test_connection_btn',
                              ),
                              onPressed:
                                  _isCheckingApi ? null : _fetchApiHealth,
                              icon: _isCheckingApi
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppTheme.accentTealDark,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.refresh_rounded,
                                      size: 17,
                                    ),
                              label: Text(
                                _isCheckingApi
                                    ? l10n.settingsCheckingBtn
                                    : l10n.settingsTestConnectionBtn,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 3b. Help & Safety Training (User Guide + SOS Practice Mode)
                      SafeSectionHeader(
                        title: l10n.settingsHelpSectionTitle,
                        subtitle: l10n.settingsHelpSectionSub,
                      ),
                      const SizedBox(height: 10),
                      SafeSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            ListTile(
                              key: const ValueKey('settings_user_guide_card'),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentTealSurface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  color: AppTheme.accentTealDark,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                l10n.settingsGuideRowTitle,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              subtitle: Text(
                                l10n.settingsGuideRowSub,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.textMuted,
                              ),
                              onTap: () {
                                Navigator.push(
                                  ctx,
                                  safeFadeSlideRoute(const UserGuideScreen()),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            ListTile(
                              key: const ValueKey('settings_sos_practice_row'),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.infoBlueSurface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
                                  color: AppTheme.infoBlue,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                l10n.settingsPracticeRowTitle,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              subtitle: Text(
                                l10n.settingsPracticeRowSub,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              trailing: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 130),
                                child: SafeStatusPill(
                                  label: l10n.settingsSimulationBadge,
                                  tone: SafeStatusTone.blue,
                                  maxLines: 2,
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  ctx,
                                  safeFadeSlideRoute(const SosPracticeScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 4. Experimental Labs (Isolated Satellite Map PoC preserved untouched)
                      SafeSectionHeader(
                        title: l10n.settingsLabsSectionTitle,
                        subtitle: l10n.settingsLabsSectionSub,
                      ),
                      const SizedBox(height: 10),
                      SafeSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.satellite_alt_rounded,
                                  color: AppTheme.accentTealDark,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.settingsSatelliteTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                      color: AppTheme.primaryNavy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 140),
                                  child: SafeStatusPill(
                                    label: l10n.settingsIsolatedBadge,
                                    tone: SafeStatusTone.neutral,
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.settingsSatelliteDesc,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              key: const ValueKey(
                                'settings_open_satellite_poc_btn',
                              ),
                              onPressed: () {
                                Navigator.push(
                                  ctx,
                                  safeFadeSlideRoute(
                                    const SatellitePocScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.map_rounded, size: 17),
                              label: Text(l10n.settingsSatelliteBtn),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      SafeNoticeBanner(
                        title: l10n.settingsPrivacyTitle,
                        message: l10n.settingsPrivacyMessage,
                        tone: SafeNoticeTone.info,
                      ),

                      if (DeveloperModeService.instance.isEnabled) ...[
                        const SizedBox(height: 20),
                        SafeSurfaceCard(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            key: const ValueKey(
                              'settings_developer_options_tile',
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryNavy.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.developer_mode_rounded,
                                color: AppTheme.primaryNavy,
                                size: 20,
                              ),
                            ),
                            title: const Text(
                              'Developer Settings',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                            subtitle: const Text(
                              'Configure custom backend API URL & connection diagnostics',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppTheme.textMuted,
                            ),
                            onTap: () async {
                              await Navigator.push(
                                ctx,
                                safeFadeSlideRoute(
                                  DeveloperSettingsScreen(
                                    healthChecker: widget.healthChecker,
                                  ),
                                ),
                              );
                              if (mounted) {
                                _fetchApiHealth();
                              }
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      SafeSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          key: const ValueKey('settings_app_version_tile'),
                          leading: const Icon(
                            Icons.info_outline_rounded,
                            color: AppTheme.textMuted,
                            size: 20,
                          ),
                          title: const Text(
                            'App Version',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                          subtitle: const Text(
                            'SafeRoute v1.0.0 (1)',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          onTap: _handleVersionTap,
                        ),
                      ),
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
