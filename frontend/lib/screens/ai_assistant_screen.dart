// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../l10n/app_localizations.dart';
import '../services/ai_assistant_service.dart';
import '../services/language_service.dart';
import '../services/location_service.dart';
import '../services/offline_safety_assistant.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';

/// Clean & Premium conversational UI for SafeRoute's AI Safety Assistant.
/// Uses session-only in-memory chat history, defaults location sharing to OFF,
/// clearly labels LIVE AI vs OFFLINE GUIDANCE — NOT LIVE AI, and never
/// triggers SOS, SMS, phone calls, or automatic navigation.
class AiAssistantScreen extends StatefulWidget {
  final AiAssistantService? assistantService;
  final Future<LocationResult> Function()? locationFetcher;
  final LocaleController? localeController;

  const AiAssistantScreen({
    super.key,
    this.assistantService,
    this.locationFetcher,
    this.localeController,
  });

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final AiAssistantService _service;
  late final LocaleController _localeController;
  AiBackendStatus? _backendStatus;
  bool _isCheckingStatus = true;
  bool _isSending = false;
  bool _isRequestingLocation = false;
  LatLng? _consentedApproxCoords;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _service = widget.assistantService ?? AiAssistantService.session;
    _localeController = widget.localeController ?? LocaleController.instance;
    _service.setLanguageCode(_localeController.languageCode);
    _localeController.addListener(_onLocaleChanged);
    _inputController.addListener(_onInputChanged);
    _refreshStatus();
  }

  @override
  void dispose() {
    _localeController.removeListener(_onLocaleChanged);
    _inputController.removeListener(_onInputChanged);
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onLocaleChanged() {
    _service.setLanguageCode(_localeController.languageCode);
    if (mounted) setState(() {});
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  AppLocalizations _l10n(BuildContext ctx) =>
      LocaleController.l10nOf(ctx, controller: _localeController);

  Future<void> _refreshStatus() async {
    setState(() => _isCheckingStatus = true);
    final status = await _service.checkStatus();
    if (!mounted) return;
    setState(() {
      _backendStatus = status;
      _isCheckingStatus = false;
    });
  }

  bool get _isLiveAiReady =>
      (_backendStatus?.backendReachable ?? false) &&
      (_backendStatus?.onlineAiConfigured ?? false);

  Future<void> _handleNearbyLocationToggle(bool desiredValue) async {
    final l10n = _l10n(context);
    if (!desiredValue) {
      _service.setNearbyHelpOptIn(enabled: false, consentConfirmed: false);
      setState(() {
        _consentedApproxCoords = null;
        _inlineError = null;
      });
      return;
    }

    final consented = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('ai_location_consent_dialog'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.privacy_tip_outlined,
              color: AppTheme.accentTealDark,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.aiConsentDialogTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            l10n.aiConsentDialogBody,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: AppTheme.textDark,
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('ai_location_consent_cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.aiConsentKeepOff),
          ),
          ElevatedButton(
            key: const ValueKey('ai_location_consent_allow'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.aiConsentAllow),
          ),
        ],
      ),
    );

    if (consented != true || !mounted) {
      _service.setNearbyHelpOptIn(enabled: false, consentConfirmed: false);
      setState(() => _consentedApproxCoords = null);
      return;
    }

    setState(() {
      _isRequestingLocation = true;
      _inlineError = null;
    });

    final fetcher = widget.locationFetcher ?? LocationService.getCurrentLocation;
    final locResult = await fetcher();
    if (!mounted) return;

    if (locResult.success && locResult.position != null) {
      _service.setNearbyHelpOptIn(enabled: true, consentConfirmed: true);
      setState(() {
        _consentedApproxCoords = locResult.position;
        _isRequestingLocation = false;
      });
    } else {
      _service.setNearbyHelpOptIn(enabled: false, consentConfirmed: false);
      setState(() {
        _consentedApproxCoords = null;
        _isRequestingLocation = false;
        _inlineError = locResult.errorMessage ?? _l10n(context).aiGpsErrorFallback;
      });
    }
  }

  Future<void> _sendQuery([String? presetQuestion]) async {
    final l10n = _l10n(context);
    final text = (presetQuestion ?? _inputController.text).trim();
    if (text.isEmpty || _isSending) {
      if (text.isEmpty && mounted) {
        setState(() {
          _inlineError = l10n.aiEmptyQueryError;
        });
      }
      return;
    }

    FocusScope.of(context).unfocus();
    if (presetQuestion == null) {
      _inputController.clear();
    }

    setState(() {
      _isSending = true;
      _inlineError = null;
    });
    _scrollToBottom();

    try {
      final useNearby = _service.includeNearbyHelp &&
          _service.locationConsentConfirmed &&
          _consentedApproxCoords != null;

      await _service.sendMessage(
        text,
        includeNearbyHelp: useNearby,
        locationConsentConfirmed: useNearby,
        approxLat: useNearby ? _consentedApproxCoords!.latitude : null,
        approxLng: useNearby ? _consentedApproxCoords!.longitude : null,
        languageCode: _localeController.languageCode,
      );

      if (!mounted) return;
      setState(() {
        _isSending = false;
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _inlineError = _l10n(context).aiSendErrorFallback;
      });
    }
  }

  void _clearConversation() {
    final l10n = _l10n(context);
    _service.clearSession();
    setState(() {
      _consentedApproxCoords = null;
      _inlineError = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.aiConversationClearedMsg),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildHeaderStatusPill(AppLocalizations l10n) {
    if (_isCheckingStatus) {
      return SafeStatusPill(
        key: const ValueKey('ai_mode_pill'),
        label: l10n.aiStatusCheckingPill,
        tone: SafeStatusTone.neutral,
        showDot: true,
      );
    }
    if (_isLiveAiReady) {
      return SafeStatusPill(
        key: const ValueKey('ai_mode_pill'),
        label: l10n.aiStatusLivePill,
        tone: SafeStatusTone.teal,
        showDot: true,
      );
    }
    return SafeStatusPill(
      key: const ValueKey('ai_mode_pill'),
      label: l10n.aiStatusOfflinePill,
      tone: SafeStatusTone.amber,
      icon: Icons.cloud_off_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n(context);
    final messages = _service.history;
    final locationOptedIn =
        _service.includeNearbyHelp && _service.locationConsentConfirmed;
    final suggestedQuestions = [
      l10n.aiChipSafetyScore,
      l10n.aiChipSos,
      l10n.aiChipNearbyHelp,
      l10n.aiChipTips,
    ];

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.support_agent_rounded,
              color: AppTheme.accentTealDark,
              size: 21,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l10n.aiScreenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 12, bottom: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 135),
              child: _buildHeaderStatusPill(l10n),
            ),
          ),
          IconButton(
            key: const ValueKey('ai_clear_chat_btn'),
            tooltip: l10n.aiClearChatTooltip,
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _isSending ? null : _clearConversation,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                // Scrollable notice header, chat transcript & welcoming intro card
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SafeNoticeBanner(
                          message: l10n.aiSafetyBannerMessage,
                          tone: SafeNoticeTone.info,
                          icon: Icons.shield_outlined,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Explicit opt-in location control (OFF by default)
                        SafeSurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          borderColor: locationOptedIn
                              ? AppTheme.accentTeal.withValues(alpha: 0.45)
                              : AppTheme.borderHairline,
                          child: Row(
                            children: [
                              Icon(
                                locationOptedIn
                                    ? Icons.my_location_rounded
                                    : Icons.location_off_outlined,
                                size: 18,
                                color: locationOptedIn
                                    ? AppTheme.accentTealDark
                                    : AppTheme.textMuted,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.aiNearbyToggleTitle,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryNavy,
                                      ),
                                    ),
                                    Text(
                                      locationOptedIn
                                          ? l10n.aiNearbyToggleOnSub
                                          : l10n.aiNearbyToggleOffSub,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_isRequestingLocation)
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              else
                                Switch(
                                  key: const ValueKey(
                                    'ai_nearby_location_toggle',
                                  ),
                                  value: locationOptedIn,
                                  onChanged: _handleNearbyLocationToggle,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_inlineError != null) ...[
                          SafeNoticeBanner(
                            message: _inlineError!,
                            tone: SafeNoticeTone.warning,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        _WelcomeAndChipsCard(
                          l10n: l10n,
                          isLiveAiReady: _isLiveAiReady,
                          isCheckingStatus: _isCheckingStatus,
                          compact: messages.isNotEmpty,
                          suggestedQuestions: suggestedQuestions,
                          onTapQuestion: _isSending ? null : _sendQuery,
                        ),
                        if (messages.isNotEmpty) const SizedBox(height: 14),
                        for (final msg in messages) ...[
                          _ChatBubble(message: msg, l10n: l10n),
                          const SizedBox(height: 12),
                        ],
                        if (_isSending) _TypingIndicatorBubble(l10n: l10n),
                      ],
                    ),
                  ),
                ),

                // Message composer
                Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    border: Border(
                      top: BorderSide(color: AppTheme.borderHairline, width: 1),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('ai_chat_input'),
                          controller: _inputController,
                          minLines: 1,
                          maxLines: 3,
                          maxLength: 500,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendQuery(),
                          decoration: InputDecoration(
                            hintText: l10n.aiInputHint,
                            counterText: '',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 46,
                          maxWidth: 140,
                        ),
                        child: ElevatedButton.icon(
                          key: const ValueKey('ai_send_btn'),
                          onPressed: _isSending ||
                                  _inputController.text.trim().isEmpty
                              ? null
                              : () => _sendQuery(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentTealDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: Text(
                            l10n.aiSendBtn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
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
    );
  }
}

class _WelcomeAndChipsCard extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isLiveAiReady;
  final bool isCheckingStatus;
  final bool compact;
  final List<String> suggestedQuestions;
  final void Function(String question)? onTapQuestion;

  const _WelcomeAndChipsCard({
    required this.l10n,
    required this.isLiveAiReady,
    required this.isCheckingStatus,
    required this.compact,
    required this.suggestedQuestions,
    required this.onTapQuestion,
  });

  @override
  Widget build(BuildContext context) {
    return SafeSurfaceCard(
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.accentTealSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppTheme.accentTealDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.aiWelcomeTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCheckingStatus
                          ? l10n.aiWelcomeSubChecking
                          : isLiveAiReady
                              ? l10n.aiWelcomeSubLive
                              : l10n.aiWelcomeSubOffline,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 10),
            Text(
              l10n.aiWelcomeDesc,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textDark,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.aiSuggestedTitle,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < suggestedQuestions.length; i++)
                ActionChip(
                  key: ValueKey('ai_chip_$i'),
                  backgroundColor: AppTheme.surfaceSubtle,
                  side: const BorderSide(color: AppTheme.borderHairline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  label: Text(
                    suggestedQuestions[i],
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  onPressed: onTapQuestion == null
                      ? null
                      : () => onTapQuestion!(suggestedQuestions[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final AiChatMessage message;
  final AppLocalizations l10n;

  const _ChatBubble({required this.message, required this.l10n});

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: const BoxDecoration(
              color: AppTheme.primaryNavy,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(
              message.content,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                height: 1.42,
              ),
            ),
          ),
        ),
      );
    }

    final isOffline = message.isOfflineFallback;
    final badgeLabel = isOffline
        ? (message.sourceLabel == OfflineSafetyAssistant.offlineLabel
            ? l10n.aiOfflineNotLiveBadge
            : (message.sourceLabel ?? l10n.aiOfflineNotLiveBadge))
        : (message.sourceLabel == null || message.sourceLabel == 'LIVE AI'
            ? l10n.aiStatusLivePill
            : message.sourceLabel!);

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isOffline
                ? AppTheme.warningAmberSurface
                : AppTheme.surfaceWhite,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
            ),
            border: Border.all(
              color: isOffline
                  ? AppTheme.warningAmber.withValues(alpha: 0.45)
                  : AppTheme.borderHairline,
            ),
            boxShadow: AppTheme.subtleCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SafeStatusPill(
                label: badgeLabel,
                tone: isOffline ? SafeStatusTone.amber : SafeStatusTone.teal,
                icon: isOffline
                    ? Icons.cloud_off_rounded
                    : Icons.auto_awesome_rounded,
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              Text(
                message.content,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textDark,
                  height: 1.48,
                ),
              ),
              if (message.nearbyHelpPoints.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Text(
                  l10n.aiVerifiedOsmTitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                const SizedBox(height: 6),
                for (final place in message.nearbyHelpPoints)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderHairline),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          place.isPolice
                              ? Icons.local_police_outlined
                              : Icons.local_hospital_outlined,
                          size: 18,
                          color: AppTheme.infoBlue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              Text(
                                '${place.category} • ${place.formattedDistance} • ${place.locationText}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (message.nearbyHelpNotice != null)
                  Text(
                    message.nearbyHelpNotice!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                      height: 1.35,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  final AppLocalizations l10n;

  const _TypingIndicatorBubble({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('ai_typing_indicator'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderHairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.accentTealDark,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                l10n.aiTypingText,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
