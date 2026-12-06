// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'emergency_contacts_service.dart';
import 'language_service.dart';
import 'location_service.dart';

/// Honest delivery states required for transparent Stage 8 SOS status reporting.
enum SosStatus {
  idle,
  pending,
  demoOnly,
  sent,
  failed,
  cancelled,
  stopped,
}

extension SosStatusMetadata on SosStatus {
  String get badgeText {
    switch (this) {
      case SosStatus.idle:
        return 'READY';
      case SosStatus.pending:
        return 'PENDING';
      case SosStatus.demoOnly:
        return 'DEMO ONLY';
      case SosStatus.sent:
        return 'OPENED IN APP (PRESS SEND)';
      case SosStatus.failed:
        return 'FAILED';
      case SosStatus.cancelled:
        return 'CANCELLED';
      case SosStatus.stopped:
        return 'STOPPED';
    }
  }

  Color get badgeColor {
    switch (this) {
      case SosStatus.idle:
        return AppTheme.primaryNavy;
      case SosStatus.pending:
        return const Color(0xFFD97706); // Amber
      case SosStatus.demoOnly:
        return const Color(0xFF7C3AED); // Honest Purple indicator for Demo Mode
      case SosStatus.sent:
        return AppTheme.infoBlue;
      case SosStatus.failed:
        return AppTheme.alertRed;
      case SosStatus.cancelled:
      case SosStatus.stopped:
        return const Color(0xFF475569); // Slate
    }
  }

  IconData get icon {
    switch (this) {
      case SosStatus.idle:
        return Icons.shield_outlined;
      case SosStatus.pending:
        return Icons.hourglass_top_rounded;
      case SosStatus.demoOnly:
        return Icons.science_outlined;
      case SosStatus.sent:
        return Icons.open_in_new_rounded;
      case SosStatus.failed:
        return Icons.error_outline_rounded;
      case SosStatus.cancelled:
      case SosStatus.stopped:
        return Icons.stop_circle_outlined;
    }
  }
}

SosStatus parseSosStatus(String? raw) {
  switch (raw?.toLowerCase()) {
    case 'pending':
      return SosStatus.pending;
    case 'sent':
      return SosStatus.sent;
    case 'failed':
      return SosStatus.failed;
    case 'demo_only':
      return SosStatus.demoOnly;
    case 'cancelled':
      return SosStatus.cancelled;
    case 'stopped':
      return SosStatus.stopped;
    default:
      return SosStatus.demoOnly;
  }
}

class SosContactDeliveryStatus {
  final String contactId;
  final String contactName;
  final String phone;
  final SosStatus status;
  final String channel;
  final String detail;

  const SosContactDeliveryStatus({
    required this.contactId,
    required this.contactName,
    required this.phone,
    required this.status,
    required this.channel,
    required this.detail,
  });

  factory SosContactDeliveryStatus.fromJson(Map<String, dynamic> json) {
    return SosContactDeliveryStatus(
      contactId: json['contact_id']?.toString() ?? '',
      contactName: json['contact_name']?.toString() ?? 'Contact',
      phone: json['phone']?.toString() ?? '',
      status: parseSosStatus(json['status']?.toString()),
      channel: json['channel']?.toString() ?? 'unknown',
      detail: json['detail']?.toString() ?? '',
    );
  }
}

class SosAlertState {
  final String? alertId;
  final SosStatus status;
  final String statusLabel;
  final bool isDemoMode;
  final bool emergencyServicesNotified;
  final LatLng? location;
  final double? accuracyMeters;
  final bool includeLocation;
  final String? googleMapsLink;
  final String preparedMessage;
  final List<EmergencyContact> selectedContacts;
  final List<SosContactDeliveryStatus> contactStatuses;
  final String honestNotice;
  final String? errorDetails;
  final DateTime timestamp;

  const SosAlertState({
    this.alertId,
    required this.status,
    required this.statusLabel,
    this.isDemoMode = true,
    this.emergencyServicesNotified = false,
    this.location,
    this.accuracyMeters,
    required this.includeLocation,
    this.googleMapsLink,
    required this.preparedMessage,
    required this.selectedContacts,
    required this.contactStatuses,
    required this.honestNotice,
    this.errorDetails,
    required this.timestamp,
  });

  SosAlertState copyWith({
    String? alertId,
    SosStatus? status,
    String? statusLabel,
    bool? isDemoMode,
    LatLng? location,
    double? accuracyMeters,
    bool? includeLocation,
    String? googleMapsLink,
    String? preparedMessage,
    List<EmergencyContact>? selectedContacts,
    List<SosContactDeliveryStatus>? contactStatuses,
    String? honestNotice,
    String? errorDetails,
  }) {
    return SosAlertState(
      alertId: alertId ?? this.alertId,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      emergencyServicesNotified: false,
      location: location ?? this.location,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      includeLocation: includeLocation ?? this.includeLocation,
      googleMapsLink: googleMapsLink ?? this.googleMapsLink,
      preparedMessage: preparedMessage ?? this.preparedMessage,
      selectedContacts: selectedContacts ?? this.selectedContacts,
      contactStatuses: contactStatuses ?? this.contactStatuses,
      honestNotice: honestNotice ?? this.honestNotice,
      errorDetails: errorDetails ?? this.errorDetails,
      timestamp: timestamp,
    );
  }
}

class SosException implements Exception {
  final String message;
  const SosException(this.message);

  @override
  String toString() => message;
}

/// Service orchestrating Stage 8 SOS alert preparation, Google Maps links,
/// explicit-consent backend dispatch, honest status handling, and device SMS/Share handoffs.
class SosService {
  static const MethodChannel _deviceChannel = MethodChannel('com.saferoute.saferoute_app/device_actions');

  /// Standard clickable Google Maps URL from coordinates.
  static String buildGoogleMapsLink(LatLng location) {
    return 'https://maps.google.com/?q=${location.latitude.toStringAsFixed(6)},${location.longitude.toStringAsFixed(6)}';
  }

  /// Resolves a valid supported language code defaulting cleanly to `'en'`.
  static String _resolveLang(String? languageCode) {
    final candidate =
        (languageCode ?? LocaleController.instance.languageCode).trim().toLowerCase();
    final base = candidate.split(RegExp('[-_]')).first;
    return LocaleController.isSupported(base)
        ? base
        : LocaleController.defaultLanguageCode;
  }

  /// Prepares the transparent emergency alert message text.
  /// When a non-English app language is active, outputs the message in the selected
  /// language followed by concise English while preserving coordinates, Maps link,
  /// custom note, and manual-Send disclosure.
  static String buildSosMessage({
    String userName = 'SafeRoute User',
    LatLng? location,
    required bool includeLocation,
    String? customNote,
    String? languageCode,
  }) {
    final resolvedCode = _resolveLang(languageCode);
    final enL10n = lookupAppLocalizations(const Locale('en'));

    String buildSingleLanguage(AppLocalizations loc) {
      final buffer = StringBuffer(loc.sosSmsLead(userName));
      if (includeLocation && location != null) {
        final latStr = location.latitude.toStringAsFixed(6);
        final lngStr = location.longitude.toStringAsFixed(6);
        final link = buildGoogleMapsLink(location);
        buffer.write(loc.sosSmsGpsPart(latStr, lngStr, link));
      } else if (!includeLocation) {
        buffer.write(loc.sosSmsOmittedPart);
      } else {
        buffer.write(loc.sosSmsUnavailablePart);
      }
      if (customNote != null && customNote.trim().isNotEmpty) {
        buffer.write(loc.sosSmsNotePart(customNote.trim()));
      }
      buffer.write(loc.sosSmsTail);
      return buffer.toString();
    }

    final englishMessage = buildSingleLanguage(enL10n);
    if (resolvedCode == 'en') {
      return englishMessage;
    }

    final localizedL10n = lookupAppLocalizations(Locale(resolvedCode));
    final localizedMessage = buildSingleLanguage(localizedL10n);
    return '$localizedMessage\n\nEN: $englishMessage';
  }

  /// Sanitizes phone numbers and builds a clean `sms:` URI with `%20`-encoded body.
  static Uri buildSmsUri({
    required List<EmergencyContact> contacts,
    required String message,
  }) {
    final cleanedNumbers = contacts
        .map((c) => c.phone.replaceAll(RegExp(r'[^0-9+]'), ''))
        .where((p) => p.isNotEmpty)
        .toList();

    final recipients = cleanedNumbers.join(',');
    final encodedBody = Uri.encodeComponent(message);
    return Uri.parse('sms:$recipients?body=$encodedBody');
  }

  /// Obtains live GPS coordinates on explicit SOS trigger using the existing Stage 3 LocationService.
  static Future<LocationResult> acquireSosLocation() {
    return LocationService.getCurrentLocation();
  }

  static Map<String, String> _sosHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final auth = AuthService.instance;
    final token = auth.currentSession?.accessToken;
    if (auth.isAuthenticated && token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Submits a consent-confirmed SOS alert to the backend and handles network/server failures honestly.
  static Future<SosAlertState> triggerSosAlert({
    required String userName,
    required LatLng? location,
    double? accuracyMeters,
    required bool includeLocation,
    required List<EmergencyContact> contacts,
    String? customNote,
    required bool explicitConsentConfirmed,
    String? languageCode,
    http.Client? client,
  }) async {
    final resolvedCode = _resolveLang(languageCode);
    final l10n = lookupAppLocalizations(Locale(resolvedCode));
    if (!explicitConsentConfirmed) {
      throw const SosException(
        'Explicit confirmation is required before sharing location or preparing an SOS alert.',
      );
    }
    if (contacts.isEmpty) {
      throw const SosException(
        'Please select at least one trusted emergency contact before activating SOS.',
      );
    }

    final preparedMessage = buildSosMessage(
      userName: userName,
      location: location,
      includeLocation: includeLocation,
      customNote: customNote,
      languageCode: resolvedCode,
    );
    final mapsLink = (includeLocation && location != null) ? buildGoogleMapsLink(location) : null;

    final httpClient = client ?? http.Client();
    final uri = Uri.parse('${ApiService.baseUrl}/sos/trigger');
    final payload = {
      'user_name': userName,
      'location': (includeLocation && location != null)
          ? {
              'latitude': location.latitude,
              'longitude': location.longitude,
              'accuracy_meters': ?accuracyMeters,
            }
          : null,
      'include_location': includeLocation,
      'contacts': contacts
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'phone': c.phone,
                'relation': c.relation,
              })
          .toList(),
      if (customNote != null && customNote.trim().isNotEmpty) 'custom_note': customNote.trim(),
      'explicit_consent_confirmed': explicitConsentConfirmed,
    };

    try {
      final response = await httpClient
          .post(
            uri,
            headers: _sosHeaders(),
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final parsedStatus = parseSosStatus(data['status']?.toString());
        final contactsJson = data['contact_statuses'] as List<dynamic>? ?? [];
        final parsedContacts = contactsJson
            .map((e) => SosContactDeliveryStatus.fromJson(e as Map<String, dynamic>))
            .toList();

        return SosAlertState(
          alertId: data['alert_id']?.toString(),
          status: parsedStatus,
          statusLabel: resolvedCode == 'en'
              ? (data['status_label']?.toString() ?? parsedStatus.badgeText)
              : l10n.sosStatusDemoOnly,
          isDemoMode: data['is_demo_mode'] as bool? ?? true,
          emergencyServicesNotified: data['emergency_services_notified'] as bool? ?? false,
          location: location,
          accuracyMeters: accuracyMeters,
          includeLocation: includeLocation,
          googleMapsLink: data['google_maps_link']?.toString() ?? mapsLink,
          preparedMessage: resolvedCode == 'en'
              ? (data['prepared_message']?.toString() ?? preparedMessage)
              : preparedMessage,
          selectedContacts: contacts,
          contactStatuses: parsedContacts,
          honestNotice: resolvedCode == 'en'
              ? (data['honest_notice']?.toString() ?? l10n.sosNoticeDemoOnly)
              : l10n.sosNoticeDemoOnly,
          timestamp: DateTime.now(),
        );
      } else {
        return _buildOfflineFailedState(
          location: location,
          accuracyMeters: accuracyMeters,
          includeLocation: includeLocation,
          mapsLink: mapsLink,
          preparedMessage: preparedMessage,
          contacts: contacts,
          l10n: l10n,
          errorDetails: 'Backend responded with status HTTP ${response.statusCode}.',
        );
      }
    } on SocketException {
      return _buildOfflineFailedState(
        location: location,
        accuracyMeters: accuracyMeters,
        includeLocation: includeLocation,
        mapsLink: mapsLink,
        preparedMessage: preparedMessage,
        contacts: contacts,
        l10n: l10n,
        errorDetails: 'No internet connection or SafeRoute backend is offline.',
      );
    } on TimeoutException {
      return _buildOfflineFailedState(
        location: location,
        accuracyMeters: accuracyMeters,
        includeLocation: includeLocation,
        mapsLink: mapsLink,
        preparedMessage: preparedMessage,
        contacts: contacts,
        l10n: l10n,
        errorDetails: 'Connection to SafeRoute backend timed out.',
      );
    } catch (e) {
      return _buildOfflineFailedState(
        location: location,
        accuracyMeters: accuracyMeters,
        includeLocation: includeLocation,
        mapsLink: mapsLink,
        preparedMessage: preparedMessage,
        contacts: contacts,
        l10n: l10n,
        errorDetails: 'Dispatch error: $e',
      );
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  static SosAlertState _buildOfflineFailedState({
    required LatLng? location,
    required double? accuracyMeters,
    required bool includeLocation,
    required String? mapsLink,
    required String preparedMessage,
    required List<EmergencyContact> contacts,
    required AppLocalizations l10n,
    required String errorDetails,
  }) {
    final failedContacts = contacts
        .map(
          (c) => SosContactDeliveryStatus(
            contactId: c.id,
            contactName: c.name,
            phone: c.phone,
            status: SosStatus.failed,
            channel: 'backend_unreachable',
            detail: l10n.sosStatusLabelFailedLocal,
          ),
        )
        .toList();

    return SosAlertState(
      alertId: null,
      status: SosStatus.failed,
      statusLabel: l10n.sosStatusLabelFailedLocal,
      isDemoMode: false,
      emergencyServicesNotified: false,
      location: location,
      accuracyMeters: accuracyMeters,
      includeLocation: includeLocation,
      googleMapsLink: mapsLink,
      preparedMessage: preparedMessage,
      selectedContacts: contacts,
      contactStatuses: failedContacts,
      errorDetails: errorDetails,
      honestNotice: l10n.sosNoticeFailedLocal(errorDetails),
      timestamp: DateTime.now(),
    );
  }

  /// Cancels or stops an alert locally and notifies backend best-effort if an alertId exists.
  static Future<SosAlertState> cancelOrStopAlert({
    required SosAlertState current,
    required bool stop,
    String? reason,
    String? languageCode,
    http.Client? client,
  }) async {
    final resolvedCode = _resolveLang(languageCode);
    final l10n = lookupAppLocalizations(Locale(resolvedCode));
    final targetStatus = stop ? SosStatus.stopped : SosStatus.cancelled;
    final label = stop ? l10n.sosStatusLabelStopped : l10n.sosStatusLabelCancelled;
    final notice = stop ? l10n.sosNoticeStopped : l10n.sosNoticeCancelled;

    final updatedContacts = current.contactStatuses
        .map(
          (c) => SosContactDeliveryStatus(
            contactId: c.contactId,
            contactName: c.contactName,
            phone: c.phone,
            status: targetStatus,
            channel: c.channel,
            detail: label,
          ),
        )
        .toList();

    if (current.alertId != null) {
      final httpClient = client ?? http.Client();
      final endpoint = stop ? 'stop' : 'cancel';
      final uri = Uri.parse('${ApiService.baseUrl}/sos/${current.alertId}/$endpoint');
      try {
        await httpClient
            .post(
              uri,
              headers: _sosHeaders(),
              body: jsonEncode({'reason': reason ?? label}),
            )
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        // Local cancellation/stop still takes immediate effect
      } finally {
        if (client == null) httpClient.close();
      }
    }

    return current.copyWith(
      status: targetStatus,
      statusLabel: label,
      contactStatuses: updatedContacts,
      honestNotice: notice,
    );
  }

  /// Records a user-confirmed handoff to the device's native messaging or sharing app.
  static Future<SosAlertState> recordDeviceHandoff({
    required SosAlertState current,
    required String channel,
    String? languageCode,
    http.Client? client,
  }) async {
    final resolvedCode = _resolveLang(languageCode);
    final l10n = lookupAppLocalizations(Locale(resolvedCode));
    final updatedContacts = current.contactStatuses
        .map(
          (c) => SosContactDeliveryStatus(
            contactId: c.contactId,
            contactName: c.contactName,
            phone: c.phone,
            status: SosStatus.sent,
            channel: channel,
            detail: l10n.sosStatusLabelHandedOff(channel),
          ),
        )
        .toList();

    if (current.alertId != null) {
      final httpClient = client ?? http.Client();
      final uri = Uri.parse('${ApiService.baseUrl}/sos/${current.alertId}/handoff');
      try {
        await httpClient
            .post(
              uri,
              headers: _sosHeaders(),
              body: jsonEncode({'channel': channel}),
            )
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        // Non-fatal if backend is offline
      } finally {
        if (client == null) httpClient.close();
      }
    }

    return current.copyWith(
      status: SosStatus.sent,
      statusLabel: l10n.sosStatusLabelHandedOff(channel),
      contactStatuses: updatedContacts,
      honestNotice: l10n.sosNoticeHandedOff(channel),
    );
  }

  /// Launches the device SMS app pre-filled with recipient numbers and SOS body.
  static Future<bool> openDeviceSmsApp(List<EmergencyContact> contacts, String message) async {
    final cleanedNumbers = contacts
        .map((c) => c.phone.replaceAll(RegExp(r'[^0-9+]'), ''))
        .where((p) => p.isNotEmpty)
        .join(',');
    try {
      final result = await _deviceChannel.invokeMethod<bool>('openSms', {
        'recipients': cleanedNumbers,
        'body': message,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Invokes Android system Share sheet (`Intent.ACTION_SEND`) for sharing alert across installed apps.
  static Future<bool> openDeviceShareSheet(String message) async {
    try {
      final result = await _deviceChannel.invokeMethod<bool>('shareText', {
        'text': message,
        'subject': 'SafeRoute Emergency SOS Alert',
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Opens phone dialer (`ACTION_DIAL` / `tel:`) WITHOUT placing an automatic call; requires explicit confirmation first.
  static Future<bool> openPhoneDialer(String number) async {
    final cleaned = number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) return false;
    try {
      final result = await _deviceChannel.invokeMethod<bool>('openDialer', {
        'number': cleaned,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Google Maps link externally.
  static Future<bool> openGoogleMapsLink(String url) async {
    try {
      final result = await _deviceChannel.invokeMethod<bool>('openUrl', {
        'url': url,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}
