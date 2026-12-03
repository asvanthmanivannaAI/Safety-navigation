// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/language_service.dart';

import '../theme/app_theme.dart';
import '../widgets/common/safe_common_widgets.dart';

class _SamplePracticeContact {
  final String id;
  final String name;
  final String phone;
  final String relation;
  bool isSelected;

  _SamplePracticeContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
    this.isSelected = true,
  });
}

/// Interactive, 100% local simulation of the SafeRoute SOS flow.
/// Uses sample data only and never touches real GPS, SOS APIs, SMS, or dialers.
class SosPracticeScreen extends StatefulWidget {
  const SosPracticeScreen({super.key});

  @override
  State<SosPracticeScreen> createState() => _SosPracticeScreenState();
}

class _SosPracticeScreenState extends State<SosPracticeScreen> {
  static const String _sampleLat = '12.971600';
  static const String _sampleLng = '77.594600';
  static const String _sampleMapsUrl =
      'https://maps.google.com/?q=$_sampleLat,$_sampleLng';

  static const int _totalSteps = 5;

  int _currentStep = 0;
  bool _gpsSimulated = false;
  bool _includeSampleGps = true;
  bool _practiceConsentConfirmed = false;
  bool _isCancelled = false;
  bool _showContactWarning = false;
  bool _showMockHandoffFeedback = false;
  List<bool> _sampleSelected = [true, true];

  late final TextEditingController _practiceNoteController;

  @override
  void initState() {
    super.initState();
    _practiceNoteController = TextEditingController();
  }

  List<String> _stepTitles(AppLocalizations l10n) => [
        l10n.practiceStep1Title,
        l10n.practiceStep2Title,
        l10n.practiceStep3Title,
        l10n.practiceStep4Title,
        l10n.practiceStep5Title,
      ];

  List<_SamplePracticeContact> _localizedSampleContacts(
    AppLocalizations l10n,
  ) =>
      [
        _SamplePracticeContact(
          id: 'sample_guardian',
          name: l10n.practiceSampleContact1Name,
          phone: '+91 00000 11111',
          relation: l10n.practiceSampleContact1Rel,
          isSelected: _sampleSelected[0],
        ),
        _SamplePracticeContact(
          id: 'sample_friend',
          name: l10n.practiceSampleContact2Name,
          phone: '+91 00000 22222',
          relation: l10n.practiceSampleContact2Rel,
          isSelected: _sampleSelected[1],
        ),
      ];

  @override
  void dispose() {
    _practiceNoteController.dispose();
    super.dispose();
  }

  int get _selectedSampleCount => _sampleSelected.where((v) => v).length;

  String _buildSamplePreparedMessage(AppLocalizations l10n) {
    final note = _practiceNoteController.text.trim();
    final locationPart = _includeSampleGps
        ? l10n.practiceSampleGpsLine(_sampleLat, _sampleLng, _sampleMapsUrl)
        : l10n.practiceSampleGpsWithheld;
    final notePart = note.isNotEmpty ? l10n.sosSmsNotePart(note) : '';
    return l10n.practiceSampleSmsBody(locationPart, notePart);
  }

  void _startPracticeFlow() {
    if (_selectedSampleCount == 0) {
      setState(() {
        _showContactWarning = true;
      });
      return;
    }
    setState(() {
      _showContactWarning = false;
      _showMockHandoffFeedback = false;
      _isCancelled = false;
      _gpsSimulated = true;
      _currentStep = 1;
    });
  }

  void _goToStep(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _showMockHandoffFeedback = false;
      _currentStep = step.clamp(0, _totalSteps - 1);
    });
  }

  void _cancelPractice() {
    FocusScope.of(context).unfocus();
    setState(() {
      _isCancelled = true;
      _practiceConsentConfirmed = false;
      _gpsSimulated = false;
      _showMockHandoffFeedback = false;
    });
  }

  void _restartPractice() {
    FocusScope.of(context).unfocus();
    _practiceNoteController.clear();
    setState(() {
      _currentStep = 0;
      _gpsSimulated = false;
      _includeSampleGps = true;
      _practiceConsentConfirmed = false;
      _isCancelled = false;
      _showContactWarning = false;
      _showMockHandoffFeedback = false;
      _sampleSelected = [true, true];
    });
  }

  void _exitPractice() {
    FocusScope.of(context).unfocus();
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final stepTitles = _stepTitles(l10n);
    final progressValue = (_currentStep + 1) / stepTitles.length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.school_rounded,
              color: AppTheme.infoBlue,
              size: 22,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.practiceTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 128),
            child: TextButton(
              key: const ValueKey('practice_exit_btn'),
              onPressed: _exitPractice,
              child: Text(
                l10n.practiceExitBtn,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Persistent PRACTICE MODE warning (always shown)
                  _buildPersistentPracticeBanner(l10n),

                  const SizedBox(height: 16),

                  if (_isCancelled) ...[
                    _buildCancelledSummaryCard(l10n),
                  ] else ...[
                    // Progress Card
                    SafeSurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.practiceStepOf(
                                  _currentStep + 1,
                                  stepTitles.length,
                                ),
                                key: const ValueKey('practice_step_label'),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              SafeStatusPill(
                                label: l10n.practiceLocalSimBadge,
                                tone: SafeStatusTone.teal,
                                maxLines: 2,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stepTitles[_currentStep],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progressValue,
                              minHeight: 6,
                              backgroundColor: AppTheme.surfaceSubtle,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.infoBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Active Step Body
                    _buildStepContent(l10n),

                    const SizedBox(height: 16),

                    // Always-available Cancel Practice bar on Steps 1-4
                    if (_currentStep < stepTitles.length - 1)
                      OutlinedButton.icon(
                        key: const ValueKey('practice_cancel_btn'),
                        onPressed: _cancelPractice,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.textDark,
                          side: const BorderSide(color: AppTheme.borderHairline),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: Text(l10n.practiceCancelBtn),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersistentPracticeBanner(AppLocalizations l10n) {
    return SafeSurfaceCard(
      padding: const EdgeInsets.all(14),
      backgroundColor: AppTheme.infoBlueSurface,
      borderColor: AppTheme.infoBlue.withValues(alpha: 0.35),
      elevated: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              SafeStatusPill(
                label: l10n.practiceBannerBadge,
                tone: SafeStatusTone.blue,
                icon: Icons.shield_outlined,
                maxLines: 2,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.practiceBannerDesc,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textDark,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent(AppLocalizations l10n) {
    switch (_currentStep) {
      case 0:
        return _buildStep1Readiness(l10n);
      case 1:
        return _buildStep2SimulatedGps(l10n);
      case 2:
        return _buildStep3ConsentReview(l10n);
      case 3:
        return _buildStep4AlertPreparation(l10n);
      default:
        return _buildStep5Summary(l10n);
    }
  }

  /// Step 1: Practice Readiness & Sample Contact Preview
  Widget _buildStep1Readiness(AppLocalizations l10n) {
    final sampleContacts = _localizedSampleContacts(l10n);
    final selectedCount = _selectedSampleCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SafeSectionHeader(
                title: l10n.practiceSampleContactsTitle,
                subtitle: l10n.practiceSampleContactsSub,
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < sampleContacts.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                CheckboxListTile(
                  key: ValueKey('practice_contact_checkbox_$i'),
                  contentPadding: EdgeInsets.zero,
                  value: sampleContacts[i].isSelected,
                  activeColor: AppTheme.accentTeal,
                  title: Text(
                    sampleContacts[i].name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  subtitle: Text(
                    '${sampleContacts[i].phone} • ${sampleContacts[i].relation}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  onChanged: (checked) {
                    setState(() {
                      _sampleSelected[i] = checked ?? false;
                      _showContactWarning = false;
                    });
                  },
                ),
              ],
              if (_showContactWarning) ...[
                const SizedBox(height: 10),
                SafeNoticeBanner(
                  message: l10n.practiceSelectContactWarn,
                  tone: SafeNoticeTone.warning,
                  icon: Icons.info_outline_rounded,
                  padding: const EdgeInsets.all(10),
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                key: const ValueKey('practice_start_sos_btn'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.infoBlue,
                  foregroundColor: AppTheme.surfaceWhite,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _startPracticeFlow,
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                label: Text(l10n.practiceStartBtn(selectedCount)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Step 2: Simulated GPS Location Preview
  Widget _buildStep2SimulatedGps(AppLocalizations l10n) {
    return SafeSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.practiceGpsTitle,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: SafeStatusPill(
                  label: _gpsSimulated
                      ? l10n.practiceGpsReady
                      : l10n.practiceGpsIdle,
                  tone: SafeStatusTone.teal,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.practiceGpsExplain,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppTheme.textDark,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          SafeMetricTile(
            icon: Icons.location_on_outlined,
            label: l10n.practiceSampleCoordsLabel,
            value: '$_sampleLat, $_sampleLng',
            accentColor: AppTheme.infoBlue,
          ),
          const SizedBox(height: 10),
          SafeSurfaceCard(
            padding: const EdgeInsets.all(12),
            borderRadius: AppTheme.radiusControl,
            elevated: false,
            backgroundColor: AppTheme.surfaceSubtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.practiceSampleLinkLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  _sampleMapsUrl,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('practice_step2_back_btn'),
                  onPressed: () => _goToStep(0),
                  child: Text(l10n.commonBack),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  key: const ValueKey('practice_step2_next_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentTeal,
                    foregroundColor: AppTheme.surfaceWhite,
                  ),
                  onPressed: () => _goToStep(2),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(l10n.practiceConsentReviewBtn),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Step 3: Simulated Consent Review
  Widget _buildStep3ConsentReview(AppLocalizations l10n) {
    return SafeSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.practiceConsentGateTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.practiceConsentGateSub,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('practice_note_field'),
            controller: _practiceNoteController,
            maxLength: 100,
            decoration: InputDecoration(
              labelText: l10n.practiceNoteLabel,
              hintText: l10n.practiceNoteHint,
            ),
          ),
          CheckboxListTile(
            key: const ValueKey('practice_include_gps_checkbox'),
            contentPadding: EdgeInsets.zero,
            value: _includeSampleGps,
            activeColor: AppTheme.accentTeal,
            title: Text(
              l10n.practiceIncludeGpsLabel,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            onChanged: (v) {
              setState(() => _includeSampleGps = v ?? false);
            },
          ),
          CheckboxListTile(
            key: const ValueKey('practice_consent_checkbox'),
            contentPadding: EdgeInsets.zero,
            value: _practiceConsentConfirmed,
            activeColor: AppTheme.infoBlue,
            title: Text(
              l10n.practiceConfirmCheckboxLabel,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
            onChanged: (v) {
              setState(() => _practiceConsentConfirmed = v ?? false);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goToStep(1),
                  child: Text(l10n.commonBack),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  key: const ValueKey('practice_prepare_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.infoBlue,
                    foregroundColor: AppTheme.surfaceWhite,
                  ),
                  onPressed: _practiceConsentConfirmed
                      ? () => _goToStep(3)
                      : null,
                  icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
                  label: Text(l10n.practicePreparePreviewBtn),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Step 4: Simulated Alert Preparation
  Widget _buildStep4AlertPreparation(AppLocalizations l10n) {
    final previewMessage = _buildSamplePreparedMessage(l10n);
    final recipients =
        _localizedSampleContacts(l10n).where((c) => c.isSelected).toList();

    return SafeSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.practicePreparedTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: SafeStatusPill(
                  label: l10n.practiceNotSentBadge,
                  tone: SafeStatusTone.blue,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SafeSurfaceCard(
            padding: const EdgeInsets.all(12),
            borderRadius: AppTheme.radiusControl,
            elevated: false,
            backgroundColor: AppTheme.surfaceSubtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.practiceSmsPreviewHeading,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  previewMessage,
                  key: const ValueKey('practice_prepared_message'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textDark,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.practiceSampleRecipientsHeading,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 6),
          for (final c in recipients)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${c.name} (${c.phone})',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: SafeStatusPill(
                      label: l10n.practiceNotSentPill,
                      tone: SafeStatusTone.neutral,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('practice_mock_handoff_btn'),
            onPressed: () {
              setState(() {
                _showMockHandoffFeedback = true;
              });
            },
            icon: const Icon(Icons.sms_outlined, size: 18),
            label: Text(l10n.practiceSimulateHandoffBtn),
          ),
          if (_showMockHandoffFeedback) ...[
            const SizedBox(height: 10),
            SafeNoticeBanner(
              message: l10n.practiceMockHandoffFeedback,
              tone: SafeNoticeTone.info,
              icon: Icons.check_circle_outline_rounded,
              padding: const EdgeInsets.all(10),
            ),
          ],
          const SizedBox(height: 14),
          ElevatedButton.icon(
            key: const ValueKey('practice_complete_btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentTeal,
              foregroundColor: AppTheme.surfaceWhite,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => _goToStep(4),
            icon: const Icon(Icons.done_all_rounded, size: 18),
            label: Text(l10n.practiceFinishSimBtn),
          ),
        ],
      ),
    );
  }

  /// Step 5: Practice Summary & Reset
  Widget _buildStep5Summary(AppLocalizations l10n) {
    return SafeSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppTheme.accentTealSurface,
                child: Icon(
                  Icons.verified_outlined,
                  color: AppTheme.accentTealDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.practiceCompleteTitle,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      l10n.practiceCompleteSub,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SafeMetricTile(
            icon: Icons.mark_chat_read_outlined,
            label: l10n.practiceMessagesSentLabel,
            value: l10n.practiceMessagesSentVal,
            accentColor: AppTheme.accentTealDark,
          ),
          const SizedBox(height: 8),
          SafeMetricTile(
            icon: Icons.call_end_outlined,
            label: l10n.practiceCallsPlacedLabel,
            value: l10n.practiceCallsPlacedVal,
            accentColor: AppTheme.infoBlue,
          ),
          const SizedBox(height: 14),
          SafeNoticeBanner(
            title: l10n.practiceRememberTitle,
            message: l10n.practiceRememberBody,
            tone: SafeNoticeTone.info,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('practice_restart_btn'),
                  onPressed: _restartPractice,
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: Text(l10n.practiceRestartBtn),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  key: const ValueKey('practice_finish_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    foregroundColor: AppTheme.surfaceWhite,
                  ),
                  onPressed: _exitPractice,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(l10n.practiceExitBtn),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledSummaryCard(AppLocalizations l10n) {
    return SafeSurfaceCard(
      key: const ValueKey('practice_cancelled_card'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cancel_outlined,
                color: AppTheme.warningAmber,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.practiceCancelledTitle,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: SafeStatusPill(
                  label: l10n.practiceNoActionBadge,
                  tone: SafeStatusTone.neutral,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.practiceCancelledBody,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppTheme.textDark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SafeMetricTile(
            icon: Icons.mark_chat_unread_outlined,
            label: l10n.practiceResultLabel,
            value: l10n.practiceCancelledResultVal,
            accentColor: AppTheme.accentTealDark,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('practice_cancelled_restart_btn'),
                  onPressed: _restartPractice,
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: Text(l10n.practiceRestartBtn),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  key: const ValueKey('practice_cancelled_exit_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryNavy,
                    foregroundColor: AppTheme.surfaceWhite,
                  ),
                  onPressed: _exitPractice,
                  icon: const Icon(Icons.exit_to_app_rounded, size: 18),
                  label: Text(l10n.practiceExitBtn),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
