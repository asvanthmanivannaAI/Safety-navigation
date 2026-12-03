// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../models/user_guide_topic.dart';
import '../services/location_service.dart';
import '../services/safety_service.dart';
import '../services/sos_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common/safe_notice_banner.dart';
import '../widgets/common/safe_status_pill.dart';
import 'app_localizations.dart';

/// Localization lookup helpers that preserve canonical backend/API values
/// (`Broken Streetlight`, `Pending`, `Police Station`, factor IDs, etc.)
/// while rendering natural localized text in every supported language.
extension SafeRouteL10nHelpers on AppLocalizations {
  bool get isEnglish => localeName.startsWith('en');

  String reportCategoryLabel(String canonical) {
    switch (canonical) {
      case 'Broken Streetlight':
        return reportCatStreetlight;
      case 'Dark Road':
        return reportCatDarkRoad;
      case 'Harassment Concern':
        return reportCatHarassment;
      case 'Suspicious Activity':
        return reportCatSuspicious;
      case 'Road Obstruction':
        return reportCatObstruction;
      case 'Other':
        return reportCatOther;
      default:
        return canonical;
    }
  }

  String reportStatusLabel(String canonical) {
    switch (canonical.toLowerCase()) {
      case 'pending':
        return reportStatusPending;
      case 'reviewed':
        return reportStatusReviewed;
      case 'resolved':
        return reportStatusResolved;
      default:
        return canonical;
    }
  }

  String helpCategoryLabel(String canonical) {
    switch (canonical) {
      case 'Police Station':
        return helpCatPoliceStation;
      case 'Hospital':
        return helpCatHospital;
      default:
        return canonical;
    }
  }

  String mapFilterLabel(String canonical) {
    switch (canonical) {
      case 'All':
        return mapFilterAll;
      case 'Routes':
        return mapFilterRoutes;
      case 'Reports':
        return mapFilterReports;
      case 'Help Points':
        return mapFilterHelpPoints;
      case 'Police':
        return mapFilterPolice;
      case 'Hospitals':
        return mapFilterHospitals;
      case 'Safe Routes':
        return mapFilterSafeRoutes;
      case 'Well-Lit':
        return mapFilterWellLit;
      default:
        return canonical;
    }
  }

  String safetyFactorLabel(String factorId, String fallbackName) {
    switch (factorId) {
      case 'street_lighting':
        return factorLightingName;
      case 'community_reports':
        return factorReportsName;
      case 'road_characteristics':
        return factorRoadName;
      case 'emergency_proximity':
        return factorEmergencyName;
      case 'data_reliability':
        return factorReliabilityName;
      default:
        return fallbackName;
    }
  }

  String safetyFactorDetailsLabel(FactorScoreModel factor) {
    if (isEnglish && factor.details.isNotEmpty) return factor.details;
    switch (factor.factorId) {
      case 'street_lighting':
        final lower = factor.details.toLowerCase();
        return (lower.contains('night') || factor.score < 70)
            ? factorLightingNightDetail
            : factorLightingDayDetail;
      case 'community_reports':
        return factorReportsDetail;
      case 'road_characteristics':
        return factorRoadDetail;
      case 'emergency_proximity':
        return factorEmergencyDetail;
      case 'data_reliability':
        return factorReliabilityDetail;
      default:
        return factor.details;
    }
  }

  String riskLevelLabel(int score, [String? fallbackRisk]) {
    if (score >= 75) return riskLow;
    if (score >= 50) return riskMedium;
    return riskHigh;
  }

  String routeNameLabel(int routeIndex, String canonicalRouteName) {
    if (isEnglish && canonicalRouteName.isNotEmpty) return canonicalRouteName;
    return mapRouteNumber(routeIndex + 1);
  }

  String recommendationReasonLabel(ScoredRouteOptionModel option, int bestScore) {
    if (isEnglish && option.recommendationReason.isNotEmpty) {
      return mapRecommendationReasonPrefix(option.recommendationReason);
    }
    if (option.isRecommended) {
      final lightingScore = option.factors.isNotEmpty
          ? option.factors.first.score.round()
          : option.safetyScore;
      return mapRecommendationReasonPrefix(
        mapRecReasonFormatted(
          option.safetyScore,
          riskLevelLabel(option.safetyScore, option.riskLevel),
          lightingScore,
        ),
      );
    }
    final diff = (bestScore - option.safetyScore).abs();
    return mapRecommendationReasonPrefix(
      mapAltReasonFormatted(option.safetyScore, diff),
    );
  }

  String safetyTipLabel(String canonicalTip) {
    if (isEnglish) return canonicalTip;
    final lower = canonicalTip.toLowerCase();
    if (lower.contains('unlit') || lower.contains('primary lit')) {
      return safetyTipNight;
    }
    if (lower.contains('trusted contacts') || lower.contains('arrival time')) {
      return safetyTipContacts;
    }
    if (lower.contains('headphones') || lower.contains('attentive')) {
      return safetyTipVigilant;
    }
    if (lower.contains('sos button')) {
      return safetyTipSosReady;
    }
    return canonicalTip;
  }

  String safetyDisclaimerLabel(String? backendDisclaimer) {
    if (isEnglish && (backendDisclaimer ?? '').isNotEmpty) {
      return backendDisclaimer!;
    }
    return safetyDefaultDisclaimer;
  }

  String safetyDataNoticeLabel(String? backendNotice) {
    if (isEnglish && (backendNotice ?? '').isNotEmpty) {
      return backendNotice!;
    }
    return safetyDefaultDataNotice;
  }

  String formatRouteDistance(double distanceMeters) {
    if (distanceMeters < 1000) {
      return routeDistanceMeters(distanceMeters.round());
    }
    final km = (distanceMeters / 1000.0).toStringAsFixed(1);
    return routeDistanceKm(km);
  }

  String formatRouteDuration(double durationSeconds) {
    if (durationSeconds < 60) {
      return routeTimeLessOneMin;
    }
    final totalMinutes = (durationSeconds / 60.0).round();
    if (totalMinutes < 60) {
      return routeTimeMins(totalMinutes);
    }
    final hours = totalMinutes ~/ 60;
    final rem = totalMinutes % 60;
    return rem == 0 ? routeTimeHr(hours) : routeTimeHrMin(hours, rem);
  }

  String formatDistanceAway(double distanceMeters) {
    if (distanceMeters < 1000) {
      return distanceMetersAway(distanceMeters.round());
    }
    return distanceKmAway((distanceMeters / 1000.0).toStringAsFixed(1));
  }

  String localizeLocationError(LocationResult res) {
    if (isEnglish && (res.errorMessage ?? '').isNotEmpty) {
      return res.errorMessage!;
    }
    switch (res.errorType) {
      case LocationErrorType.serviceDisabled:
        return locationDisabledError;
      case LocationErrorType.permissionDenied:
        return locationDeniedError;
      case LocationErrorType.permissionDeniedForever:
        return locationDeniedForeverError;
      case LocationErrorType.timeout:
      case LocationErrorType.unknown:
      case null:
        return (res.errorMessage ?? '').isNotEmpty
            ? res.errorMessage!
            : mapWaitingGpsFix;
    }
  }

  String sosStatusBadgeLabel(SosStatus status) {
    switch (status) {
      case SosStatus.idle:
        return sosStatusReady;
      case SosStatus.pending:
        return sosStatusPending;
      case SosStatus.demoOnly:
        return sosStatusDemoOnly;
      case SosStatus.sent:
        return sosStatusSent;
      case SosStatus.failed:
        return sosStatusFailed;
      case SosStatus.cancelled:
        return sosStatusCancelled;
      case SosStatus.stopped:
        return sosStatusStopped;
    }
  }

  String sosBannerSubtitleLabel(SosStatus status, int selectedCount) {
    switch (status) {
      case SosStatus.idle:
        return sosBannerIdle(selectedCount);
      case SosStatus.pending:
        return sosBannerPending;
      case SosStatus.demoOnly:
        return sosBannerDemoOnly;
      case SosStatus.sent:
        return sosBannerSent;
      case SosStatus.failed:
        return sosBannerFailed;
      case SosStatus.cancelled:
        return sosBannerCancelled;
      case SosStatus.stopped:
        return sosBannerStopped;
    }
  }

  List<UserGuideTopic> localizedGuideTopics() {
    if (isEnglish) return kSafeRouteGuideTopics;
    return [
      UserGuideTopic(
        id: 'home_dashboard',
        shortLabel: guideHomeShort,
        title: guideHomeTitle,
        subtitle: guideHomeSubtitle,
        icon: Icons.home_rounded,
        accentColor: AppTheme.primaryNavy,
        badgeLabel: guideHomeBadge,
        badgeTone: SafeStatusTone.navy,
        summary: guideHomeSummary,
        steps: [
          guideHomeStep1,
          guideHomeStep2,
          guideHomeStep3,
          guideHomeStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.cloud_done_outlined,
            label: guideHomeHi1Label,
            value: guideHomeHi1Val,
            accentColor: AppTheme.accentTealDark,
          ),
          UserGuideHighlight(
            icon: Icons.grid_view_rounded,
            label: guideHomeHi2Label,
            value: guideHomeHi2Val,
            accentColor: AppTheme.primaryNavy,
          ),
        ],
        honestNoticeTitle: guideHomeNoticeTitle,
        honestNoticeMessage: guideHomeNoticeMsg,
        honestNoticeTone: SafeNoticeTone.info,
      ),
      UserGuideTopic(
        id: 'map_location',
        shortLabel: guideMapShort,
        title: guideMapTitle,
        subtitle: guideMapSubtitle,
        icon: Icons.my_location_rounded,
        accentColor: AppTheme.accentTealDark,
        badgeLabel: guideMapBadge,
        badgeTone: SafeStatusTone.teal,
        summary: guideMapSummary,
        steps: [
          guideMapStep1,
          guideMapStep2,
          guideMapStep3,
          guideMapStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.public_rounded,
            label: guideMapHi1Label,
            value: guideMapHi1Val,
            accentColor: AppTheme.accentTealDark,
          ),
          UserGuideHighlight(
            icon: Icons.lock_outline_rounded,
            label: guideMapHi2Label,
            value: guideMapHi2Val,
            accentColor: AppTheme.primaryNavy,
          ),
        ],
        honestNoticeTitle: guideMapNoticeTitle,
        honestNoticeMessage: guideMapNoticeMsg,
        honestNoticeTone: SafeNoticeTone.neutral,
      ),
      UserGuideTopic(
        id: 'destination_search',
        shortLabel: guideSearchShort,
        title: guideSearchTitle,
        subtitle: guideSearchSubtitle,
        icon: Icons.search_rounded,
        accentColor: AppTheme.accentTeal,
        badgeLabel: guideSearchBadge,
        badgeTone: SafeStatusTone.teal,
        summary: guideSearchSummary,
        steps: [
          guideSearchStep1,
          guideSearchStep2,
          guideSearchStep3,
          guideSearchStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.place_outlined,
            label: guideSearchHi1Label,
            value: guideSearchHi1Val,
            accentColor: AppTheme.accentTealDark,
          ),
          UserGuideHighlight(
            icon: Icons.touch_app_outlined,
            label: guideSearchHi2Label,
            value: guideSearchHi2Val,
            accentColor: AppTheme.primaryNavy,
          ),
        ],
        honestNoticeTitle: guideSearchNoticeTitle,
        honestNoticeMessage: guideSearchNoticeMsg,
        honestNoticeTone: SafeNoticeTone.neutral,
      ),
      UserGuideTopic(
        id: 'walking_routes',
        shortLabel: guideRoutesShort,
        title: guideRoutesTitle,
        subtitle: guideRoutesSubtitle,
        icon: Icons.directions_walk_rounded,
        accentColor: AppTheme.primaryNavy,
        badgeLabel: guideRoutesBadge,
        badgeTone: SafeStatusTone.blue,
        summary: guideRoutesSummary,
        steps: [
          guideRoutesStep1,
          guideRoutesStep2,
          guideRoutesStep3,
          guideRoutesStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.alt_route_rounded,
            label: guideRoutesHi1Label,
            value: guideRoutesHi1Val,
            accentColor: AppTheme.infoBlue,
          ),
          UserGuideHighlight(
            icon: Icons.timer_outlined,
            label: guideRoutesHi2Label,
            value: guideRoutesHi2Val,
            accentColor: AppTheme.accentTealDark,
          ),
        ],
        honestNoticeTitle: guideRoutesNoticeTitle,
        honestNoticeMessage: guideRoutesNoticeMsg,
        honestNoticeTone: SafeNoticeTone.neutral,
      ),
      UserGuideTopic(
        id: 'safety_scores',
        shortLabel: guideSafetyScoresShort,
        title: guideSafetyScoresTitle,
        subtitle: guideSafetyScoresSubtitle,
        icon: Icons.verified_user_outlined,
        accentColor: AppTheme.accentTealDark,
        badgeLabel: guideSafetyScoresBadge,
        badgeTone: SafeStatusTone.amber,
        summary: guideSafetyScoresSummary,
        steps: [
          guideSafetyScoresStep1,
          guideSafetyScoresStep2,
          guideSafetyScoresStep3,
          guideSafetyScoresStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.star_outline_rounded,
            label: guideSafetyScoresHi1Label,
            value: guideSafetyScoresHi1Val,
            accentColor: AppTheme.accentTealDark,
          ),
          UserGuideHighlight(
            icon: Icons.analytics_outlined,
            label: guideSafetyScoresHi2Label,
            value: guideSafetyScoresHi2Val,
            accentColor: AppTheme.warningAmber,
          ),
        ],
        honestNoticeTitle: guideSafetyScoresNoticeTitle,
        honestNoticeMessage: guideSafetyScoresNoticeMsg,
        honestNoticeTone: SafeNoticeTone.warning,
      ),
      UserGuideTopic(
        id: 'community_reports',
        shortLabel: guideReportsShort,
        title: guideReportsTitle,
        subtitle: guideReportsSubtitle,
        icon: Icons.report_problem_outlined,
        accentColor: AppTheme.warningAmber,
        badgeLabel: guideReportsBadge,
        badgeTone: SafeStatusTone.amber,
        summary: guideReportsSummary,
        steps: [
          guideReportsStep1,
          guideReportsStep2,
          guideReportsStep3,
          guideReportsStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.visibility_off_outlined,
            label: guideReportsHi1Label,
            value: guideReportsHi1Val,
            accentColor: AppTheme.accentTealDark,
          ),
          UserGuideHighlight(
            icon: Icons.schedule_rounded,
            label: guideReportsHi2Label,
            value: guideReportsHi2Val,
            accentColor: AppTheme.warningAmber,
          ),
        ],
        honestNoticeTitle: guideReportsNoticeTitle,
        honestNoticeMessage: guideReportsNoticeMsg,
        honestNoticeTone: SafeNoticeTone.warning,
      ),
      UserGuideTopic(
        id: 'nearby_help',
        shortLabel: guideNearbyHelpShort,
        title: guideNearbyHelpTitle,
        subtitle: guideNearbyHelpSubtitle,
        icon: Icons.local_hospital_rounded,
        accentColor: AppTheme.infoBlue,
        badgeLabel: guideNearbyHelpBadge,
        badgeTone: SafeStatusTone.blue,
        summary: guideNearbyHelpSummary,
        steps: [
          guideNearbyHelpStep1,
          guideNearbyHelpStep2,
          guideNearbyHelpStep3,
          guideNearbyHelpStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.local_police_outlined,
            label: guideNearbyHelpHi1Label,
            value: guideNearbyHelpHi1Val,
            accentColor: AppTheme.infoBlue,
          ),
          UserGuideHighlight(
            icon: Icons.directions_rounded,
            label: guideNearbyHelpHi2Label,
            value: guideNearbyHelpHi2Val,
            accentColor: AppTheme.accentTealDark,
          ),
        ],
        honestNoticeTitle: guideNearbyHelpNoticeTitle,
        honestNoticeMessage: guideNearbyHelpNoticeMsg,
        honestNoticeTone: SafeNoticeTone.info,
      ),
      UserGuideTopic(
        id: 'profile_contacts',
        shortLabel: guideProfileShort,
        title: guideProfileTitle,
        subtitle: guideProfileSubtitle,
        icon: Icons.contacts_rounded,
        accentColor: AppTheme.primaryNavy,
        badgeLabel: guideProfileBadge,
        badgeTone: SafeStatusTone.navy,
        summary: guideProfileSummary,
        steps: [
          guideProfileStep1,
          guideProfileStep2,
          guideProfileStep3,
          guideProfileStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.checklist_rounded,
            label: guideProfileHi1Label,
            value: guideProfileHi1Val,
            accentColor: AppTheme.accentTealDark,
          ),
          UserGuideHighlight(
            icon: Icons.phone_android_rounded,
            label: guideProfileHi2Label,
            value: guideProfileHi2Val,
            accentColor: AppTheme.primaryNavy,
          ),
        ],
        honestNoticeTitle: guideProfileNoticeTitle,
        honestNoticeMessage: guideProfileNoticeMsg,
        honestNoticeTone: SafeNoticeTone.info,
      ),
      UserGuideTopic(
        id: 'emergency_sos',
        shortLabel: guideSosShort,
        title: guideSosTitle,
        subtitle: guideSosSubtitle,
        icon: Icons.emergency_rounded,
        accentColor: AppTheme.alertRed,
        badgeLabel: guideSosBadge,
        badgeTone: SafeStatusTone.red,
        summary: guideSosSummary,
        steps: [
          guideSosStep1,
          guideSosStep2,
          guideSosStep3,
          guideSosStep4,
        ],
        highlights: [
          UserGuideHighlight(
            icon: Icons.verified_outlined,
            label: guideSosHi1Label,
            value: guideSosHi1Val,
            accentColor: AppTheme.alertRed,
          ),
          UserGuideHighlight(
            icon: Icons.sms_outlined,
            label: guideSosHi2Label,
            value: guideSosHi2Val,
            accentColor: AppTheme.primaryNavy,
          ),
        ],
        honestNoticeTitle: guideSosNoticeTitle,
        honestNoticeMessage: guideSosNoticeMsg,
        honestNoticeTone: SafeNoticeTone.danger,
      ),
    ];
  }
}
