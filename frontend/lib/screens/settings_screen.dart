// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';
import '../widgets/language_selector_sheet.dart';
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
  late final TextEditingController _backendUrlController;
  String? _backendUrlError;

  @override
  void initState() {
    super.initState();
    _backendUrlController = TextEditingController(text: ApiService.baseUrl);
    _fetchApiHealth();
  }

  @override
  void dispose() {
    _backendUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveAndTestBackendUrl() async {
    final raw = _backendUrlController.text.trim();
    final parsed = Uri.tryParse(raw);
    if (raw.isEmpty ||
        parsed == null ||
        !(parsed.scheme == 'http' || parsed.scheme == 'https') ||
        parsed.host.isEmpty) {
      setState(() {
        _backendUrlError =
            'Enter a valid URL (e.g. http://192.168.23.5:8000/api/v1)';
      });
      return;
    }
    setState(() => _backendUrlError = null);
    await ApiService.saveBaseUrlOverride(raw);
    _backendUrlController.text = ApiService.baseUrl;
    await _fetchApiHealth();
  }

  Future<void> _resetBackendUrl() async {
    setState(() => _backendUrlError = null);
    await ApiService.saveBaseUrlOverride(null);
    _backendUrlController.text = ApiService.baseUrl;
    await _fetchApiHealth();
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
                            const SizedBox(height: 8),
                            Text(
                              l10n.settingsEndpointLabel(
                                '${ApiService.baseUrl}/health/',
                              ),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              key: const ValueKey('settings_backend_url_field'),
                              controller: _backendUrlController,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: 'Backend API URL',
                                hintText: 'http://192.168.23.5:8000/api/v1',
                                errorText: _backendUrlError,
                                isDense: true,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ElevatedButton.icon(
                                  key: const ValueKey(
                                    'settings_save_backend_url_btn',
                                  ),
                                  onPressed: _isCheckingApi
                                      ? null
                                      : _saveAndTestBackendUrl,
                                  icon: const Icon(Icons.save_rounded, size: 17),
                                  label: const Text('Save & Test'),
                                ),
                                OutlinedButton.icon(
                                  key: const ValueKey(
                                    'settings_reset_backend_url_btn',
                                  ),
                                  onPressed:
                                      _isCheckingApi ? null : _resetBackendUrl,
                                  icon: const Icon(
                                    Icons.restart_alt_rounded,
                                    size: 17,
                                  ),
                                  label: const Text('Reset'),
                                ),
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
