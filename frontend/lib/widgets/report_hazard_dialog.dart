// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../l10n/l10n_helpers.dart';
import '../services/community_reports_service.dart';
import '../services/language_service.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import 'common/safe_common_widgets.dart';

/// Stateful dialog allowing users to submit an anonymous community safety report.
/// Requests GPS location explicitly (never tracks continuously) and owns its controller safely.
class ReportHazardDialog extends StatefulWidget {
  final LatLng? initialLocation;
  final Future<LocationResult> Function()? locationFetcher;
  final http.Client? httpClient;

  const ReportHazardDialog({
    super.key,
    this.initialLocation,
    this.locationFetcher,
    this.httpClient,
  });

  @override
  State<ReportHazardDialog> createState() => _ReportHazardDialogState();
}

class _ReportHazardDialogState extends State<ReportHazardDialog> {
  late final TextEditingController _descCtrl;
  String _selectedCategory = kReportCategories.first.name;
  LatLng? _gpsPoint;
  bool _loadingGps = false;
  LocationResult? _gpsErrorResult;
  String? _gpsError;
  LocationErrorType? _gpsErrorType;
  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _descCtrl = TextEditingController();
    _gpsPoint = widget.initialLocation;
    if (_gpsPoint == null) {
      _requestPermissionAndLocation();
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestPermissionAndLocation() async {
    setState(() {
      _loadingGps = true;
      _gpsError = null;
      _gpsErrorType = null;
    });

    final fetcher = widget.locationFetcher ?? LocationService.getCurrentLocation;
    LocationResult res;
    try {
      res = await fetcher();
    } catch (e) {
      res = LocationResult.failure('Location error: $e', LocationErrorType.unknown);
    }

    if (!mounted) return;
    setState(() {
      _loadingGps = false;
      if (res.success && res.position != null) {
        _gpsPoint = res.position;
        _gpsErrorResult = null;
      } else {
        _gpsErrorResult = res;
        _gpsError = res.errorMessage ?? 'Unable to acquire GPS coordinates.';
        _gpsErrorType = res.errorType;
      }
    });
  }

  Future<void> _submit() async {
    final point = _gpsPoint;
    if (point == null || _submitting) return;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final created = await CommunityReportsService.submitReport(
        category: _selectedCategory,
        description: _descCtrl.text,
        location: point,
        client: widget.httpClient,
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      Navigator.of(context).pop(created);
    } on ReportException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = 'Unable to submit report: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = LocaleController.l10nOf(context);
    final gpsAcquired = _gpsPoint != null;
    final displayGpsError = _gpsErrorResult != null
        ? l10n.localizeLocationError(_gpsErrorResult!)
        : _gpsError;

    return AlertDialog(
      backgroundColor: AppTheme.surfaceWhite,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusSheet),
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 20, 16),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.warningAmberSurface,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.add_alert_rounded,
              color: AppTheme.warningAmber,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.reportDialogTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GPS Location & Permission Section
            SafeSurfaceCard(
              padding: const EdgeInsets.all(12),
              borderRadius: AppTheme.radiusControl,
              elevated: false,
              backgroundColor:
                  gpsAcquired ? AppTheme.accentTealSurface : AppTheme.alertRedSurface,
              borderColor: gpsAcquired
                  ? AppTheme.accentTeal.withValues(alpha: 0.35)
                  : AppTheme.alertRed.withValues(alpha: 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (_loadingGps)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.accentTeal,
                          ),
                        )
                      else
                        Icon(
                          gpsAcquired
                              ? Icons.gps_fixed_rounded
                              : Icons.gps_off_rounded,
                          size: 18,
                          color: gpsAcquired
                              ? AppTheme.accentTealDark
                              : AppTheme.alertRed,
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _loadingGps
                              ? l10n.reportRequestingGps
                              : gpsAcquired
                                  ? l10n.reportLocationCoords(
                                      _gpsPoint!.latitude.toStringAsFixed(5),
                                      _gpsPoint!.longitude.toStringAsFixed(5),
                                    )
                                  : l10n.reportGpsRequired,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: gpsAcquired
                                ? AppTheme.accentTealDark
                                : AppTheme.alertRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (displayGpsError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      displayGpsError,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.alertRed,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton.icon(
                          onPressed:
                              _loadingGps ? null : _requestPermissionAndLocation,
                          icon: const Icon(Icons.refresh_rounded, size: 15),
                          label: Text(
                            l10n.reportRetryGps,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        if (_gpsErrorType ==
                            LocationErrorType.permissionDeniedForever)
                          OutlinedButton(
                            onPressed: () => LocationService.openAppSettings(),
                            child: Text(
                              l10n.mapAppSettings,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        if (_gpsErrorType == LocationErrorType.serviceDisabled)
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
                ],
              ),
            ),
            const SizedBox(height: 14),

            Text(
              l10n.reportSelectCategory,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kReportCategories.map((cat) {
                final selected = _selectedCategory == cat.name;
                return ChoiceChip(
                  key: ValueKey('report_cat_${cat.name}'),
                  label: Text(l10n.reportCategoryLabel(cat.name)),
                  avatar: Icon(
                    cat.icon,
                    size: 16,
                    color: selected ? Colors.white : cat.color,
                  ),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: cat.color,
                  backgroundColor: AppTheme.surfaceSubtle,
                  side: BorderSide(
                    color: selected ? cat.color : AppTheme.borderHairline,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: selected ? Colors.white : AppTheme.textDark,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (_) =>
                      setState(() => _selectedCategory = cat.name),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            TextField(
              key: const ValueKey('report_description_field'),
              controller: _descCtrl,
              maxLines: 3,
              maxLength: 300,
              style: const TextStyle(fontSize: 14, color: AppTheme.textDark),
              decoration: InputDecoration(
                labelText: l10n.reportDescLabel,
                hintText: l10n.reportDescHint,
              ),
            ),

            if (_submitError != null) ...[
              const SizedBox(height: 10),
              SafeNoticeBanner(
                message: _submitError!,
                tone: SafeNoticeTone.danger,
                icon: Icons.error_outline_rounded,
                padding: const EdgeInsets.all(10),
              ),
            ],

            const SizedBox(height: 10),
            SafeNoticeBanner(
              message: l10n.reportAnonymousNotice,
              tone: SafeNoticeTone.neutral,
              icon: Icons.shield_outlined,
              padding: const EdgeInsets.all(10),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('report_cancel_btn'),
          onPressed: _submitting
              ? null
              : () {
                  FocusScope.of(context).unfocus();
                  Navigator.pop(context);
                },
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton(
          key: const ValueKey('report_submit_btn'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentTeal,
            foregroundColor: Colors.white,
          ),
          onPressed: (_gpsPoint != null && !_submitting) ? _submit : null,
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.reportSubmitButton),
        ),
      ],
    );
  }
}
