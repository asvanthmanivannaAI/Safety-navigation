// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../l10n/l10n_helpers.dart';
import '../services/language_service.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../services/auth_service.dart';
import '../services/emergency_contacts_service.dart';
import '../services/location_service.dart';
import '../services/sos_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_trusted_contact_dialog.dart';
import '../widgets/common/safe_common_widgets.dart';
import 'sos_practice_screen.dart';

String _resolveSosUserName() {
  final auth = AuthService.instance;
  final fullName = auth.currentSession?.fullName.trim() ?? '';
  if (auth.isAuthenticated && fullName.isNotEmpty) {
    return fullName;
  }
  return 'SafeRoute User';
}

class SosScreen extends StatefulWidget {
  final EmergencyContactsService? contactsService;
  final Future<LocationResult> Function()? locationFetcher;
  final http.Client? httpClient;
  final Future<bool> Function(List<EmergencyContact>, String)? smsLauncher;
  final Future<bool> Function(String)? shareLauncher;
  final Future<bool> Function(String)? dialerLauncher;

  const SosScreen({
    super.key,
    this.contactsService,
    this.locationFetcher,
    this.httpClient,
    this.smsLauncher,
    this.shareLauncher,
    this.dialerLauncher,
  });

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  late final EmergencyContactsService _contactsService;

  bool _sirenActive = false;
  bool _includeGpsByDefault = true;
  bool _isAcquiringLocation = false;
  bool _isDispatching = false;
  bool _activationCancelled = false;
  bool _triggerPressed = false;

  SosAlertState? _activeAlert;
  String? _lastLocationError;

  @override
  void initState() {
    super.initState();
    _contactsService =
        widget.contactsService ?? EmergencyContactsService.instance;
    _contactsService.addListener(_onContactsUpdated);
    _contactsService.ensureLoaded();
  }

  @override
  void dispose() {
    _contactsService.removeListener(_onContactsUpdated);
    super.dispose();
  }

  void _onContactsUpdated() {
    if (mounted) setState(() {});
  }

  /// Starts the Stage 8 SOS flow: validates contacts, acquires GPS only on activation,
  /// and asks for explicit confirmation before preparing/sharing any alert.
  Future<void> _startSosActivationFlow() async {
    if (_isAcquiringLocation || _isDispatching) return;
    final l10n = LocaleController.l10nOf(context);

    final selectedContacts = _contactsService.selectedContacts;
    if (selectedContacts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sosNeedContactSnack),
          backgroundColor: AppTheme.alertRed,
        ),
      );
      return;
    }

    setState(() {
      _isAcquiringLocation = true;
      _activationCancelled = false;
      _lastLocationError = null;
    });

    LocationResult gpsResult;
    try {
      final fetcher = widget.locationFetcher ?? SosService.acquireSosLocation;
      gpsResult = await fetcher();
    } catch (e) {
      gpsResult = LocationResult.failure(
        'Unexpected GPS acquisition error: $e',
        LocationErrorType.unknown,
      );
    }

    if (!mounted) return;

    // Respect cancellation if user cancelled while GPS was resolving
    if (_activationCancelled) {
      setState(() => _isAcquiringLocation = false);
      return;
    }

    setState(() {
      _isAcquiringLocation = false;
      _lastLocationError = gpsResult.success ? null : gpsResult.errorMessage;
    });

    await _showExplicitConsentDialog(gpsResult, selectedContacts);
  }

  /// Cancels an in-progress GPS/pending SOS activation before dispatch.
  void _cancelPendingActivation() {
    final l10n = LocaleController.l10nOf(context);
    setState(() {
      _activationCancelled = true;
      _isAcquiringLocation = false;
      _isDispatching = false;
      _sirenActive = false;
      _activeAlert = SosAlertState(
        status: SosStatus.cancelled,
        statusLabel: l10n.sosStatusLabelCancelled,
        includeLocation: false,
        preparedMessage: '',
        selectedContacts: _contactsService.selectedContacts,
        contactStatuses: const [],
        honestNotice: l10n.sosCancelledNotice,
        timestamp: DateTime.now(),
      );
    });
  }

  /// Displays explicit permission & confirmation dialog before sharing location or preparing alert.
  Future<void> _showExplicitConsentDialog(
    LocationResult initialGps,
    List<EmergencyContact> initialContacts,
  ) async {
    if (!mounted) return;

    final result = await showDialog<_ExplicitConsentResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ExplicitConsentSosDialog(
        initialGps: initialGps,
        initialContacts: initialContacts,
        includeGpsByDefault: _includeGpsByDefault,
        locationFetcher:
            widget.locationFetcher ?? SosService.acquireSosLocation,
      ),
    );

    if (!mounted) return;
    final l10n = LocaleController.l10nOf(context);

    if (result == null || !result.confirmed) {
      setState(() {
        _sirenActive = false;
        _activeAlert = SosAlertState(
          status: SosStatus.cancelled,
          statusLabel: l10n.sosStatusLabelCancelled,
          includeLocation: false,
          preparedMessage: '',
          selectedContacts: initialContacts,
          contactStatuses: const [],
          honestNotice: l10n.sosCancelledBeforeConfirmNotice,
          timestamp: DateTime.now(),
        );
      });
      return;
    }

    await _dispatchConfirmedSos(
      location: result.location,
      accuracyMeters: result.accuracyMeters,
      includeLocation: result.includeLocation && result.location != null,
      contacts: initialContacts,
      customNote: result.customNote,
    );
  }

  Future<void> _dispatchConfirmedSos({
    required LatLng? location,
    double? accuracyMeters,
    required bool includeLocation,
    required List<EmergencyContact> contacts,
    String? customNote,
  }) async {
    final l10n = LocaleController.l10nOf(context);
    setState(() {
      _isDispatching = true;
      _activeAlert = SosAlertState(
        status: SosStatus.pending,
        statusLabel: l10n.sosStatusLabelPending,
        includeLocation: includeLocation,
        location: location,
        accuracyMeters: accuracyMeters,
        googleMapsLink: (includeLocation && location != null)
            ? SosService.buildGoogleMapsLink(location)
            : null,
        preparedMessage: SosService.buildSosMessage(
          userName: _resolveSosUserName(),
          location: location,
          includeLocation: includeLocation,
          customNote: customNote,
          languageCode: l10n.localeName,
        ),
        selectedContacts: contacts,
        contactStatuses: const [],
        honestNotice: l10n.sosPreparingBackendNotice,
        timestamp: DateTime.now(),
      );
    });

    try {
      final result = await SosService.triggerSosAlert(
        userName: _resolveSosUserName(),
        location: location,
        accuracyMeters: accuracyMeters,
        includeLocation: includeLocation,
        contacts: contacts,
        customNote: customNote,
        explicitConsentConfirmed: true,
        client: widget.httpClient,
        languageCode: l10n.localeName,
      );
      if (!mounted) return;
      setState(() {
        _isDispatching = false;
        _activeAlert = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDispatching = false;
        _activeAlert = _activeAlert?.copyWith(
          status: SosStatus.failed,
          statusLabel: l10n.sosStatusLabelFailedLocal,
          errorDetails: e.toString(),
          honestNotice: l10n.sosNoticeFailedLocal(e.toString()),
        );
      });
    }
  }

  Future<void> _stopOrCancelActiveAlert() async {
    final current = _activeAlert;
    if (current == null) return;
    final l10n = LocaleController.l10nOf(context);

    final updated = await SosService.cancelOrStopAlert(
      current: current,
      stop: current.status != SosStatus.pending,
      client: widget.httpClient,
      languageCode: l10n.localeName,
    );

    if (!mounted) return;
    setState(() {
      _sirenActive = false;
      _isAcquiringLocation = false;
      _isDispatching = false;
      _activeAlert = updated;
    });
  }

  Future<void> _handleDeviceSmsHandoff() async {
    final alert = _activeAlert;
    if (alert == null) return;
    final l10n = LocaleController.l10nOf(context);

    final launcher = widget.smsLauncher ?? SosService.openDeviceSmsApp;
    final opened =
        await launcher(alert.selectedContacts, alert.preparedMessage);
    if (!mounted) return;

    if (opened) {
      final updated = await SosService.recordDeviceHandoff(
        current: alert,
        channel: 'Device SMS',
        client: widget.httpClient,
        languageCode: l10n.localeName,
      );
      if (mounted) {
        setState(() => _activeAlert = updated);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sosNoSmsSnack),
        ),
      );
    }
  }

  Future<void> _handleDeviceShareHandoff() async {
    final alert = _activeAlert;
    if (alert == null) return;
    final l10n = LocaleController.l10nOf(context);

    final launcher = widget.shareLauncher ?? SosService.openDeviceShareSheet;
    final opened = await launcher(alert.preparedMessage);
    if (!mounted) return;

    if (opened) {
      final updated = await SosService.recordDeviceHandoff(
        current: alert,
        channel: 'Device Share Sheet',
        client: widget.httpClient,
        languageCode: l10n.localeName,
      );
      if (mounted) {
        setState(() => _activeAlert = updated);
      }
    } else {
      await _copyPreparedMessage();
    }
  }

  Future<void> _copyPreparedMessage() async {
    final alert = _activeAlert;
    if (alert == null || alert.preparedMessage.isEmpty) return;
    final l10n = LocaleController.l10nOf(context);

    await Clipboard.setData(ClipboardData(text: alert.preparedMessage));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.sosCopiedSnack),
      ),
    );
  }

  Future<void> _confirmAndOpenHotlineDialer(
    String number,
    String label,
  ) async {
    final l10n = LocaleController.l10nOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.call_rounded, color: AppTheme.alertRed),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.sosDialerTitle(number, label),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.sosDialerBody(number),
          style: const TextStyle(
            fontSize: 13.5,
            color: AppTheme.textDark,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.alertRed),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.call_rounded, size: 16),
            label: Text(l10n.sosDialerOpenBtn),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final launcher = widget.dialerLauncher ?? SosService.openPhoneDialer;
    final launched = await launcher(number);
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.sosDialerFailedSnack(number)),
        ),
      );
    }
  }

  void _showAddContactDialog() {
    showDialog<void>(
      context: context,
      builder: (_) =>
          AddTrustedContactDialog(contactsService: _contactsService),
    );
  }

  SafeStatusTone _toneForStatus(SosStatus status) {
    switch (status) {
      case SosStatus.idle:
        return SafeStatusTone.teal;
      case SosStatus.pending:
      case SosStatus.demoOnly:
        return SafeStatusTone.amber;
      case SosStatus.sent:
        return SafeStatusTone.blue;
      case SosStatus.failed:
        return SafeStatusTone.red;
      case SosStatus.cancelled:
      case SosStatus.stopped:
        return SafeStatusTone.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final allContacts = _contactsService.contacts;
    final selectedContacts = _contactsService.selectedContacts;
    final currentStatus = _isAcquiringLocation || _isDispatching
        ? SosStatus.pending
        : (_activeAlert?.status ?? SosStatus.idle);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emergency_rounded,
              color: AppTheme.alertRed,
              size: 22,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.sosAppBarTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Clean Top Status & Privacy Card
                  _buildTopStatusBanner(currentStatus, selectedContacts.length),

                  const SizedBox(height: 16),

                  // 2. Pending GPS Acquisition Progress with Immediate Cancel
                  if (_isAcquiringLocation) ...[
                    _buildPendingGpsCard(),
                    const SizedBox(height: 16),
                  ],

                  // 3. Prominent Clean & Premium SOS Trigger Card
                  _buildSosHeroCard(),

                  const SizedBox(height: 14),

                  // 3b. Clearly Separated Practice SOS Card (Calm Blue/Teal — never emergency red)
                  _buildPracticeSosCard(),

                  const SizedBox(height: 20),

                  // 4. Active / Latest SOS Alert Result Card (Honest DEMO ONLY + Handoff + Stop)
                  if (_activeAlert != null &&
                      _activeAlert!.status != SosStatus.idle) ...[
                    _buildAlertStatusCard(_activeAlert!),
                    const SizedBox(height: 20),
                  ],

                  // 5. Trusted Emergency Contacts Selection & Management
                  _buildContactsManagementCard(allContacts, selectedContacts),

                  const SizedBox(height: 20),

                  // 6. Safety Preferences & Siren Deterrent Controls
                  _buildPreferencesCard(),

                  const SizedBox(height: 22),

                  // 7. National Emergency Hotlines (Confirmed Manual Dialer Only)
                  SafeSectionHeader(
                    title: l10n.sosHotlinesTitle,
                    subtitle: l10n.sosHotlinesSub,
                  ),
                  const SizedBox(height: 10),

                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHotlineCard(
                          '112',
                          l10n.sosHotlineEmergency,
                          Icons.local_police_rounded,
                          AppTheme.alertRed,
                        ),
                        const SizedBox(width: 10),
                        _buildHotlineCard(
                          '1091',
                          l10n.sosHotlineWomen,
                          Icons.support_agent_rounded,
                          const Color(0xFF7209B7),
                        ),
                        const SizedBox(width: 10),
                        _buildHotlineCard(
                          '108',
                          l10n.sosHotlineAmbulance,
                          Icons.medical_services_rounded,
                          AppTheme.accentTealDark,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  SafeNoticeBanner(
                    title: l10n.sosSafeguardsTitle,
                    message: l10n.sosSafeguardsBody,
                    tone: SafeNoticeTone.neutral,
                    icon: Icons.verified_user_outlined,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopStatusBanner(SosStatus status, int selectedCount) {
    final l10n = LocaleController.l10nOf(context);
    final subtitleText = l10n.sosBannerSubtitleLabel(status, selectedCount);

    return SafeSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SafeStatusPill(
                label: l10n.sosStatusBadgeLabel(status),
                tone: _toneForStatus(status),
                icon: status.icon,
                maxLines: 2,
              ),
              if (_sirenActive)
                SafeStatusPill(
                  label: l10n.sosSirenArmed,
                  tone: SafeStatusTone.red,
                  showDot: true,
                  maxLines: 2,
                ),
              if (_lastLocationError != null)
                SafeStatusPill(
                  label: l10n.sosGpsWarningBadge,
                  tone: SafeStatusTone.red,
                  icon: Icons.gps_off_rounded,
                  maxLines: 2,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitleText,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textDark,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSosHeroCard() {
    final l10n = LocaleController.l10nOf(context);
    final isBusy = _isAcquiringLocation || _isDispatching;

    return SafeSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        children: [
          Text(
            l10n.sosHeroTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.sosHeroSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            button: true,
            label: l10n.sosTriggerSemantics,
            child: GestureDetector(
              key: const ValueKey('sos_trigger_button'),
              onTapDown: (_) => setState(() => _triggerPressed = true),
              onTapCancel: () => setState(() => _triggerPressed = false),
              onTapUp: (_) => setState(() => _triggerPressed = false),
              onTap: _startSosActivationFlow,
              child: AnimatedScale(
                scale: _triggerPressed ? 0.96 : 1.0,
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 212,
                  height: 212,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.alertRed.withValues(
                      alpha: isBusy ? 0.16 : 0.09,
                    ),
                    border: Border.all(
                      color: AppTheme.alertRed.withValues(
                        alpha: isBusy ? 0.45 : 0.22,
                      ),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 176,
                      height: 176,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFF04452),
                            AppTheme.alertRed,
                            Color(0xFFC81E2B),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.alertRed.withValues(alpha: 0.32),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 152,
                          height: 152,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                              width: 2.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isBusy)
                                const SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.touch_app_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              const SizedBox(height: 6),
                              const Text(
                                'SOS',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.0,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  _isAcquiringLocation
                                      ? l10n.sosTriggerAcquiringGps
                                      : (_isDispatching
                                          ? l10n.sosTriggerPreparing
                                          : l10n.sosTapForHelpBadge),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPracticeSosCard() {
    final l10n = LocaleController.l10nOf(context);
    return SafeSurfaceCard(
      key: const ValueKey('sos_practice_card'),
      padding: const EdgeInsets.all(15),
      backgroundColor: AppTheme.infoBlueSurface,
      borderColor: AppTheme.infoBlue.withValues(alpha: 0.28),
      elevated: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.surfaceWhite,
                child: Icon(
                  Icons.school_rounded,
                  color: AppTheme.infoBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.sosPracticeCardTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: SafeStatusPill(
                  label: l10n.sosPracticeBadge,
                  tone: SafeStatusTone.blue,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.sosPracticeCardDesc,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textDark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('sos_practice_btn'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryNavy,
              backgroundColor: AppTheme.surfaceWhite,
              side: BorderSide(
                color: AppTheme.accentTeal.withValues(alpha: 0.6),
                width: 1.4,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                safeFadeSlideRoute(const SosPracticeScreen()),
              );
            },
            icon: const Icon(
              Icons.play_circle_outline_rounded,
              color: AppTheme.accentTealDark,
              size: 19,
            ),
            label: Text(l10n.sosStartPracticeBtn),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingGpsCard() {
    final l10n = LocaleController.l10nOf(context);
    return SafeSurfaceCard(
      backgroundColor: AppTheme.warningAmberSurface,
      borderColor: AppTheme.warningAmber.withValues(alpha: 0.45),
      elevated: false,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppTheme.warningAmber,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.sosPendingGpsCard,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.warningAmberText,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('sos_cancel_pending_btn'),
            onPressed: _cancelPendingActivation,
            child: Text(
              l10n.commonCancel,
              style: const TextStyle(
                color: AppTheme.alertRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertStatusCard(SosAlertState alert) {
    final l10n = LocaleController.l10nOf(context);
    final isActionable = alert.status == SosStatus.demoOnly ||
        alert.status == SosStatus.failed ||
        alert.status == SosStatus.sent ||
        alert.status == SosStatus.pending;

    return SafeSurfaceCard(
      key: const ValueKey('sos_active_status_card'),
      borderColor: alert.status.badgeColor.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + Status Badge
          Row(
            children: [
              Icon(
                alert.status.icon,
                color: alert.status.badgeColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.statusLabel,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: alert.status.badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: SafeStatusPill(
                  label: l10n.sosStatusBadgeLabel(alert.status),
                  tone: _toneForStatus(alert.status),
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Honest Notice Banner
          SafeNoticeBanner(
            message: alert.honestNotice,
            tone: alert.status == SosStatus.failed
                ? SafeNoticeTone.danger
                : (alert.status == SosStatus.demoOnly
                    ? SafeNoticeTone.warning
                    : SafeNoticeTone.neutral),
          ),

          if (alert.preparedMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.sosPreparedMessageHeading,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                border: Border.all(color: AppTheme.borderHairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.preparedMessage,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.primaryNavy,
                      height: 1.4,
                    ),
                  ),
                  if (alert.googleMapsLink != null) ...[
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () =>
                          SosService.openGoogleMapsLink(alert.googleMapsLink!),
                      child: Text(
                        l10n.sosOpenMapLinkLabel(alert.googleMapsLink!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.accentTealDark,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (alert.contactStatuses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.sosContactStatusesHeading,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            ...alert.contactStatuses.map(
              (cs) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(cs.status.icon, size: 15, color: cs.status.badgeColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${cs.contactName} (${cs.phone})',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.sosStatusBadgeLabel(cs.status),
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.status.badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (isActionable) ...[
            const Divider(height: 22),
            Text(
              l10n.sosHandoffSectionHeading,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  key: const ValueKey('sos_device_sms_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentTeal,
                  ),
                  onPressed: _handleDeviceSmsHandoff,
                  icon: const Icon(Icons.sms_outlined, size: 17),
                  label: Text(
                    l10n.sosOpenSmsBtn,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('sos_device_share_btn'),
                  onPressed: _handleDeviceShareHandoff,
                  icon: const Icon(Icons.share_rounded, size: 17),
                  label: Text(
                    l10n.sosShareAppsBtn,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('sos_copy_btn'),
                  onPressed: _copyPreparedMessage,
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: Text(
                    l10n.sosCopyAlertBtn,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('sos_stop_alert_btn'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.alertRed,
                  side: const BorderSide(color: AppTheme.alertRed, width: 1.5),
                ),
                onPressed: _stopOrCancelActiveAlert,
                icon: const Icon(Icons.stop_circle_outlined, size: 18),
                label: Text(
                  l10n.sosStopCancelBtn,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactsManagementCard(
    List<EmergencyContact> allContacts,
    List<EmergencyContact> selectedContacts,
  ) {
    final l10n = LocaleController.l10nOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeSectionHeader(
          title: l10n.sosContactsTitle,
          subtitle: selectedContacts.isEmpty
              ? l10n.sosContactsAddFirstSub
              : l10n.sosContactsSelectedSub(
                  selectedContacts.length,
                  allContacts.length,
                ),
          trailing: TextButton.icon(
            key: const ValueKey('sos_add_contact_btn'),
            onPressed: _showAddContactDialog,
            icon: const Icon(
              Icons.person_add_alt_1_rounded,
              size: 18,
              color: AppTheme.accentTealDark,
            ),
            label: Text(
              l10n.sosAddBtn,
              style: const TextStyle(
                color: AppTheme.accentTealDark,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SafeSurfaceCard(
          padding: EdgeInsets.zero,
          child: allContacts.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.sosNoContactsBanner,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.alertRedText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (int i = 0; i < allContacts.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      CheckboxListTile(
                        key: ValueKey('sos_contact_tile_${allContacts[i].id}'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppTheme.accentTeal,
                        value: allContacts[i].isSelected,
                        onChanged: (_) => _contactsService
                            .toggleSelection(allContacts[i].id),
                        title: Text(
                          allContacts[i].name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        subtitle: Text(
                          '${allContacts[i].phone} • ${allContacts[i].relation}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        secondary: IconButton(
                          tooltip: LocaleController.l10nOf(context)
                              .profileRemoveContactTooltip,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppTheme.textMuted,
                          ),
                          onPressed: () => _contactsService
                              .removeContact(allContacts[i].id),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildPreferencesCard() {
    final l10n = LocaleController.l10nOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeSectionHeader(
          title: l10n.sosOptionsTitle,
        ),
        const SizedBox(height: 10),
        SafeSurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                key: const ValueKey('sos_siren_switch'),
                title: Text(
                  l10n.sosSirenToggleTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                subtitle: Text(
                  l10n.sosSirenToggleSub,
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                ),
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.alertRedSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _sirenActive
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    color: AppTheme.alertRed,
                    size: 20,
                  ),
                ),
                thumbColor: const WidgetStatePropertyAll(AppTheme.surfaceWhite),
                trackColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return AppTheme.alertRed;
                  }
                  return const Color(0xFFCBD5E1);
                }),
                value: _sirenActive,
                onChanged: (val) {
                  setState(() => _sirenActive = val);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        val
                            ? l10n.sosSirenActivatedSnack
                            : l10n.sosSirenMutedSnack,
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const ValueKey('sos_gps_pref_switch'),
                title: Text(
                  l10n.sosIncludeGpsToggleTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                subtitle: Text(
                  l10n.sosIncludeGpsToggleSub,
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                ),
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentTealSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.share_location_rounded,
                    color: AppTheme.accentTealDark,
                    size: 20,
                  ),
                ),
                value: _includeGpsByDefault,
                onChanged: (val) => setState(() => _includeGpsByDefault = val),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHotlineCard(
    String number,
    String label,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: SafeSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        borderColor: color.withValues(alpha: 0.25),
        onTap: () => _confirmAndOpenHotlineDialer(number, label),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              number,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExplicitConsentResult {
  final bool confirmed;
  final LatLng? location;
  final double? accuracyMeters;
  final bool includeLocation;
  final String customNote;

  const _ExplicitConsentResult({
    required this.confirmed,
    this.location,
    this.accuracyMeters,
    required this.includeLocation,
    required this.customNote,
  });
}

/// Stateful dialog that owns `_noteController` so it is only disposed once the
/// dialog route has completely finished its exit transition and unmounted.
class _ExplicitConsentSosDialog extends StatefulWidget {
  final LocationResult initialGps;
  final List<EmergencyContact> initialContacts;
  final bool includeGpsByDefault;
  final Future<LocationResult> Function() locationFetcher;

  const _ExplicitConsentSosDialog({
    required this.initialGps,
    required this.initialContacts,
    required this.includeGpsByDefault,
    required this.locationFetcher,
  });

  @override
  State<_ExplicitConsentSosDialog> createState() =>
      _ExplicitConsentSosDialogState();
}

class _ExplicitConsentSosDialogState extends State<_ExplicitConsentSosDialog> {
  late LocationResult _currentGps;
  late bool _attachLocation;
  bool _explicitConsent = false;
  bool _retryingGps = false;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _currentGps = widget.initialGps;
    _attachLocation = widget.includeGpsByDefault && _currentGps.success;
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _retryGps() async {
    setState(() => _retryingGps = true);
    LocationResult retried;
    try {
      retried = await widget.locationFetcher();
    } catch (e) {
      retried = LocationResult.failure(
        'Unexpected GPS acquisition error: $e',
        LocationErrorType.unknown,
      );
    }
    if (!mounted) return;
    setState(() {
      _retryingGps = false;
      _currentGps = retried;
      if (retried.success) {
        _attachLocation = widget.includeGpsByDefault;
      }
    });
  }

  void _closeDialog(bool confirmed) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(
      _ExplicitConsentResult(
        confirmed: confirmed,
        location: _currentGps.position,
        accuracyMeters: _currentGps.accuracy,
        includeLocation: _attachLocation,
        customNote: _noteController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final LatLng? coords = _currentGps.position;
    final bool willIncludeCoords = _attachLocation && coords != null;
    final String previewMsg = SosService.buildSosMessage(
      userName: _resolveSosUserName(),
      location: coords,
      includeLocation: willIncludeCoords,
      customNote: _noteController.text,
      languageCode: l10n.localeName,
    );
    final String? mapsLink =
        willIncludeCoords ? SosService.buildGoogleMapsLink(coords) : null;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      titlePadding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      title: Row(
        children: [
          const Icon(Icons.shield_outlined, color: AppTheme.alertRed, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.sosConfirmDialogTitle,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pending Confirmation Pill
              SafeStatusPill(
                label: l10n.sosConfirmPendingBadge,
                tone: SafeStatusTone.amber,
                icon: Icons.hourglass_top_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 8),

              // 1. GPS Acquisition Result
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: _currentGps.success
                      ? AppTheme.accentTealSurface
                      : AppTheme.alertRedSurface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  border: Border.all(
                    color: _currentGps.success
                        ? AppTheme.accentTeal.withValues(alpha: 0.35)
                        : AppTheme.alertRed.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _currentGps.success
                              ? Icons.gps_fixed_rounded
                              : Icons.gps_off_rounded,
                          size: 16,
                          color: _currentGps.success
                              ? AppTheme.accentTealDark
                              : AppTheme.alertRed,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _currentGps.success
                                ? l10n.sosConfirmGpsReadyCoords(
                                    coords!.latitude.toStringAsFixed(5),
                                    coords.longitude.toStringAsFixed(5),
                                  )
                                : l10n.sosConfirmGpsUnavailable,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _currentGps.success
                                  ? AppTheme.accentTealDark
                                  : AppTheme.alertRedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!_currentGps.success) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.localizeLocationError(_currentGps),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.alertRedText,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _retryingGps ? null : _retryGps,
                            icon: _retryingGps
                                ? const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 15),
                            label: Text(
                              l10n.reportRetryGps,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          if (_currentGps.errorType ==
                              LocationErrorType.permissionDeniedForever)
                            OutlinedButton(
                              onPressed: () => LocationService.openAppSettings(),
                              child: Text(
                                l10n.mapAppSettings,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          if (_currentGps.errorType ==
                              LocationErrorType.serviceDisabled)
                            OutlinedButton(
                              onPressed: () =>
                                  LocationService.openLocationSettings(),
                              child: Text(
                                l10n.reportGpsSettings,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (mapsLink != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        l10n.sosConfirmMapsLinkLabel(mapsLink),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.accentTealDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else if (_currentGps.success) ...[
                      const SizedBox(height: 3),
                      Text(
                        l10n.sosConfirmGpsWillNotAttach,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.warningAmberText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // 2. Recipients + Prepared Message Preview
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  border: Border.all(color: AppTheme.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sosConfirmSelectedContacts(
                        widget.initialContacts.length,
                        widget.initialContacts
                            .map((c) => '${c.name} (${c.phone})')
                            .join(', '),
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryNavy,
                        height: 1.3,
                      ),
                    ),
                    const Divider(height: 10),
                    Text(
                      l10n.sosConfirmPreparedHeading,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      previewMsg,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textDark,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // 3. Optional Note
              TextField(
                controller: _noteController,
                maxLines: 1,
                decoration: InputDecoration(
                  labelText: l10n.sosConfirmNoteLabel,
                  hintText: l10n.sosConfirmNoteHint,
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),

              // 4. Location Share Toggle + Mandatory Explicit Consent
              CheckboxListTile(
                key: const ValueKey('sos_include_location_checkbox'),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                activeColor: AppTheme.accentTeal,
                value: willIncludeCoords,
                onChanged: coords == null
                    ? null
                    : (val) => setState(() => _attachLocation = val ?? false),
                title: Text(
                  coords != null
                      ? l10n.sosConfirmIncludeGpsCheckbox
                      : l10n.sosConfirmNoGpsCheckbox,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
              ),

              SafeSurfaceCard(
                elevated: false,
                backgroundColor: _explicitConsent
                    ? AppTheme.alertRedSurface
                    : AppTheme.surfaceSubtle,
                borderColor: _explicitConsent
                    ? AppTheme.alertRed.withValues(alpha: 0.4)
                    : AppTheme.borderHairline,
                borderRadius: AppTheme.radiusControl,
                padding: EdgeInsets.zero,
                child: CheckboxListTile(
                  key: const ValueKey('sos_explicit_consent_checkbox'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  visualDensity: VisualDensity.compact,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  activeColor: AppTheme.alertRed,
                  value: _explicitConsent,
                  onChanged: (val) =>
                      setState(() => _explicitConsent = val ?? false),
                  title: Text(
                    l10n.sosConfirmConsentCheckbox,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              Text(
                l10n.sosConfirmManualNotice,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('sos_dialog_cancel_btn'),
          onPressed: () => _closeDialog(false),
          child: Text(l10n.sosConfirmCancelBtn),
        ),
        ElevatedButton(
          key: const ValueKey('sos_confirm_send_btn'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.alertRed,
            disabledBackgroundColor: const Color(0xFFE2E8F0),
            disabledForegroundColor: AppTheme.textMuted,
          ),
          onPressed: _explicitConsent ? () => _closeDialog(true) : null,
          child: Text(l10n.sosConfirmProceedBtn),
        ),
      ],
    );
  }
}
