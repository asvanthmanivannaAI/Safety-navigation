// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import 'api_service.dart';
import 'auth_service.dart';

class ReportCategoryInfo {
  final String name;
  final IconData icon;
  final Color color;

  const ReportCategoryInfo({
    required this.name,
    required this.icon,
    required this.color,
  });
}

const List<ReportCategoryInfo> kReportCategories = [
  ReportCategoryInfo(
    name: 'Broken Streetlight',
    icon: Icons.lightbulb_outline_rounded,
    color: Color(0xFFD97706),
  ),
  ReportCategoryInfo(
    name: 'Dark Road',
    icon: Icons.nightlight_round,
    color: Color(0xFF475569),
  ),
  ReportCategoryInfo(
    name: 'Harassment Concern',
    icon: Icons.report_problem_rounded,
    color: AppTheme.alertRed,
  ),
  ReportCategoryInfo(
    name: 'Suspicious Activity',
    icon: Icons.visibility_outlined,
    color: Color(0xFF9333EA),
  ),
  ReportCategoryInfo(
    name: 'Road Obstruction',
    icon: Icons.construction_rounded,
    color: Color(0xFFEA580C),
  ),
  ReportCategoryInfo(
    name: 'Other',
    icon: Icons.info_outline_rounded,
    color: AppTheme.primaryNavy,
  ),
];

ReportCategoryInfo categoryInfoFor(String category) {
  return kReportCategories.firstWhere(
    (c) => c.name == category,
    orElse: () => kReportCategories.last,
  );
}

class CommunityReport {
  final String id;
  final String category;
  final String? description;
  final LatLng point;
  final double? distanceMeters;
  final DateTime reportedAt;
  final DateTime expiresAt;
  final bool isStale;
  final bool isExpired;
  final String status; // 'Pending', 'Reviewed', 'Resolved'
  final bool isCommunitySubmitted;
  final bool isVerified;
  final bool isDemoData;
  final String verificationNotice;
  final String? staleWarning;

  const CommunityReport({
    required this.id,
    required this.category,
    this.description,
    required this.point,
    this.distanceMeters,
    required this.reportedAt,
    required this.expiresAt,
    required this.isStale,
    required this.isExpired,
    required this.status,
    this.isCommunitySubmitted = true,
    this.isVerified = false,
    this.isDemoData = false,
    required this.verificationNotice,
    this.staleWarning,
  });

  CommunityReport copyWith({
    String? status,
    double? distanceMeters,
  }) {
    return CommunityReport(
      id: id,
      category: category,
      description: description,
      point: point,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      reportedAt: reportedAt,
      expiresAt: expiresAt,
      isStale: isStale,
      isExpired: isExpired,
      status: status ?? this.status,
      isCommunitySubmitted: isCommunitySubmitted,
      isVerified: isVerified,
      isDemoData: isDemoData,
      verificationNotice: verificationNotice,
      staleWarning: staleWarning,
    );
  }

  String get formattedDistance {
    final d = distanceMeters;
    if (d == null) return '';
    if (d < 1000) return '${d.round()} m away';
    return '${(d / 1000.0).toStringAsFixed(1)} km away';
  }

  String get formattedTimestamp {
    final local = reportedAt.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}';
  }

  Color get statusColor {
    switch (status) {
      case 'Resolved':
        return AppTheme.accentTeal;
      case 'Reviewed':
        return const Color(0xFF0284C7);
      default:
        return const Color(0xFFD97706);
    }
  }

  factory CommunityReport.fromJson(Map<String, dynamic> json) {
    final reported = DateTime.tryParse(json['reported_at']?.toString() ?? '') ?? DateTime.now().toUtc();
    final expires = DateTime.tryParse(json['expires_at']?.toString() ?? '') ??
        reported.add(const Duration(days: 7));
    return CommunityReport(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Other',
      description: json['description']?.toString(),
      point: LatLng(
        (json['latitude'] as num).toDouble(),
        (json['longitude'] as num).toDouble(),
      ),
      distanceMeters: (json['distance_meters'] as num?)?.toDouble(),
      reportedAt: reported,
      expiresAt: expires,
      isStale: json['is_stale'] as bool? ?? false,
      isExpired: json['is_expired'] as bool? ?? false,
      status: json['status']?.toString() ?? 'Pending',
      isCommunitySubmitted: json['is_community_submitted'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      isDemoData: json['is_demo_data'] as bool? ?? false,
      verificationNotice: json['verification_notice']?.toString() ?? 'Community-submitted (Unverified)',
      staleWarning: json['stale_warning']?.toString(),
    );
  }
}

class NearbyReportsResult {
  final List<CommunityReport> reports;
  final bool isOfflineMode;
  final bool hasDemoData;
  final String disclaimer;
  final String? errorMessage;

  const NearbyReportsResult({
    required this.reports,
    required this.isOfflineMode,
    required this.hasDemoData,
    required this.disclaimer,
    this.errorMessage,
  });
}

class ReportException implements Exception {
  final String message;
  final bool isDuplicate;
  final bool isUnauthorized;

  const ReportException(
    this.message, {
    this.isDuplicate = false,
    this.isUnauthorized = false,
  });

  @override
  String toString() => message;
}

class CommunityReportsService {
  static const String defaultDisclaimer =
      'Community reports are user-submitted and NOT automatically verified. '
      'Conditions can change; always stay alert.';

  static const Distance _distance = Distance();

  /// Local in-session store used when backend is offline so users can still test
  /// submitting, viewing, duplicate-checking, and filtering on standalone devices.
  static final List<CommunityReport> _localReports = [];
  static bool _seededLocal = false;
  static final Map<String, ({NearbyReportsResult result, DateTime cachedAt})> _reportsCache = {};
  static final Map<String, Future<NearbyReportsResult>> _inFlightReports = {};
  static const Duration _reportsCacheTtl = Duration(minutes: 3);

  static String _cacheKey(LatLng center, double radiusMeters, String? category) =>
      '${center.latitude.toStringAsFixed(2)},${center.longitude.toStringAsFixed(2)}:${radiusMeters.round()}:${category ?? 'all'}';

  static NearbyReportsResult? getCachedNearbyReports({
    required LatLng center,
    double radiusMeters = 5000,
    String? category,
    DateTime? now,
  }) {
    final entry = _reportsCache[_cacheKey(center, radiusMeters, category)];
    if (entry == null) return null;
    if ((now ?? DateTime.now()).difference(entry.cachedAt) > _reportsCacheTtl) {
      return null;
    }
    return entry.result;
  }

  static void _ensureLocalSeeded() {
    if (_seededLocal) return;
    _seededLocal = true;
    final now = DateTime.now().toUtc();
    _localReports.addAll([
      CommunityReport(
        id: 'demo-local-1',
        category: 'Broken Streetlight',
        description: 'Sample demo report: Corner lamp flickering near pedestrian crossing.',
        point: const LatLng(12.9722, 77.5955),
        reportedAt: now.subtract(const Duration(hours: 4)),
        expiresAt: now.add(const Duration(days: 6, hours: 20)),
        isStale: false,
        isExpired: false,
        status: 'Pending',
        isDemoData: true,
        verificationNotice: 'Demo Sample (Unverified — For Demonstration Only)',
      ),
      CommunityReport(
        id: 'demo-local-2',
        category: 'Dark Road',
        description: 'Sample demo report: Unlit side lane segment after sunset.',
        point: const LatLng(12.9708, 77.5938),
        reportedAt: now.subtract(const Duration(hours: 60)),
        expiresAt: now.add(const Duration(days: 4, hours: 12)),
        isStale: true,
        isExpired: false,
        status: 'Reviewed',
        isDemoData: true,
        verificationNotice: 'Demo Sample (Unverified — For Demonstration Only)',
        staleWarning: 'Older report (>48h) — conditions may have changed.',
      ),
    ]);
  }

  /// Clears in-memory session report caches when switching accounts or logging out.
  static void clearSessionCache() {
    _localReports.clear();
    _reportsCache.clear();
    _inFlightReports.clear();
    _seededLocal = false;
  }

  @visibleForTesting
  static void resetLocalStore({bool includeDemo = true}) {
    _localReports.clear();
    _reportsCache.clear();
    _inFlightReports.clear();
    _seededLocal = !includeDemo;
    if (includeDemo) {
      _ensureLocalSeeded();
    }
  }

  static Future<NearbyReportsResult> fetchNearbyReports({
    required LatLng center,
    double radiusMeters = 5000,
    String? category,
    http.Client? client,
  }) async {
    final key = _cacheKey(center, radiusMeters, category);
    if (client == null) {
      final existing = _inFlightReports[key];
      if (existing != null) return existing;
    }

    final future = _fetchNearbyReportsInternal(
      center: center,
      radiusMeters: radiusMeters,
      category: category,
      client: client,
    );

    if (client == null) {
      _inFlightReports[key] = future;
    }

    try {
      final res = await future;
      if (client == null && !res.isOfflineMode) {
        _reportsCache[key] = (result: res, cachedAt: DateTime.now());
      }
      return res;
    } finally {
      if (client == null) {
        _inFlightReports.remove(key);
      }
    }
  }

  static Future<NearbyReportsResult> _fetchNearbyReportsInternal({
    required LatLng center,
    double radiusMeters = 5000,
    String? category,
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final queryParams = <String, String>{
      'lat': center.latitude.toString(),
      'lng': center.longitude.toString(),
      'radius_meters': radiusMeters.toString(),
      'include_demo': (!AuthService.instance.isAuthenticated).toString(),
      'category': ?category,
    };
    final uri = Uri.parse('${ApiService.baseUrl}/reports/nearby').replace(queryParameters: queryParams);

    try {
      final response = await httpClient.get(uri).timeout(const Duration(milliseconds: 2500));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final rawList = data['reports'] as List<dynamic>? ?? [];
        final parsed = rawList.map((r) => CommunityReport.fromJson(r as Map<String, dynamic>)).toList();
        return NearbyReportsResult(
          reports: parsed,
          isOfflineMode: false,
          hasDemoData: data['has_demo_data'] as bool? ?? false,
          disclaimer: data['disclaimer']?.toString() ?? defaultDisclaimer,
        );
      } else {
        return _fetchLocalFallback(
          center: center,
          radiusMeters: radiusMeters,
          category: category,
          errorMessage: 'Backend returned HTTP ${response.statusCode}; showing local offline store.',
        );
      }
    } on SocketException {
      return _fetchLocalFallback(
        center: center,
        radiusMeters: radiusMeters,
        category: category,
        errorMessage: 'Backend offline — showing locally stored & demo reports.',
      );
    } on TimeoutException {
      return _fetchLocalFallback(
        center: center,
        radiusMeters: radiusMeters,
        category: category,
        errorMessage: 'Backend request timed out — showing locally stored & demo reports.',
      );
    } catch (e) {
      return _fetchLocalFallback(
        center: center,
        radiusMeters: radiusMeters,
        category: category,
        errorMessage: 'Unable to sync reports ($e); showing local store.',
      );
    } finally {
      if (client == null) httpClient.close();
    }
  }

  static NearbyReportsResult _fetchLocalFallback({
    required LatLng center,
    required double radiusMeters,
    String? category,
    String? errorMessage,
  }) {
    _ensureLocalSeeded();
    final now = DateTime.now().toUtc();
    final matched = <CommunityReport>[];

    for (final r in _localReports) {
      if (now.isAfter(r.expiresAt)) continue;
      if (category != null && r.category != category) continue;
      final dist = _distance.as(LengthUnit.Meter, center, r.point);
      if (dist <= radiusMeters) {
        matched.add(r.copyWith(distanceMeters: dist));
      }
    }

    matched.sort((a, b) => (a.distanceMeters ?? 0).compareTo(b.distanceMeters ?? 0));
    return NearbyReportsResult(
      reports: matched,
      isOfflineMode: true,
      hasDemoData: matched.any((r) => r.isDemoData),
      disclaimer: defaultDisclaimer,
      errorMessage: errorMessage,
    );
  }

  static Future<CommunityReport> submitReport({
    required String category,
    String? description,
    required LatLng location,
    http.Client? client,
  }) async {
    final cleanDesc = description?.trim();
    final payload = {
      'category': category,
      if (cleanDesc != null && cleanDesc.isNotEmpty) 'description': cleanDesc,
      'latitude': location.latitude,
      'longitude': location.longitude,
    };

    final httpClient = client ?? http.Client();
    final uri = Uri.parse('${ApiService.baseUrl}/reports');

    try {
      final response = await httpClient
          .post(
            uri,
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return CommunityReport.fromJson(data);
      } else if (response.statusCode == 409) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        throw ReportException(
          data['detail']?.toString() ?? 'A similar report was already submitted nearby recently.',
          isDuplicate: true,
        );
      } else if (response.statusCode == 422 || response.statusCode == 400) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        throw ReportException(data['detail']?.toString() ?? 'Invalid report submission.');
      } else {
        return _submitLocalFallback(category: category, description: cleanDesc, location: location);
      }
    } on ReportException {
      rethrow;
    } on SocketException {
      return _submitLocalFallback(category: category, description: cleanDesc, location: location);
    } on TimeoutException {
      return _submitLocalFallback(category: category, description: cleanDesc, location: location);
    } finally {
      if (client == null) httpClient.close();
    }
  }

  static CommunityReport _submitLocalFallback({
    required String category,
    String? description,
    required LatLng location,
  }) {
    _ensureLocalSeeded();
    final now = DateTime.now().toUtc();

    for (final existing in _localReports) {
      if (existing.category != category) continue;
      if (now.isAfter(existing.expiresAt)) continue;
      if (now.difference(existing.reportedAt).inMinutes.abs() <= 30) {
        final dist = _distance.as(LengthUnit.Meter, location, existing.point);
        if (dist <= 50.0) {
          throw ReportException(
            "A '$category' report was already submitted nearby (${dist.round()}m away) within the last 30 minutes.",
            isDuplicate: true,
          );
        }
      }
    }

    final created = CommunityReport(
      id: 'local-rep-${now.microsecondsSinceEpoch}',
      category: category,
      description: (description != null && description.isNotEmpty) ? description : null,
      point: location,
      distanceMeters: 0.0,
      reportedAt: now,
      expiresAt: now.add(const Duration(days: 7)),
      isStale: false,
      isExpired: false,
      status: 'Pending',
      isCommunitySubmitted: true,
      isVerified: false,
      isDemoData: false,
      verificationNotice: 'Saved Locally (Backend Offline) — Unverified',
    );
    _localReports.add(created);
    return created;
  }

  static Future<CommunityReport> updateReportStatus({
    required String reportId,
    required String status,
    required String moderatorToken,
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final uri = Uri.parse('${ApiService.baseUrl}/reports/$reportId/status');

    try {
      final response = await httpClient
          .patch(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-Moderator-Token': moderatorToken.trim(),
            },
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return CommunityReport.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else if (response.statusCode == 403) {
        throw const ReportException(
          'Moderator authorization failed. Valid moderator key required.',
          isUnauthorized: true,
        );
      } else {
        throw ReportException('Failed to update status (HTTP ${response.statusCode}).');
      }
    } on ReportException {
      rethrow;
    } catch (e) {
      // Local moderation fallback for offline mode
      if (moderatorToken.trim() != 'saferoute-mod-demo') {
        throw const ReportException(
          'Moderator authorization failed. Valid moderator key required.',
          isUnauthorized: true,
        );
      }
      final idx = _localReports.indexWhere((r) => r.id == reportId);
      if (idx == -1) {
        throw ReportException('Unable to update status ($e).');
      }
      final updated = _localReports[idx].copyWith(status: status);
      _localReports[idx] = updated;
      return updated;
    } finally {
      if (client == null) httpClient.close();
    }
  }
}
