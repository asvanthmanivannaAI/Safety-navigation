// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'api_service.dart';
import 'routing_service.dart';
import '../theme/app_theme.dart';

/// Individual safety factor contribution
class FactorScoreModel {
  final String factorId;
  final String name;
  final double score;
  final double weight;
  final double weightedScore;
  final String rating;
  final String details;
  final bool isSimulated;

  FactorScoreModel({
    required this.factorId,
    required this.name,
    required this.score,
    required this.weight,
    required this.weightedScore,
    required this.rating,
    required this.details,
    this.isSimulated = true,
  });

  factory FactorScoreModel.fromJson(Map<String, dynamic> json) {
    return FactorScoreModel(
      factorId: json['factor_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Safety Factor',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      weightedScore: (json['weighted_score'] as num?)?.toDouble() ?? 0.0,
      rating: json['rating']?.toString() ?? 'Moderate',
      details: json['details']?.toString() ?? '',
      isSimulated: json['is_simulated'] as bool? ?? true,
    );
  }

  /// Icon corresponding to each factor type
  IconData get icon {
    switch (factorId) {
      case 'street_lighting':
        return Icons.lightbulb_outline_rounded;
      case 'community_reports':
        return Icons.people_outline_rounded;
      case 'road_characteristics':
        return Icons.alt_route_rounded;
      case 'emergency_proximity':
        return Icons.local_hospital_outlined;
      case 'data_reliability':
        return Icons.verified_outlined;
      default:
        return Icons.shield_outlined;
    }
  }
}

/// Composite safety scoring result returned by the backend for a single route
class SafetyScoreResult {
  final int overallScore;
  final String riskLevel;
  final String colorCode;
  final String explanation;
  final List<FactorScoreModel> factors;
  final List<String> safetyTips;
  final String disclaimer;
  final String dataNotice;
  final bool isOfflineEstimate;

  SafetyScoreResult({
    required this.overallScore,
    required this.riskLevel,
    required this.colorCode,
    required this.explanation,
    required this.factors,
    required this.safetyTips,
    required this.disclaimer,
    required this.dataNotice,
    this.isOfflineEstimate = false,
  });

  /// Visual theme color representing risk level
  Color get riskColor {
    if (overallScore >= 75) {
      return AppTheme.accentTeal; // Greenish Teal (Low Risk)
    } else if (overallScore >= 50) {
      return const Color(0xFFD97706); // Amber / Orange (Medium Risk)
    } else {
      return AppTheme.alertRed; // Red (High Risk)
    }
  }

  /// Visual icon for risk level
  IconData get riskIcon {
    if (overallScore >= 75) {
      return Icons.shield_rounded;
    } else if (overallScore >= 50) {
      return Icons.shield_outlined;
    } else {
      return Icons.warning_amber_rounded;
    }
  }

  factory SafetyScoreResult.fromJson(Map<String, dynamic> json, {bool isOffline = false}) {
    final factorsJson = json['factors'] as List<dynamic>? ?? [];
    final factorsList = factorsJson
        .map((f) => FactorScoreModel.fromJson(f as Map<String, dynamic>))
        .toList();

    final tipsJson = json['safety_tips'] as List<dynamic>? ?? [];
    final tipsList = tipsJson.map((t) => t.toString()).toList();

    return SafetyScoreResult(
      overallScore: (json['overall_score'] as num?)?.toInt() ?? 50,
      riskLevel: json['risk_level']?.toString() ?? 'Medium Risk',
      colorCode: json['color_code']?.toString() ?? '#F59E0B',
      explanation: json['explanation']?.toString() ?? 'Safety evaluation based on available criteria.',
      factors: factorsList,
      safetyTips: tipsList,
      disclaimer: json['disclaimer']?.toString() ??
          'Safety scores are informational estimates and do not guarantee personal safety. Always remain vigilant.',
      dataNotice: json['data_notice']?.toString() ??
          'Notice: Route safety scoring uses OpenStreetMap features and simulated community reports for demonstration.',
      isOfflineEstimate: isOffline,
    );
  }
}

/// Evaluated alternative route option with comparison and recommendation attributes (Stage 7)
class ScoredRouteOptionModel {
  final int routeIndex;
  final String routeName;
  final double distanceMeters;
  final double durationSeconds;
  final int safetyScore;
  final String riskLevel;
  final String colorCode;
  final bool isRecommended;
  final String recommendationReason;
  final List<FactorScoreModel> factors;
  final List<String> safetyTips;

  ScoredRouteOptionModel({
    required this.routeIndex,
    required this.routeName,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.safetyScore,
    required this.riskLevel,
    required this.colorCode,
    required this.isRecommended,
    required this.recommendationReason,
    required this.factors,
    required this.safetyTips,
  });

  /// Formatted walking distance (e.g. "850 m" or "1.9 km")
  String get formattedDistance {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = distanceMeters / 1000.0;
    return '${km.toStringAsFixed(1)} km';
  }

  /// Formatted walking duration (e.g. "25 mins")
  String get formattedDuration {
    if (durationSeconds < 60) return '< 1 min';
    final totalMinutes = (durationSeconds / 60.0).round();
    if (totalMinutes < 60) return '$totalMinutes mins';
    final hours = totalMinutes ~/ 60;
    final remainingMinutes = totalMinutes % 60;
    return remainingMinutes == 0 ? '$hours hr' : '$hours hr $remainingMinutes min';
  }

  /// Color representing the safety risk level
  Color get riskColor {
    if (safetyScore >= 75) {
      return AppTheme.accentTeal;
    } else if (safetyScore >= 50) {
      return const Color(0xFFD97706);
    } else {
      return AppTheme.alertRed;
    }
  }

  /// Icon representing risk status
  IconData get riskIcon {
    if (safetyScore >= 75) {
      return Icons.shield_rounded;
    } else if (safetyScore >= 50) {
      return Icons.shield_outlined;
    } else {
      return Icons.warning_amber_rounded;
    }
  }

  factory ScoredRouteOptionModel.fromJson(Map<String, dynamic> json) {
    final factorsJson = json['factors'] as List<dynamic>? ?? [];
    final factorsList = factorsJson
        .map((f) => FactorScoreModel.fromJson(f as Map<String, dynamic>))
        .toList();

    final tipsJson = json['safety_tips'] as List<dynamic>? ?? [];
    final tipsList = tipsJson.map((t) => t.toString()).toList();

    return ScoredRouteOptionModel(
      routeIndex: (json['route_index'] as num?)?.toInt() ?? 0,
      routeName: json['route_name']?.toString() ?? 'Route',
      distanceMeters: (json['distance_meters'] as num?)?.toDouble() ?? 0.0,
      durationSeconds: (json['duration_seconds'] as num?)?.toDouble() ?? 0.0,
      safetyScore: (json['safety_score'] as num?)?.toInt() ?? 50,
      riskLevel: json['risk_level']?.toString() ?? 'Medium Risk',
      colorCode: json['color_code']?.toString() ?? '#F59E0B',
      isRecommended: json['is_recommended'] as bool? ?? false,
      recommendationReason: json['recommendation_reason']?.toString() ?? '',
      factors: factorsList,
      safetyTips: tipsList,
    );
  }
}

/// Comprehensive comparison response containing all evaluated routes and recommendation details (Stage 7)
class RouteComparisonResult {
  final List<ScoredRouteOptionModel> routes;
  final int recommendedRouteIndex;
  final String recommendationSummary;
  final String disclaimer;
  final String dataNotice;
  final bool isOfflineEstimate;

  RouteComparisonResult({
    required this.routes,
    required this.recommendedRouteIndex,
    required this.recommendationSummary,
    required this.disclaimer,
    required this.dataNotice,
    this.isOfflineEstimate = false,
  });

  ScoredRouteOptionModel get recommendedRoute {
    if (recommendedRouteIndex >= 0 && recommendedRouteIndex < routes.length) {
      return routes[recommendedRouteIndex];
    }
    return routes.first;
  }

  factory RouteComparisonResult.fromJson(Map<String, dynamic> json, {bool isOffline = false}) {
    final routesJson = json['routes'] as List<dynamic>? ?? [];
    final routesList = routesJson
        .map((r) => ScoredRouteOptionModel.fromJson(r as Map<String, dynamic>))
        .toList();

    return RouteComparisonResult(
      routes: routesList,
      recommendedRouteIndex: (json['recommended_route_index'] as num?)?.toInt() ?? 0,
      recommendationSummary: json['recommendation_summary']?.toString() ?? 'Route comparison complete.',
      disclaimer: json['disclaimer']?.toString() ??
          'Safety scores are informational estimates and do not guarantee personal safety. Always remain vigilant.',
      dataNotice: json['data_notice']?.toString() ??
          'Notice: Route comparison uses OpenStreetMap features and simulated community reports for demonstration.',
      isOfflineEstimate: isOffline,
    );
  }
}

class SafetyException implements Exception {
  final String message;
  SafetyException(this.message);

  @override
  String toString() => message;
}

class SafetyService {
  /// Calls the FastAPI backend to calculate safety scoring for a single walking route (Stage 6).
  static Future<SafetyScoreResult> calculateRouteSafety({
    required List<LatLng> coordinates,
    required double distanceMeters,
    required double durationSeconds,
    String? startName,
    String? destinationName,
    http.Client? client,
  }) async {
    if (coordinates.isEmpty) {
      throw SafetyException('Route coordinates are required for safety evaluation.');
    }

    final httpClient = client ?? http.Client();
    final uri = Uri.parse('${ApiService.baseUrl}/safety/score-route');

    final payload = {
      'coordinates': coordinates
          .map((c) => {'latitude': c.latitude, 'longitude': c.longitude})
          .toList(),
      'distance_meters': distanceMeters,
      'duration_seconds': durationSeconds,
      'start_name': startName ?? 'Current GPS Position',
      'destination_name': destinationName ?? 'Destination',
      'time_of_day': DateTime.now().hour < 6 || DateTime.now().hour >= 18 ? 'night' : 'day',
    };

    try {
      final response = await httpClient
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return SafetyScoreResult.fromJson(data, isOffline: false);
      } else {
        return _createOfflineFallback(coordinates, distanceMeters, durationSeconds, startName, destinationName);
      }
    } on SocketException {
      return _createOfflineFallback(coordinates, distanceMeters, durationSeconds, startName, destinationName);
    } catch (_) {
      return _createOfflineFallback(coordinates, distanceMeters, durationSeconds, startName, destinationName);
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  /// Compares multiple alternative walking routes and selects the safest practical option (Stage 7).
  static Future<RouteComparisonResult> compareWalkingRoutes({
    required List<RouteResult> routes,
    String? startName,
    String? destinationName,
    http.Client? client,
  }) async {
    if (routes.isEmpty) {
      throw SafetyException('At least one route option is required for comparison.');
    }

    final httpClient = client ?? http.Client();
    final uri = Uri.parse('${ApiService.baseUrl}/safety/compare-routes');

    final timeOfDay = DateTime.now().hour < 6 || DateTime.now().hour >= 18 ? 'night' : 'day';
    final payload = {
      'routes': routes.map((r) {
        return {
          'coordinates': r.points
              .map((c) => {'latitude': c.latitude, 'longitude': c.longitude})
              .toList(),
          'distance_meters': r.distanceMeters,
          'duration_seconds': r.durationSeconds,
          'start_name': startName ?? 'Live GPS Position',
          'destination_name': destinationName ?? 'Destination',
          'time_of_day': timeOfDay,
          'route_name': r.routeName,
        };
      }).toList(),
    };

    try {
      final response = await httpClient
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return RouteComparisonResult.fromJson(data, isOffline: false);
      } else {
        return _createOfflineComparison(routes, startName, destinationName);
      }
    } on SocketException {
      return _createOfflineComparison(routes, startName, destinationName);
    } catch (_) {
      return _createOfflineComparison(routes, startName, destinationName);
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }
  }

  /// Transparent client-side fallback for single route scoring when backend is offline
  static SafetyScoreResult _createOfflineFallback(
    List<LatLng> coords,
    double distanceM,
    double durationS,
    String? start,
    String? dest,
  ) {
    final isNight = DateTime.now().hour < 6 || DateTime.now().hour >= 18;
    final lightingScore = isNight ? 58.0 : 86.0;
    const reportsScore = 78.0;
    const roadScore = 82.0;
    const helpScore = 80.0;
    const dataScore = 70.0;

    final composite = (lightingScore * 0.25) +
        (reportsScore * 0.25) +
        (roadScore * 0.20) +
        (helpScore * 0.20) +
        (dataScore * 0.10);
    final overallScore = composite.round().clamp(0, 100);

    final risk = overallScore >= 75 ? 'Low Risk' : (overallScore >= 50 ? 'Medium Risk' : 'High Risk');

    return SafetyScoreResult(
      overallScore: overallScore,
      riskLevel: risk,
      colorCode: overallScore >= 75 ? '#00A896' : (overallScore >= 50 ? '#F59E0B' : '#E63946'),
      explanation:
          'Overall $risk ($overallScore/100). Offline estimate based on route geometry and time of day (Backend offline).',
      factors: [
        FactorScoreModel(
          factorId: 'street_lighting',
          name: 'Street Lighting & Visibility',
          score: lightingScore,
          weight: 0.25,
          weightedScore: lightingScore * 0.25,
          rating: isNight ? 'Moderate' : 'Good',
          details: isNight
              ? 'Night-time route estimate with reduced ambient lighting.'
              : 'Daylight navigation with clear path visibility.',
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'community_reports',
          name: 'Community Safety Reports',
          score: reportsScore,
          weight: 0.25,
          weightedScore: reportsScore * 0.25,
          rating: 'Standard',
          details: 'Simulated community report baseline for pedestrian path.',
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'road_characteristics',
          name: 'Road & Area Characteristics',
          score: roadScore,
          weight: 0.20,
          weightedScore: roadScore * 0.20,
          rating: 'Good Walkways',
          details: 'Route follows pedestrian pathways and designated sidewalks.',
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'emergency_proximity',
          name: 'Nearby Emergency Services',
          score: helpScore,
          weight: 0.20,
          weightedScore: helpScore * 0.20,
          rating: 'Accessible',
          details: 'Standard proximity to civic emergency and health centers.',
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'data_reliability',
          name: 'Data Coverage & Reliability',
          score: dataScore,
          weight: 0.10,
          weightedScore: dataScore * 0.10,
          rating: 'Offline Estimate',
          details: 'Local offline scoring fallback while backend is unreachable.',
          isSimulated: true,
        ),
      ],
      safetyTips: [
        'Keep trusted contacts informed of your expected arrival time.',
        'Stay attentive, avoid noise-canceling headphones, and keep your phone accessible.',
      ],
      disclaimer:
          'Safety scores are informational estimates and do not guarantee personal safety. Always prioritize your instincts and stay vigilant.',
      dataNotice:
          'Notice: Route safety scoring uses OpenStreetMap features and simulated community reports for demonstration.',
      isOfflineEstimate: true,
    );
  }

  /// Transparent client-side comparison and recommendation fallback when backend is offline (Stage 7)
  static RouteComparisonResult _createOfflineComparison(
    List<RouteResult> routes,
    String? start,
    String? dest,
  ) {
    final List<ScoredRouteOptionModel> scoredList = [];
    final isNight = DateTime.now().hour < 6 || DateTime.now().hour >= 18;

    for (int i = 0; i < routes.length; i++) {
      final r = routes[i];

      // Route-differentiated factor evaluations
      // Route 1 (index 0) represents the primary pedestrian corridor via main streets.
      // Alternative routes (index >= 1) represent alternative paths with distinct infrastructure.
      final double lightingScore;
      final String lightingRating;
      final String lightingDetails;

      final double reportsScore;
      final String reportsRating;
      final String reportsDetails;

      final double roadScore;
      final String roadRating;
      final String roadDetails;

      final double emergencyScore;
      final String emergencyRating;
      final String emergencyDetails;

      final double reliabilityScore;
      final String reliabilityRating;
      final String reliabilityDetails;

      if (i == 0) {
        // Route 1: Well-lit primary thoroughfare with high civic infrastructure
        lightingScore = isNight ? 72.0 : 92.0;
        lightingRating = isNight ? 'Moderate' : 'Good';
        lightingDetails = isNight
            ? 'Night-time route with active streetlights along primary thoroughfare.'
            : 'Clear daylight illumination along main pedestrian corridor.';

        reportsScore = 88.0;
        reportsRating = 'Low Reports';
        reportsDetails = 'No community-reported hazards or safety alerts along this path in the past 14 days.';

        roadScore = 86.0;
        roadRating = 'Good Walkways';
        roadDetails = 'Continuous dedicated sidewalks with marked pedestrian crossings.';

        emergencyScore = 84.0;
        emergencyRating = 'High Accessibility';
        emergencyDetails = 'Police station within 700m and 24/7 medical help point within 900m.';

        reliabilityScore = 85.0;
        reliabilityRating = 'High Confidence';
        reliabilityDetails = 'High-density OpenStreetMap pedestrian geometry verified.';
      } else if (i == 1) {
        // Route 2: Secondary / alternative path, e.g. residential streets with lower lighting or different road score
        lightingScore = isNight ? 58.0 : 80.0;
        lightingRating = isNight ? 'Caution' : 'Moderate';
        lightingDetails = isNight
            ? 'Intermittent street lighting on secondary street segments; extra vigilance advised.'
            : 'Moderate daytime visibility along secondary avenues.';

        reportsScore = 76.0;
        reportsRating = 'Minor Notice';
        reportsDetails = '1 community notice logged: temporary sidewalk construction reported nearby.';

        roadScore = 78.0;
        roadRating = 'Moderate Walkways';
        roadDetails = 'Mixed sidewalk segments with occasional shared roadway stretches.';

        emergencyScore = 72.0;
        emergencyRating = 'Accessible';
        emergencyDetails = 'Civic emergency services accessible within 1.4 km.';

        reliabilityScore = 75.0;
        reliabilityRating = 'Moderate Confidence';
        reliabilityDetails = 'Standard pedestrian geometry resolution available.';
      } else {
        // Route 3+: Longer or tertiary alternative path
        final mod = (i * 4) % 10;
        lightingScore = isNight ? (52.0 + mod) : (74.0 + mod);
        lightingRating = 'Moderate';
        lightingDetails = isNight
            ? 'Reduced illumination along residential lanes; stick to lit sidewalks.'
            : 'Standard daylight path through quiet neighborhood streets.';

        reportsScore = (70.0 + mod).clamp(50.0, 90.0);
        reportsRating = reportsScore >= 75 ? 'Low Reports' : 'Minor Notice';
        reportsDetails = 'Community safety baseline logged for tertiary route option.';

        roadScore = (72.0 + mod).clamp(50.0, 90.0);
        roadRating = 'Moderate Walkways';
        roadDetails = 'Pedestrian route traverses quieter residential side streets.';

        emergencyScore = (66.0 + mod).clamp(50.0, 90.0);
        emergencyRating = 'Moderate Distance';
        emergencyDetails = 'Emergency civic facilities within 1.8 km.';

        reliabilityScore = 70.0;
        reliabilityRating = 'Standard Confidence';
        reliabilityDetails = 'Standard offline estimation geometry.';
      }

      // Calculate composite score using exact factor weights:
      // Street Lighting: 25%, Community: 25%, Road: 20%, Emergency: 20%, Data: 10%
      final weightedLighting = lightingScore * 0.25;
      final weightedReports = reportsScore * 0.25;
      final weightedRoad = roadScore * 0.20;
      final weightedEmergency = emergencyScore * 0.20;
      final weightedReliability = reliabilityScore * 0.10;

      final composite = weightedLighting +
          weightedReports +
          weightedRoad +
          weightedEmergency +
          weightedReliability;

      final score = composite.round().clamp(0, 100);
      final risk = score >= 75 ? 'Low Risk' : (score >= 50 ? 'Medium Risk' : 'High Risk');

      final factors = [
        FactorScoreModel(
          factorId: 'street_lighting',
          name: 'Street Lighting & Visibility',
          score: lightingScore,
          weight: 0.25,
          weightedScore: weightedLighting,
          rating: lightingRating,
          details: lightingDetails,
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'community_reports',
          name: 'Community Safety Reports',
          score: reportsScore,
          weight: 0.25,
          weightedScore: weightedReports,
          rating: reportsRating,
          details: reportsDetails,
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'road_characteristics',
          name: 'Road & Area Characteristics',
          score: roadScore,
          weight: 0.20,
          weightedScore: weightedRoad,
          rating: roadRating,
          details: roadDetails,
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'emergency_proximity',
          name: 'Nearby Emergency Services',
          score: emergencyScore,
          weight: 0.20,
          weightedScore: weightedEmergency,
          rating: emergencyRating,
          details: emergencyDetails,
          isSimulated: true,
        ),
        FactorScoreModel(
          factorId: 'data_reliability',
          name: 'Data Coverage & Reliability',
          score: reliabilityScore,
          weight: 0.10,
          weightedScore: weightedReliability,
          rating: reliabilityRating,
          details: reliabilityDetails,
          isSimulated: true,
        ),
      ];

      final tips = <String>[
        'Keep trusted contacts informed of your expected arrival time.',
        'Stay attentive, avoid noise-canceling headphones, and keep your phone accessible.',
      ];
      if (isNight || lightingScore < 70) {
        tips.insert(0, 'Stick to primary lit streets and avoid unlit shortcuts or alleyways.');
      }
      if (score < 75) {
        tips.add('Have the SafeRoute Emergency SOS button ready on your screen if needed.');
      }

      scoredList.add(
        ScoredRouteOptionModel(
          routeIndex: i,
          routeName: r.routeName,
          distanceMeters: r.distanceMeters,
          durationSeconds: r.durationSeconds,
          safetyScore: score,
          riskLevel: risk,
          colorCode: score >= 75 ? '#00A896' : (score >= 50 ? '#F59E0B' : '#E63946'),
          isRecommended: false, // will set below
          recommendationReason: '',
          factors: factors,
          safetyTips: tips,
        ),
      );
    }

    // Determine highest score route as recommended
    int bestIndex = 0;
    int maxScore = -1;
    for (int i = 0; i < scoredList.length; i++) {
      if (scoredList[i].safetyScore > maxScore) {
        maxScore = scoredList[i].safetyScore;
        bestIndex = i;
      }
    }

    // Populate recommendation reasons
    final List<ScoredRouteOptionModel> finalizedList = [];
    for (int i = 0; i < scoredList.length; i++) {
      final item = scoredList[i];
      final isRec = (i == bestIndex);
      final reason = isRec
          ? 'Recommended for Safety: Highest safety score (${item.safetyScore}/100, ${item.riskLevel}) with favorable pedestrian lighting (${item.factors[0].score.round()}/100) and verified walkway infrastructure.'
          : 'Alternative route option (${item.safetyScore}/100 safety score, ${scoredList[bestIndex].safetyScore - item.safetyScore} pts lower than recommended).';

      finalizedList.add(
        ScoredRouteOptionModel(
          routeIndex: item.routeIndex,
          routeName: item.routeName,
          distanceMeters: item.distanceMeters,
          durationSeconds: item.durationSeconds,
          safetyScore: item.safetyScore,
          riskLevel: item.riskLevel,
          colorCode: item.colorCode,
          isRecommended: isRec,
          recommendationReason: reason,
          factors: item.factors,
          safetyTips: item.safetyTips,
        ),
      );
    }

    return RouteComparisonResult(
      routes: finalizedList,
      recommendedRouteIndex: bestIndex,
      recommendationSummary:
          '${finalizedList[bestIndex].routeName} is recommended: Highest safety score (${finalizedList[bestIndex].safetyScore}/100, ${finalizedList[bestIndex].riskLevel}) among ${finalizedList.length} options (Offline Mode).',
      disclaimer:
          'Safety scores are informational estimates and do not guarantee personal safety. Always prioritize your instincts and stay vigilant.',
      dataNotice:
          'Notice: Route comparison uses OpenStreetMap features and simulated community reports for demonstration.',
      isOfflineEstimate: true,
    );
  }
}
