// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../l10n/l10n_helpers.dart';
import '../services/community_reports_service.dart';
import '../services/help_points_service.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import 'common/safe_common_widgets.dart';

/// Displays full details of a community safety report, including unverified/demo/stale
/// warnings and moderator-guarded status updates.
void showCommunityReportDetailsSheet({
  required BuildContext context,
  required CommunityReport report,
  required ValueChanged<CommunityReport> onStatusUpdated,
  http.Client? httpClient,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusSheet)),
    ),
    builder: (ctx) {
      final l10n = LocaleController.l10nOf(ctx);
      final info = categoryInfoFor(report.category);
      final statusTone = _statusToneForReport(report.status);
      final distText = report.distanceMeters == null
          ? ''
          : l10n.formatDistanceAway(report.distanceMeters!);

      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: info.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(info.icon, color: info.color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reportCategoryLabel(report.category),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l10n.reportReportedAt(report.formattedTimestamp)}'
                          '${distText.isNotEmpty ? ' • $distText' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: SafeStatusPill(
                      label: l10n.reportStatusLabel(report.status).toUpperCase(),
                      tone: statusTone,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  SafeStatusPill(
                    label: l10n.isEnglish
                        ? report.verificationNotice
                        : l10n.reportUnverifiedBadge,
                    tone: SafeStatusTone.amber,
                    icon: Icons.info_outline_rounded,
                    maxLines: 2,
                  ),
                  if (report.isDemoData)
                    SafeStatusPill(
                      label: l10n.reportDemoSampleBadge,
                      tone: SafeStatusTone.navy,
                      maxLines: 2,
                    ),
                ],
              ),

              if (report.isStale &&
                  (report.staleWarning != null || !l10n.isEnglish)) ...[
                const SizedBox(height: 10),
                SafeNoticeBanner(
                  message: l10n.isEnglish
                      ? (report.staleWarning ?? l10n.reportOlderBadge)
                      : l10n.reportOlderBadge,
                  tone: SafeNoticeTone.warning,
                  icon: Icons.schedule_rounded,
                  padding: const EdgeInsets.all(10),
                ),
              ],

              const SizedBox(height: 12),
              SafeSurfaceCard(
                padding: const EdgeInsets.all(14),
                borderRadius: AppTheme.radiusControl,
                elevated: false,
                backgroundColor: AppTheme.surfaceSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (report.description != null &&
                              report.description!.trim().isNotEmpty)
                          ? report.description!
                          : l10n.reportNoDescription,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textDark,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.reportCoordinatesLabel(
                        report.point.latitude.toStringAsFixed(5),
                        report.point.longitude.toStringAsFixed(5),
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      showDialog<void>(
                        context: context,
                        builder: (_) => _ModerationUpdateDialog(
                          report: report,
                          onUpdated: onStatusUpdated,
                          httpClient: httpClient,
                        ),
                      );
                    },
                    icon: const Icon(Icons.admin_panel_settings_outlined, size: 17),
                    label: Text(l10n.reportModeratorReview),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNavy,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.commonClose),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

SafeStatusTone _statusToneForReport(String status) {
  switch (status.toLowerCase()) {
    case 'resolved':
      return SafeStatusTone.teal;
    case 'reviewed':
      return SafeStatusTone.blue;
    default:
      return SafeStatusTone.amber;
  }
}

class _ModerationUpdateDialog extends StatefulWidget {
  final CommunityReport report;
  final ValueChanged<CommunityReport> onUpdated;
  final http.Client? httpClient;

  const _ModerationUpdateDialog({
    required this.report,
    required this.onUpdated,
    this.httpClient,
  });

  @override
  State<_ModerationUpdateDialog> createState() => _ModerationUpdateDialogState();
}

class _ModerationUpdateDialogState extends State<_ModerationUpdateDialog> {
  late String _status;
  late final TextEditingController _tokenCtrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _status = widget.report.status;
    _tokenCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _tokenCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await CommunityReportsService.updateReportStatus(
        reportId: widget.report.id,
        status: _status,
        moderatorToken: _tokenCtrl.text,
        client: widget.httpClient,
      );
      if (!mounted) return;
      widget.onUpdated(updated);
      FocusScope.of(context).unfocus();
      Navigator.pop(context);
    } on ReportException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    return AlertDialog(
      backgroundColor: AppTheme.surfaceWhite,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
      ),
      title: Text(
        l10n.reportModerateTitle,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryNavy,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportModerateDesc,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textMuted,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: InputDecoration(labelText: l10n.reportStatusFieldLabel),
              items: [
                DropdownMenuItem(
                  value: 'Pending',
                  child: Text(l10n.reportStatusPending),
                ),
                DropdownMenuItem(
                  value: 'Reviewed',
                  child: Text(l10n.reportStatusReviewed),
                ),
                DropdownMenuItem(
                  value: 'Resolved',
                  child: Text(l10n.reportStatusResolved),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _status = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.reportModeratorKeyLabel,
                hintText: l10n.reportModeratorKeyHint,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              SafeNoticeBanner(
                message: _error!,
                tone: SafeNoticeTone.danger,
                icon: Icons.error_outline_rounded,
                padding: const EdgeInsets.all(10),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentTeal,
            foregroundColor: Colors.white,
          ),
          onPressed: _saving ? null : _submit,
          child: Text(l10n.commonUpdate),
        ),
      ],
    );
  }
}

/// Bottom sheet listing nearby OpenStreetMap police stations & hospitals with
/// in-place category filtering, async refresh, map selection, and directions.
void showNearbyHelpPointsSheet({
  required BuildContext context,
  required NearbyHelpPointsResult? result,
  required bool isLoading,
  required bool hasLocation,
  required String? categoryFilter,
  required ValueChanged<String?> onFilterChanged,
  required Future<NearbyHelpPointsResult?> Function() onRefresh,
  required ValueChanged<HelpPoint> onSelectPlace,
  required ValueChanged<HelpPoint> onOpenDirections,
  bool autoRefreshOnOpen = false,
}) {
  NearbyHelpPointsResult? currentResult = result;
  String? currentFilter = categoryFilter;
  bool loading = isLoading;
  bool didAutoRefresh = false;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusSheet)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          Future<void> triggerRefresh({bool force = false}) async {
            if (loading && !force) return;
            setSheetState(() => loading = true);
            final refreshed = await onRefresh();
            if (!sheetCtx.mounted) return;
            setSheetState(() {
              loading = false;
              if (refreshed != null) {
                currentResult = refreshed;
              }
            });
          }

          if (autoRefreshOnOpen && !didAutoRefresh) {
            didAutoRefresh = true;
            Future.microtask(() => triggerRefresh(force: true));
          }

          void selectFilter(String? nextFilter) {
            setSheetState(() => currentFilter = nextFilter);
            onFilterChanged(nextFilter);
          }

          final places = (currentResult?.places ?? []).where((p) {
            if (currentFilter == null) return true;
            if (currentFilter == 'police') return p.isPolice;
            if (currentFilter == 'hospital') return !p.isPolice;
            return true;
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.58,
            minChildSize: 0.38,
            maxChildSize: 0.88,
            builder: (_, scrollCtrl) {
              final l10n = LocaleController.l10nOf(sheetCtx);
              return SafeSheetScaffold(
                title: l10n.helpSheetTitle,
                subtitle: hasLocation
                    ? l10n.helpSheetCount(places.length)
                    : l10n.helpSheetGpsNeeded,
                headerTrailing: IconButton(
                  tooltip: l10n.helpRefreshTooltip,
                  icon: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.accentTeal,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded, color: AppTheme.primaryNavy),
                  onPressed: loading ? null : triggerRefresh,
                ),
                filterBar: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _HelpFilterChip(
                      label: l10n.mapFilterAll,
                      selected: currentFilter == null,
                      onSelected: () => selectFilter(null),
                    ),
                    _HelpFilterChip(
                      label: l10n.mapFilterPolice,
                      icon: Icons.local_police_rounded,
                      selected: currentFilter == 'police',
                      onSelected: () => selectFilter('police'),
                    ),
                    _HelpFilterChip(
                      label: l10n.mapFilterHospitals,
                      icon: Icons.local_hospital_rounded,
                      selected: currentFilter == 'hospital',
                      onSelected: () => selectFilter('hospital'),
                    ),
                  ],
                ),
                noticeBanner: SafeNoticeBanner(
                  message: (l10n.isEnglish && currentResult?.sourceNotice != null)
                      ? currentResult!.sourceNotice
                      : l10n.helpSourceNoticeDefault,
                  tone: SafeNoticeTone.neutral,
                  icon: Icons.public_rounded,
                  padding: const EdgeInsets.all(10),
                ),
                child: !hasLocation
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            l10n.helpGpsRequiredMsg,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                      )
                    : loading
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: AppTheme.accentTeal,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.helpFetchingMsg,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : (currentResult != null && !currentResult!.dataAvailable)
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.cloud_off_rounded,
                                        size: 38,
                                        color: AppTheme.alertRed,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        (l10n.isEnglish &&
                                                currentResult!.errorMessage != null)
                                            ? currentResult!.errorMessage!
                                            : l10n.helpOsmUnavailableMsg,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.alertRed,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.accentTeal,
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: triggerRefresh,
                                        icon: const Icon(Icons.refresh_rounded, size: 17),
                                        label: Text(l10n.commonRetry),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : places.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        l10n.helpNoneFoundMsg,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    controller: scrollCtrl,
                                    itemCount: places.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (_, idx) {
                                      final place = places[idx];
                                      final accent = place.isPolice
                                          ? AppTheme.infoBlue
                                          : AppTheme.alertRed;
                                      return SafeSurfaceCard(
                                        padding: EdgeInsets.zero,
                                        borderRadius: AppTheme.radiusControl,
                                        elevated: false,
                                        backgroundColor: AppTheme.surfaceSubtle,
                                        child: ListTile(
                                          contentPadding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 6,
                                          ),
                                          leading: Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: accent.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(11),
                                            ),
                                            child: Icon(
                                              place.isPolice
                                                  ? Icons.local_police_rounded
                                                  : Icons.local_hospital_rounded,
                                              color: accent,
                                              size: 21,
                                            ),
                                          ),
                                          title: Text(
                                            place.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.primaryNavy,
                                            ),
                                          ),
                                          subtitle: Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Text(
                                              '${l10n.helpCategoryLabel(place.category)} • ${l10n.formatDistanceAway(place.distanceMeters)}\n${place.locationText}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: AppTheme.textMuted,
                                                height: 1.3,
                                              ),
                                            ),
                                          ),
                                          isThreeLine: true,
                                          trailing: IconButton(
                                            tooltip: l10n.mapOpenDirections,
                                            icon: const Icon(
                                              Icons.directions_rounded,
                                              color: AppTheme.accentTeal,
                                            ),
                                            onPressed: () {
                                              Navigator.pop(ctx);
                                              onSelectPlace(place);
                                              onOpenDirections(place);
                                            },
                                          ),
                                          onTap: () {
                                            Navigator.pop(ctx);
                                            onSelectPlace(place);
                                          },
                                        ),
                                      );
                                    },
                                  ),
              );
            },
          );
        },
      );
    },
  );
}

class _HelpFilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onSelected;

  const _HelpFilterChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      avatar: icon != null
          ? Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppTheme.primaryNavy,
            )
          : null,
      selected: selected,
      showCheckmark: false,
      selectedColor: AppTheme.accentTeal,
      backgroundColor: AppTheme.surfaceSubtle,
      side: BorderSide(
        color: selected ? AppTheme.accentTeal : AppTheme.borderHairline,
      ),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? Colors.white : AppTheme.textDark,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

/// Bottom sheet listing nearby community safety reports with in-place refresh,
/// empty/loading states, and stale warnings.
void showNearbyReportsSheet({
  required BuildContext context,
  required NearbyReportsResult? result,
  required bool isLoading,
  required Future<NearbyReportsResult?> Function() onRefresh,
  required VoidCallback onOpenReportForm,
  required ValueChanged<CommunityReport> onSelectReport,
  bool autoRefreshOnOpen = false,
}) {
  NearbyReportsResult? currentResult = result;
  bool loading = isLoading;
  bool didAutoRefresh = false;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusSheet)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          Future<void> triggerRefresh({bool force = false}) async {
            if (loading && !force) return;
            setSheetState(() => loading = true);
            final refreshed = await onRefresh();
            if (!sheetCtx.mounted) return;
            setSheetState(() {
              loading = false;
              if (refreshed != null) {
                currentResult = refreshed;
              }
            });
          }

          if (autoRefreshOnOpen && !didAutoRefresh) {
            didAutoRefresh = true;
            Future.microtask(() => triggerRefresh(force: true));
          }

          final reports = currentResult?.reports ?? [];
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.56,
            minChildSize: 0.38,
            maxChildSize: 0.88,
            builder: (_, scrollCtrl) {
              final l10n = LocaleController.l10nOf(sheetCtx);
              return SafeSheetScaffold(
                title: l10n.reportsSheetTitle,
                subtitle: l10n.reportsSheetCount(reports.length),
                headerTrailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onOpenReportForm();
                      },
                      icon: const Icon(
                        Icons.add_alert_rounded,
                        size: 17,
                        color: AppTheme.warningAmber,
                      ),
                      label: Text(
                        l10n.mapActionReport,
                        style: const TextStyle(
                          color: AppTheme.warningAmber,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.reportsRefreshTooltip,
                      icon: loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.accentTeal,
                              ),
                            )
                          : const Icon(
                              Icons.refresh_rounded,
                              color: AppTheme.primaryNavy,
                            ),
                      onPressed: loading ? null : triggerRefresh,
                    ),
                  ],
                ),
                noticeBanner: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SafeNoticeBanner(
                      message: (l10n.isEnglish && currentResult?.disclaimer != null)
                          ? currentResult!.disclaimer
                          : l10n.reportsDefaultDisclaimer,
                      tone: SafeNoticeTone.warning,
                      icon: Icons.info_outline_rounded,
                      padding: const EdgeInsets.all(10),
                    ),
                    if (currentResult?.errorMessage != null && l10n.isEnglish) ...[
                      const SizedBox(height: 6),
                      Text(
                        currentResult!.errorMessage!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(color: AppTheme.accentTeal),
                      )
                    : reports.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 40,
                                    color: AppTheme.accentTeal,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    l10n.reportsEmptyTitle,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.reportsEmptySub,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.accentTeal,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      onOpenReportForm();
                                    },
                                    icon: const Icon(Icons.add_alert_rounded, size: 17),
                                    label: Text(l10n.reportsSubmitBtn),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            itemCount: reports.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, idx) {
                              final rep = reports[idx];
                              final info = categoryInfoFor(rep.category);
                              final distStr = rep.distanceMeters == null
                                  ? ''
                                  : l10n.formatDistanceAway(rep.distanceMeters!);
                              return SafeSurfaceCard(
                                padding: EdgeInsets.zero,
                                borderRadius: AppTheme.radiusControl,
                                elevated: false,
                                backgroundColor: AppTheme.surfaceSubtle,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  leading: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: info.color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(info.icon, color: info.color, size: 21),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.reportCategoryLabel(rep.category),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryNavy,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 120),
                                        child: SafeStatusPill(
                                          label: l10n.reportStatusLabel(rep.status),
                                          tone: _statusToneForReport(rep.status),
                                          maxLines: 2,
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${l10n.isEnglish ? rep.verificationNotice : l10n.reportUnverifiedBadge}'
                                      '${rep.isStale ? ' • ${l10n.reportOlderBadge}' : ''}'
                                      '${distStr.isNotEmpty ? ' • $distStr' : ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppTheme.textMuted,
                                  ),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    onSelectReport(rep);
                                  },
                                ),
                              );
                            },
                          ),
              );
            },
          );
        },
      );
    },
  );
}
