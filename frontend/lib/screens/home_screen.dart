// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../services/ai_assistant_service.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';
import 'ai_assistant_screen.dart';
import 'main_navigation.dart';
import 'settings_screen.dart';
import 'user_guide_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateToTab;
  final Future<Map<String, dynamic>> Function()? healthChecker;
  final AiAssistantService? assistantService;

  const HomeScreen({
    super.key,
    this.onNavigateToTab,
    this.healthChecker,
    this.assistantService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isCheckingApi = true;
  bool _isBackendOnline = false;

  @override
  void initState() {
    super.initState();
    _checkBackendStatus();
  }

  Future<void> _checkBackendStatus() async {
    setState(() {
      _isCheckingApi = true;
    });
    final checker = widget.healthChecker ?? ApiService.checkHealth;
    final res = await checker();
    if (!mounted) return;
    setState(() {
      _isCheckingApi = false;
      _isBackendOnline = res['success'] == true;
    });
  }

  void _openSettings() {
    Navigator.push(
      context,
      safeFadeSlideRoute(const SettingsScreen()),
    );
  }

  void _openUserGuide() {
    Navigator.push(
      context,
      safeFadeSlideRoute(const UserGuideScreen()),
    );
  }

  void _openAiAssistant() {
    Navigator.push(
      context,
      safeFadeSlideRoute(
        AiAssistantScreen(assistantService: widget.assistantService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final apiStatusLabel = _isCheckingApi
        ? l10n.homeApiChecking
        : (_isBackendOnline ? l10n.homeApiConnected : l10n.homeApiOffline);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shield_rounded, color: AppTheme.accentTeal, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const ValueKey('home_guide_btn'),
            tooltip: l10n.homeGuideTooltip,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: _openUserGuide,
          ),
          IconButton(
            tooltip: l10n.homeAlertsTooltip,
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.homeNoActiveAlertsMsg),
                ),
              );
            },
          ),
          IconButton(
            key: const ValueKey('home_settings_btn'),
            tooltip: l10n.commonSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                  // 1. Greeting & Live Backend Status Pill
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListenableBuilder(
                              listenable: AuthService.instance,
                              builder: (context, _) {
                                final auth = AuthService.instance;
                                final firstName =
                                    auth.currentSession?.firstName ?? '';
                                final greeting = (auth.isAuthenticated &&
                                        firstName.isNotEmpty)
                                    ? 'Hello, $firstName 👋'
                                    : 'Hello, Guest 👋';
                                return Text(
                                  greeting,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryNavy,
                                    letterSpacing: -0.3,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.homeGreetingSubtitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: InkWell(
                          key: const ValueKey('home_api_status_pill'),
                          onTap: _isCheckingApi ? null : _checkBackendStatus,
                          borderRadius: BorderRadius.circular(20),
                          child: SafeStatusPill(
                            label: apiStatusLabel,
                            tone: _isCheckingApi
                                ? SafeStatusTone.neutral
                                : (_isBackendOnline
                                    ? SafeStatusTone.teal
                                    : SafeStatusTone.amber),
                            showDot: true,
                            maxLines: 2,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 2. Clean & Premium Emergency SOS Entry Card (Red reserved for SOS)
                  SafeSurfaceCard(
                    key: const ValueKey('home_sos_banner'),
                    backgroundColor: AppTheme.alertRedSurface,
                    borderColor: AppTheme.alertRed.withValues(alpha: 0.28),
                    padding: const EdgeInsets.all(16),
                    onTap: () => widget.onNavigateToTab?.call(2),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppTheme.alertRed,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.emergency_rounded,
                            color: AppTheme.surfaceWhite,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.homeSosTitle,
                                style: const TextStyle(
                                  color: AppTheme.alertRedText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                l10n.homeSosSubtitle,
                                style: const TextStyle(
                                  color: AppTheme.textDark,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppTheme.alertRedText,
                          size: 16,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Elevated Destination Search Launcher Card
                  SafeSurfaceCard(
                    key: const ValueKey('home_search_card'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    onTap: () => widget.onNavigateToTab?.call(1),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.accentTealSurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            color: AppTheme.accentTealDark,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.homeSearchTitle,
                                style: const TextStyle(
                                  color: AppTheme.primaryNavy,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.homeSearchSubtitle,
                                style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppTheme.accentTealDark,
                          size: 20,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 4. Honest Area Capabilities / Sample Overview Card (No fake live stats)
                  SafeSurfaceCard(
                    key: const ValueKey('home_safety_snapshot_card'),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SafeSectionHeader(
                          title: l10n.homeOverviewTitle,
                          trailing: SafeStatusPill(
                            label: l10n.homeOverviewBadge,
                            tone: SafeStatusTone.amber,
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.homeOverviewDesc,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final lightingTile = SafeMetricTile(
                              icon: Icons.lightbulb_outline_rounded,
                              label: l10n.homeMetricLightingLabel,
                              value: l10n.homeMetricLightingValue,
                              centered: true,
                            );
                            final helpTile = SafeMetricTile(
                              icon: Icons.local_police_outlined,
                              label: l10n.homeMetricHelpLabel,
                              value: l10n.homeMetricHelpValue,
                              centered: true,
                            );

                            if (constraints.maxWidth >= 440) {
                              return IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: lightingTile),
                                    const SizedBox(width: 8),
                                    Expanded(child: helpTile),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: SafeMetricTile(
                                        icon: Icons.report_problem_outlined,
                                        label: l10n.homeMetricReportsLabel,
                                        value: l10n.homeMetricReportsValue,
                                        accentColor: AppTheme.warningAmber,
                                        centered: true,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(child: lightingTile),
                                      const SizedBox(width: 8),
                                      Expanded(child: helpTile),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SafeMetricTile(
                                  icon: Icons.report_problem_outlined,
                                  label: l10n.homeMetricReportsLabel,
                                  value: l10n.homeMetricReportsValue,
                                  accentColor: AppTheme.warningAmber,
                                  centered: false,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 5. Quick Safety Features (Responsive rows prevent overflow on font scale)
                  SafeSectionHeader(
                    title: l10n.homeFeaturesTitle,
                    subtitle: l10n.homeFeaturesSubtitle,
                  ),
                  const SizedBox(height: 12),

                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _HomeFeatureCard(
                            icon: Icons.alt_route_rounded,
                            title: l10n.homeFeatureRoutesTitle,
                            subtitle: l10n.homeFeatureRoutesSub,
                            color: AppTheme.accentTeal,
                            onTap: () => widget.onNavigateToTab?.call(1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HomeFeatureCard(
                            icon: Icons.share_location_rounded,
                            title: l10n.homeFeatureSosTitle,
                            subtitle: l10n.homeFeatureSosSub,
                            color: AppTheme.alertRed,
                            onTap: () => widget.onNavigateToTab?.call(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _HomeFeatureCard(
                            icon: Icons.report_rounded,
                            title: l10n.homeFeatureReportsTitle,
                            subtitle: l10n.homeFeatureReportsSub,
                            color: AppTheme.warningAmber,
                            onTap: () {
                              final nav = MainNavigation.of(context);
                              if (nav != null) {
                                nav.openMapFeature('reports');
                              } else {
                                widget.onNavigateToTab?.call(1);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _HomeFeatureCard(
                            icon: Icons.local_hospital_rounded,
                            title: l10n.homeFeatureHelpTitle,
                            subtitle: l10n.homeFeatureHelpSub,
                            color: AppTheme.primaryNavy,
                            onTap: () {
                              final nav = MainNavigation.of(context);
                              if (nav != null) {
                                nav.openMapFeature('help_points');
                              } else {
                                widget.onNavigateToTab?.call(1);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 6. Interactive Beginner User Guide Launcher Card
                  SafeSurfaceCard(
                    key: const ValueKey('home_user_guide_card'),
                    padding: const EdgeInsets.all(15),
                    backgroundColor: AppTheme.surfaceWhite,
                    borderColor: AppTheme.accentTeal.withValues(alpha: 0.28),
                    onTap: _openUserGuide,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.accentTealSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AppTheme.accentTealDark,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.homeGuideCardTitle,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryNavy,
                                    ),
                                  ),
                                  SafeStatusPill(
                                    label: l10n.homeGuideCardBadge,
                                    tone: SafeStatusTone.teal,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                l10n.homeGuideCardSub,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppTheme.textMuted,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppTheme.accentTealDark,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 7. Safety Companion Tip Banner
                  SafeNoticeBanner(
                    title: l10n.homeTipTitle,
                    message: l10n.homeTipMessage,
                    tone: SafeNoticeTone.neutral,
                    icon: Icons.tips_and_updates_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
            ),
            // Dedicated non-overlapping Safety AI action dock
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              decoration: BoxDecoration(
                color: AppTheme.backgroundLight,
                border: Border(
                  top: BorderSide(
                    color: AppTheme.borderHairline.withValues(alpha: 0.7),
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FloatingActionButton.extended(
                      key: const ValueKey('home_ai_assistant_fab'),
                      heroTag: 'home_ai_assistant_fab',
                      tooltip: l10n.homeAiFabTooltip,
                      backgroundColor: AppTheme.primaryNavy,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      onPressed: _openAiAssistant,
                      icon: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppTheme.accentTeal,
                        size: 20,
                      ),
                      label: Text(
                        l10n.homeAiFabLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _HomeFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeSurfaceCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
