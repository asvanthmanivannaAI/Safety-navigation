// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:saferoute_app/main.dart';
import 'package:saferoute_app/screens/main_navigation.dart';
import 'package:saferoute_app/screens/map_screen.dart';
import 'package:saferoute_app/screens/sos_screen.dart';
import 'package:saferoute_app/services/community_reports_service.dart';
import 'package:saferoute_app/services/emergency_contacts_service.dart';
import 'package:saferoute_app/services/geocoding_service.dart';
import 'package:saferoute_app/services/help_points_service.dart';
import 'package:saferoute_app/services/location_service.dart';
import 'package:saferoute_app/services/routing_service.dart';
import 'package:saferoute_app/services/safety_service.dart';
import 'package:saferoute_app/services/sos_service.dart';
import 'package:saferoute_app/theme/app_theme.dart';
import 'package:saferoute_app/widgets/report_hazard_dialog.dart';

void main() {
  group('SearchResult Model Unit Tests', () {
    test('Correctly parses Nominatim jsonv2 response', () {
      final json = {
        'place_id': 123456,
        'name': 'Central Station',
        'display_name': 'Central Station, Station Road, City, Country',
        'lat': '12.9716',
        'lon': '77.5946',
        'type': 'station',
        'address': {
          'city': 'Bengaluru',
          'country': 'India',
        },
      };

      final result = SearchResult.fromJson(json);

      expect(result.placeId, '123456');
      expect(result.name, 'Central Station');
      expect(result.point.latitude, closeTo(12.9716, 0.0001));
      expect(result.point.longitude, closeTo(77.5946, 0.0001));
      expect(result.city, 'Bengaluru');
      expect(result.country, 'India');
      expect(result.shortAddress, 'Station Road, City, Country');
    });

    test('Handles missing name by parsing first segment of display_name', () {
      final json = {
        'place_id': 789,
        'name': '',
        'display_name': 'MG Road Metro Station, MG Road, Bengaluru',
        'lat': '12.9750',
        'lon': '77.6090',
      };

      final result = SearchResult.fromJson(json);
      expect(result.name, 'MG Road Metro Station');
      expect(result.shortAddress, 'MG Road, Bengaluru');
    });
  });

  group('RouteResult Model Unit Tests (Stage 5 & Stage 7)', () {
    test('Correctly parses OSRM foot engine response and GeoJSON coordinates', () {
      final json = {
        'code': 'Ok',
        'routes': [
          {
            'distance': 1850.5,
            'duration': 1480.0,
            'geometry': {
              'coordinates': [
                [77.5946, 12.9716],
                [77.5980, 12.9730],
                [77.6090, 12.9750],
              ],
              'type': 'LineString',
            },
          }
        ],
        'waypoints': [
          {'name': 'Start', 'location': [77.5946, 12.9716]},
          {'name': 'End', 'location': [77.6090, 12.9750]},
        ],
      };

      final route = RouteResult.fromJson(json);

      expect(route.distanceMeters, 1850.5);
      expect(route.durationSeconds, 1480.0);
      expect(route.formattedDistance, '1.9 km');
      expect(route.formattedDuration, '25 mins');
      expect(route.points.length, 3);
      expect(route.points[0].latitude, closeTo(12.9716, 0.0001));
      expect(route.points[0].longitude, closeTo(77.5946, 0.0001));
      expect(route.points[2].latitude, closeTo(12.9750, 0.0001));
      expect(route.points[2].longitude, closeTo(77.6090, 0.0001));
      expect(route.walkingSpeedKmh, closeTo(4.5, 0.5));
    });

    test('Formats short distances and durations accurately', () {
      final shortRoute = RouteResult(
        points: const [LatLng(12.97, 77.59), LatLng(12.971, 77.591)],
        distanceMeters: 450,
        durationSeconds: 320,
      );

      expect(shortRoute.formattedDistance, '450 m');
      expect(shortRoute.formattedDuration, '5 mins');
    });

    test('Throws RoutingException when code is not Ok', () {
      final errorJson = {
        'code': 'NoRoute',
        'message': 'No route found between points',
      };

      expect(
        () => RouteResult.fromJson(errorJson),
        throwsA(isA<RoutingException>().having((e) => e.code, 'code', 'NoRoute')),
      );
    });
  });

  group('SafetyScoreResult Model Unit Tests (Stage 6)', () {
    test('Correctly parses backend AI safety score response with 5 factors', () {
      final json = {
        'overall_score': 84,
        'risk_level': 'Low Risk',
        'color_code': '#00A896',
        'explanation': 'Overall Low Risk (84/100). Favorable lighting and nearby help points.',
        'factors': [
          {
            'factor_id': 'street_lighting',
            'name': 'Street Lighting & Visibility',
            'score': 88.0,
            'weight': 0.25,
            'weighted_score': 22.0,
            'rating': 'Good',
            'details': 'Daylight navigation with clear path visibility.',
            'is_simulated': true,
          },
          {
            'factor_id': 'community_reports',
            'name': 'Community Safety Reports',
            'score': 80.0,
            'weight': 0.25,
            'weighted_score': 20.0,
            'rating': 'Low Reports',
            'details': 'No significant hazard alerts logged recently.',
            'is_simulated': true,
          },
          {
            'factor_id': 'road_characteristics',
            'name': 'Road & Area Characteristics',
            'score': 85.0,
            'weight': 0.20,
            'weighted_score': 17.0,
            'rating': 'Good Walkways',
            'details': 'Pedestrian sidewalks available.',
            'is_simulated': true,
          },
          {
            'factor_id': 'emergency_proximity',
            'name': 'Nearby Emergency Services',
            'score': 90.0,
            'weight': 0.20,
            'weighted_score': 18.0,
            'rating': 'High Accessibility',
            'details': 'Police station within 600m.',
            'is_simulated': true,
          },
          {
            'factor_id': 'data_reliability',
            'name': 'Data Coverage & Reliability',
            'score': 88.0,
            'weight': 0.10,
            'weighted_score': 8.8,
            'rating': 'High Confidence',
            'details': 'High resolution geometry available.',
            'is_simulated': true,
          },
        ],
        'safety_tips': [
          'Stay attentive and keep your phone accessible.',
          'Keep trusted contacts informed.',
        ],
        'disclaimer':
            'Safety scores are informational estimates and do not guarantee personal safety.',
        'data_notice':
            'Notice: Scoring uses simulated community reports for demonstration.',
      };

      final result = SafetyScoreResult.fromJson(json);

      expect(result.overallScore, 84);
      expect(result.riskLevel, 'Low Risk');
      expect(result.riskColor, AppTheme.accentTeal);
      expect(result.riskIcon, Icons.shield_rounded);
      expect(result.factors.length, 5);
      expect(result.factors[0].factorId, 'street_lighting');
      expect(result.factors[0].icon, Icons.lightbulb_outline_rounded);
      expect(result.factors[3].icon, Icons.local_hospital_outlined);
      expect(result.safetyTips.length, 2);
      expect(result.isOfflineEstimate, false);
      expect(result.disclaimer, contains('do not guarantee personal safety'));
    });

    test('Assigns appropriate risk color and icon according to score thresholds', () {
      final highRisk = SafetyScoreResult(
        overallScore: 42,
        riskLevel: 'High Risk',
        colorCode: '#E63946',
        explanation: 'Heightened caution advised.',
        factors: [],
        safetyTips: [],
        disclaimer: 'Disclaimer text',
        dataNotice: 'Notice text',
      );
      expect(highRisk.riskColor, AppTheme.alertRed);
      expect(highRisk.riskIcon, Icons.warning_amber_rounded);

      final medRisk = SafetyScoreResult(
        overallScore: 65,
        riskLevel: 'Medium Risk',
        colorCode: '#F59E0B',
        explanation: 'Moderate risk.',
        factors: [],
        safetyTips: [],
        disclaimer: 'Disclaimer text',
        dataNotice: 'Notice text',
      );
      expect(medRisk.riskColor, const Color(0xFFD97706));
      expect(medRisk.riskIcon, Icons.shield_outlined);
    });
  });

  group('RouteComparisonResult Model Unit Tests (Stage 7)', () {
    test('Correctly parses route comparison response and highlights recommended route', () {
      final json = {
        'routes': [
          {
            'route_index': 0,
            'route_name': 'Route 1 (Safest)',
            'distance_meters': 1950.0,
            'duration_seconds': 1560.0,
            'safety_score': 86,
            'risk_level': 'Low Risk',
            'color_code': '#00A896',
            'is_recommended': true,
            'recommendation_reason': 'Recommended for Safety: Highest safety score (86/100).',
            'factors': [],
            'safety_tips': ['Stay attentive.'],
          },
          {
            'route_index': 1,
            'route_name': 'Route 2 (Fastest)',
            'distance_meters': 1800.0,
            'duration_seconds': 1440.0,
            'safety_score': 72,
            'risk_level': 'Medium Risk',
            'color_code': '#F59E0B',
            'is_recommended': false,
            'recommendation_reason': 'Alternative option with lower safety score.',
            'factors': [],
            'safety_tips': [],
          },
        ],
        'recommended_route_index': 0,
        'recommendation_summary': 'Route 1 is recommended for safety.',
        'disclaimer': 'Safety scores are informational estimates.',
        'data_notice': 'Notice: Simulated community data.',
      };

      final comparison = RouteComparisonResult.fromJson(json);

      expect(comparison.routes.length, 2);
      expect(comparison.recommendedRouteIndex, 0);
      expect(comparison.recommendedRoute.routeName, 'Route 1 (Safest)');
      expect(comparison.recommendedRoute.safetyScore, 86);
      expect(comparison.recommendedRoute.isRecommended, true);
      expect(comparison.recommendedRoute.formattedDistance, '1.9 km');
      expect(comparison.recommendedRoute.formattedDuration, '26 mins');
      expect(comparison.routes[1].isRecommended, false);
      expect(comparison.routes[1].formattedDistance, '1.8 km');
    });

    test('SafetyService offline comparison fallback evaluates routes and selects recommended', () async {
      final routeA = RouteResult(
        points: const [LatLng(12.9716, 77.5946), LatLng(12.9750, 77.6090)],
        distanceMeters: 1900.0,
        durationSeconds: 1500.0,
        routeName: 'Route 1',
      );
      final routeB = RouteResult(
        points: const [LatLng(12.9716, 77.5946), LatLng(12.9730, 77.6020), LatLng(12.9750, 77.6090)],
        distanceMeters: 2000.0,
        durationSeconds: 1600.0,
        routeName: 'Route 2',
      );

      final result = await SafetyService.compareWalkingRoutes(
        routes: [routeA, routeB],
      );

      expect(result.routes.length, 2);
      expect(result.recommendedRouteIndex, anyOf(0, 1));
      expect(result.recommendedRoute.isRecommended, true);
      expect(result.disclaimer, contains('do not guarantee personal safety'));
      expect(result.isOfflineEstimate, true);
    });

    test('Each route retains its own safety score and distinct 5 factor scores', () {
      final json = {
        'routes': [
          {
            'route_index': 0,
            'route_name': 'Route 1',
            'distance_meters': 1800.0,
            'duration_seconds': 1440.0,
            'safety_score': 88,
            'risk_level': 'Low Risk',
            'color_code': '#00A896',
            'is_recommended': true,
            'recommendation_reason': 'Safest route via illuminated streets.',
            'factors': [
              {
                'factor_id': 'street_lighting',
                'name': 'Street Lighting & Visibility',
                'score': 92.0,
                'weight': 0.25,
                'weighted_score': 23.0,
                'rating': 'Good',
                'details': 'Clear daylight illumination.',
                'is_simulated': true,
              },
              {
                'factor_id': 'community_reports',
                'name': 'Community Safety Reports',
                'score': 88.0,
                'weight': 0.25,
                'weighted_score': 22.0,
                'rating': 'Low Reports',
                'details': 'No alerts logged.',
                'is_simulated': true,
              },
              {
                'factor_id': 'road_characteristics',
                'name': 'Road & Area Characteristics',
                'score': 86.0,
                'weight': 0.20,
                'weighted_score': 17.2,
                'rating': 'Good Walkways',
                'details': 'Dedicated sidewalks.',
                'is_simulated': true,
              },
              {
                'factor_id': 'emergency_proximity',
                'name': 'Nearby Emergency Services',
                'score': 84.0,
                'weight': 0.20,
                'weighted_score': 16.8,
                'rating': 'High Accessibility',
                'details': 'Police station within 700m.',
                'is_simulated': true,
              },
              {
                'factor_id': 'data_reliability',
                'name': 'Data Coverage & Reliability',
                'score': 85.0,
                'weight': 0.10,
                'weighted_score': 8.5,
                'rating': 'High Confidence',
                'details': 'Verified geometry.',
                'is_simulated': true,
              },
            ],
            'safety_tips': ['Stay attentive.'],
          },
          {
            'route_index': 1,
            'route_name': 'Route 2',
            'distance_meters': 1950.0,
            'duration_seconds': 1560.0,
            'safety_score': 77,
            'risk_level': 'Low Risk',
            'color_code': '#00A896',
            'is_recommended': false,
            'recommendation_reason': 'Alternative path with mixed lighting.',
            'factors': [
              {
                'factor_id': 'street_lighting',
                'name': 'Street Lighting & Visibility',
                'score': 80.0,
                'weight': 0.25,
                'weighted_score': 20.0,
                'rating': 'Moderate',
                'details': 'Intermittent lighting.',
                'is_simulated': true,
              },
              {
                'factor_id': 'community_reports',
                'name': 'Community Safety Reports',
                'score': 76.0,
                'weight': 0.25,
                'weighted_score': 19.0,
                'rating': 'Minor Notice',
                'details': '1 construction notice.',
                'is_simulated': true,
              },
              {
                'factor_id': 'road_characteristics',
                'name': 'Road & Area Characteristics',
                'score': 78.0,
                'weight': 0.20,
                'weighted_score': 15.6,
                'rating': 'Moderate Walkways',
                'details': 'Mixed sidewalk segments.',
                'is_simulated': true,
              },
              {
                'factor_id': 'emergency_proximity',
                'name': 'Nearby Emergency Services',
                'score': 72.0,
                'weight': 0.20,
                'weighted_score': 14.4,
                'rating': 'Accessible',
                'details': 'Hospital within 1.4 km.',
                'is_simulated': true,
              },
              {
                'factor_id': 'data_reliability',
                'name': 'Data Coverage & Reliability',
                'score': 75.0,
                'weight': 0.10,
                'weighted_score': 7.5,
                'rating': 'Moderate Confidence',
                'details': 'Standard geometry.',
                'is_simulated': true,
              },
            ],
            'safety_tips': ['Stay attentive on secondary avenues.'],
          },
        ],
        'recommended_route_index': 0,
        'recommendation_summary': 'Route 1 is recommended for safety.',
        'disclaimer': 'Informational estimate.',
        'data_notice': 'Demonstration data notice.',
      };

      final comparison = RouteComparisonResult.fromJson(json);

      expect(comparison.routes.length, 2);
      final r1 = comparison.routes[0];
      final r2 = comparison.routes[1];

      // Route 1 factors
      expect(r1.safetyScore, 88);
      expect(r1.factors.length, 5);
      expect(r1.factors[0].score, 92.0); // Lighting
      expect(r1.factors[1].score, 88.0); // Community
      expect(r1.factors[2].score, 86.0); // Road
      expect(r1.factors[3].score, 84.0); // Emergency
      expect(r1.factors[4].score, 85.0); // Reliability

      // Route 2 factors
      expect(r2.safetyScore, 77);
      expect(r2.factors.length, 5);
      expect(r2.factors[0].score, 80.0); // Lighting
      expect(r2.factors[1].score, 76.0); // Community
      expect(r2.factors[2].score, 78.0); // Road
      expect(r2.factors[3].score, 72.0); // Emergency
      expect(r2.factors[4].score, 75.0); // Reliability

      // Ensure all 5 individual factor scores differ between Route 1 and Route 2
      for (int i = 0; i < 5; i++) {
        expect(r1.factors[i].score, isNot(equals(r2.factors[i].score)),
            reason: 'Factor ${r1.factors[i].factorId} must have distinct scores between routes');
      }
    });

    test('SafetyService offline comparison generates distinct 5 factor scores for alternative routes', () async {
      final routeA = RouteResult(
        points: const [LatLng(12.9716, 77.5946), LatLng(12.9750, 77.6090)],
        distanceMeters: 1800.0,
        durationSeconds: 1440.0,
        routeName: 'Route 1',
      );
      final routeB = RouteResult(
        points: const [LatLng(12.9716, 77.5946), LatLng(12.9730, 77.6020), LatLng(12.9750, 77.6090)],
        distanceMeters: 1950.0,
        durationSeconds: 1560.0,
        routeName: 'Route 2',
      );

      final result = await SafetyService.compareWalkingRoutes(routes: [routeA, routeB]);

      expect(result.routes.length, 2);
      final r1 = result.routes[0];
      final r2 = result.routes[1];

      expect(r1.factors.length, 5);
      expect(r2.factors.length, 5);

      final r1Scores = r1.factors.map((f) => f.score).toList();
      final r2Scores = r2.factors.map((f) => f.score).toList();

      expect(r1Scores, isNot(equals(r2Scores)),
          reason: 'Route 1 and Route 2 factor percentages must be distinct');

      // Verify each individual factor score is distinct
      for (int i = 0; i < 5; i++) {
        expect(r1.factors[i].score, isNot(equals(r2.factors[i].score)),
            reason: 'Factor ${r1.factors[i].factorId} must differ between Route 1 and Route 2');
      }
    });
  });

  testWidgets('SafeRoute Stage 7 UI test: Multi-Route Navigation & Safety Map UI', (WidgetTester tester) async {
    // Set realistic mobile viewport (Pixel 7 portrait)
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(() => tester.view.resetPhysicalSize());

    // 1. Pump SafeRouteApp
    await tester.pumpWidget(const SafeRouteApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 2. Verify Welcome screen elements
    expect(find.text('SafeRoute'), findsWidgets);
    expect(find.text('Explore as Guest →'), findsOneWidget);

    // 3. Scroll to and tap 'Explore as Guest' to enter MainNavigation
    await tester.ensureVisible(find.text('Explore as Guest →'));
    await tester.tap(find.text('Explore as Guest →'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // 4. Verify Main Navigation is mounted
    expect(find.byType(MainNavigation), findsOneWidget);

    // 5. Switch to Map tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'Map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Safety Navigation Map'), findsOneWidget);
    expect(find.text('OpenStreetMap'), findsOneWidget);

    // 6. Verify destination search bar is present
    final searchField = find.byType(TextField);
    expect(searchField, findsOneWidget);

    // 7. Test typing into destination search bar
    await tester.enterText(searchField, 'Central Station');
    await tester.pump();
    expect(find.text('Central Station'), findsOneWidget);

    // 8. Test clearing the destination search bar via clear button
    final clearButton = find.byIcon(Icons.clear_rounded);
    expect(clearButton, findsOneWidget);
    await tester.tap(clearButton);
    await tester.pump();
    expect(find.text('Central Station'), findsNothing);

    // 9. Test switching to SOS tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'SOS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Emergency SOS Center'), findsOneWidget);
    expect(find.text('TAP FOR HELP'), findsOneWidget);

    // 10. Test switching to Profile tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('User & Safety Profile'), findsOneWidget);

    // 11. Test switching back to Home tab
    await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Hello, Ananya 👋'), findsOneWidget);
  });

  testWidgets('Multi-route selection updates displayed factor breakdown and overall safety score', (WidgetTester tester) async {
    final route1Factors = [
      FactorScoreModel(
        factorId: 'street_lighting',
        name: 'Street Lighting & Visibility',
        score: 92.0,
        weight: 0.25,
        weightedScore: 23.0,
        rating: 'Good',
        details: 'Daylight lighting along primary corridor.',
      ),
      FactorScoreModel(
        factorId: 'community_reports',
        name: 'Community Safety Reports',
        score: 88.0,
        weight: 0.25,
        weightedScore: 22.0,
        rating: 'Low Reports',
        details: 'No reports along primary path.',
      ),
      FactorScoreModel(
        factorId: 'road_characteristics',
        name: 'Road & Area Characteristics',
        score: 86.0,
        weight: 0.20,
        weightedScore: 17.2,
        rating: 'Good Walkways',
        details: 'Continuous sidewalks.',
      ),
      FactorScoreModel(
        factorId: 'emergency_proximity',
        name: 'Nearby Emergency Services',
        score: 84.0,
        weight: 0.20,
        weightedScore: 16.8,
        rating: 'High Accessibility',
        details: 'Help points within 700m.',
      ),
      FactorScoreModel(
        factorId: 'data_reliability',
        name: 'Data Coverage & Reliability',
        score: 85.0,
        weight: 0.10,
        weightedScore: 8.5,
        rating: 'High Confidence',
        details: 'Verified geometry.',
      ),
    ];

    final route2Factors = [
      FactorScoreModel(
        factorId: 'street_lighting',
        name: 'Street Lighting & Visibility',
        score: 80.0,
        weight: 0.25,
        weightedScore: 20.0,
        rating: 'Moderate',
        details: 'Intermittent lighting on secondary avenue.',
      ),
      FactorScoreModel(
        factorId: 'community_reports',
        name: 'Community Safety Reports',
        score: 76.0,
        weight: 0.25,
        weightedScore: 19.0,
        rating: 'Minor Notice',
        details: '1 construction notice.',
      ),
      FactorScoreModel(
        factorId: 'road_characteristics',
        name: 'Road & Area Characteristics',
        score: 78.0,
        weight: 0.20,
        weightedScore: 15.6,
        rating: 'Moderate Walkways',
        details: 'Mixed sidewalk segments.',
      ),
      FactorScoreModel(
        factorId: 'emergency_proximity',
        name: 'Nearby Emergency Services',
        score: 72.0,
        weight: 0.20,
        weightedScore: 14.4,
        rating: 'Accessible',
        details: 'Emergency within 1.4 km.',
      ),
      FactorScoreModel(
        factorId: 'data_reliability',
        name: 'Data Coverage & Reliability',
        score: 75.0,
        weight: 0.10,
        weightedScore: 7.5,
        rating: 'Moderate Confidence',
        details: 'Standard geometry.',
      ),
    ];

    final comparison = RouteComparisonResult(
      routes: [
        ScoredRouteOptionModel(
          routeIndex: 0,
          routeName: 'Route 1',
          distanceMeters: 1800.0,
          durationSeconds: 1440.0,
          safetyScore: 88,
          riskLevel: 'Low Risk',
          colorCode: '#00A896',
          isRecommended: true,
          recommendationReason: 'Recommended for Safety: Highest safety score (88/100).',
          factors: route1Factors,
          safetyTips: ['Stay attentive.'],
        ),
        ScoredRouteOptionModel(
          routeIndex: 1,
          routeName: 'Route 2',
          distanceMeters: 1950.0,
          durationSeconds: 1560.0,
          safetyScore: 77,
          riskLevel: 'Low Risk',
          colorCode: '#00A896',
          isRecommended: false,
          recommendationReason: 'Alternative route option (77/100 safety score, 11 pts lower).',
          factors: route2Factors,
          safetyTips: ['Stick to main street.'],
        ),
      ],
      recommendedRouteIndex: 0,
      recommendationSummary: 'Route 1 is recommended.',
      disclaimer: 'Informational estimate.',
      dataNotice: 'Demonstration notice.',
    );

    int selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              final activeOption = comparison.routes[selectedIndex];
              return SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      children: [
                        ElevatedButton(
                          key: const ValueKey('btn_route_0'),
                          onPressed: () => setState(() => selectedIndex = 0),
                          child: const Text('Select Route 1'),
                        ),
                        ElevatedButton(
                          key: const ValueKey('btn_route_1'),
                          onPressed: () => setState(() => selectedIndex = 1),
                          child: const Text('Select Route 2'),
                        ),
                      ],
                    ),
                    Text('${activeOption.routeName} Safety Index'),
                    Text('Score: ${activeOption.safetyScore}/100'),
                    Text('Reason: ${activeOption.recommendationReason}'),
                    for (final f in activeOption.factors)
                      Text('${f.name}: ${f.score.round()}/100', key: ValueKey('factor_${activeOption.routeIndex}_${f.factorId}')),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    // Verify Route 1 is initially displayed
    expect(find.text('Route 1 Safety Index'), findsOneWidget);
    expect(find.text('Score: 88/100'), findsOneWidget);
    expect(find.text('Street Lighting & Visibility: 92/100'), findsOneWidget);
    expect(find.text('Community Safety Reports: 88/100'), findsOneWidget);
    expect(find.text('Road & Area Characteristics: 86/100'), findsOneWidget);
    expect(find.text('Nearby Emergency Services: 84/100'), findsOneWidget);
    expect(find.text('Data Coverage & Reliability: 85/100'), findsOneWidget);

    // Tap Route 2
    await tester.tap(find.byKey(const ValueKey('btn_route_1')));
    await tester.pump();

    // Verify Route 2's specific safety score and 5 factor percentages are updated!
    expect(find.text('Route 2 Safety Index'), findsOneWidget);
    expect(find.text('Score: 77/100'), findsOneWidget);
    expect(find.text('Reason: Alternative route option (77/100 safety score, 11 pts lower).'), findsOneWidget);
    expect(find.text('Street Lighting & Visibility: 80/100'), findsOneWidget);
    expect(find.text('Community Safety Reports: 76/100'), findsOneWidget);
    expect(find.text('Road & Area Characteristics: 78/100'), findsOneWidget);
    expect(find.text('Nearby Emergency Services: 72/100'), findsOneWidget);
    expect(find.text('Data Coverage & Reliability: 75/100'), findsOneWidget);

    // Old Route 1 factor scores are no longer shown
    expect(find.text('Street Lighting & Visibility: 92/100'), findsNothing);
    expect(find.text('Community Safety Reports: 88/100'), findsNothing);
  });

  group('Stage 8 – Emergency SOS Unit & Widget Tests', () {
    test('EmergencyContactsService adds, toggles selection, and removes contacts', () async {
      final service = EmergencyContactsService.forTest();
      expect(service.contacts.length, 2);
      expect(service.selectedContacts.length, 2);

      await service.addContact(name: 'Sister Anu', phone: '+91 98765 33333', relation: 'Sibling');
      expect(service.contacts.length, 3);
      expect(service.selectedContacts.length, 3);

      final addedId = service.contacts.last.id;
      await service.toggleSelection(addedId);
      expect(service.selectedContacts.length, 2);

      await service.removeContact(addedId);
      expect(service.contacts.length, 2);
    });

    test('SosService builds Google Maps link, SOS messages, and SMS URI cleanly', () {
      const point = LatLng(12.9716, 77.5946);
      final mapsUrl = SosService.buildGoogleMapsLink(point);
      expect(mapsUrl, 'https://maps.google.com/?q=12.971600,77.594600');

      final withGps = SosService.buildSosMessage(
        userName: 'Ananya Sharma',
        location: point,
        includeLocation: true,
        customNote: 'Near park gate',
      );
      expect(withGps, contains('12.971600, 77.594600'));
      expect(withGps, contains(mapsUrl));
      expect(withGps, contains('Near park gate'));

      final withheld = SosService.buildSosMessage(
        userName: 'Ananya Sharma',
        location: point,
        includeLocation: false,
      );
      expect(withheld, isNot(contains('maps.google.com')));
      expect(withheld, contains('omitted'));

      final uri = SosService.buildSmsUri(
        contacts: const [
          EmergencyContact(id: '1', name: 'Mom', phone: '+91 98765 11111'),
          EmergencyContact(id: '2', name: 'Priya', phone: '+91 98765 22222'),
        ],
        message: 'Help me',
      );
      expect(uri.toString(), 'sms:+919876511111,+919876522222?body=Help%20me');
    });

    test('SosService enforces explicit consent and handles demo backend & network failures honestly', () async {
      const contact = EmergencyContact(id: '1', name: 'Mom', phone: '+91 98765 11111');
      const point = LatLng(12.9716, 77.5946);

      // 1. Rejects missing explicit consent
      expect(
        () => SosService.triggerSosAlert(
          userName: 'Ananya',
          location: point,
          includeLocation: true,
          contacts: const [contact],
          explicitConsentConfirmed: false,
        ),
        throwsA(isA<SosException>()),
      );

      // 2. Handles honest demo_only backend response
      final demoClient = MockClient((request) async {
        expect(request.url.path, endsWith('/sos/trigger'));
        return http.Response(
          jsonEncode({
            'alert_id': 'sos-abc123',
            'status': 'demo_only',
            'status_label': 'Demo Only (Prepared — Use Device SMS/Share)',
            'is_demo_mode': true,
            'emergency_services_notified': false,
            'google_maps_link': 'https://maps.google.com/?q=12.971600,77.594600',
            'prepared_message': 'EMERGENCY SOS from Ananya',
            'contact_statuses': [
              {
                'contact_id': '1',
                'contact_name': 'Mom',
                'phone': '+91 98765 11111',
                'status': 'demo_only',
                'channel': 'backend_demo_log',
                'detail': 'Demo mode log only.',
              },
            ],
            'honest_notice': 'Demo only notice.',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final demoState = await SosService.triggerSosAlert(
        userName: 'Ananya',
        location: point,
        includeLocation: true,
        contacts: const [contact],
        explicitConsentConfirmed: true,
        client: demoClient,
      );
      expect(demoState.status, SosStatus.demoOnly);
      expect(demoState.isDemoMode, true);
      expect(demoState.emergencyServicesNotified, false);
      expect(demoState.googleMapsLink, 'https://maps.google.com/?q=12.971600,77.594600');

      // 3. Handles missing internet / SocketException honestly with FAILED + local fallback message
      final offlineClient = MockClient((_) async => throw const SocketException('Network down'));
      final failedState = await SosService.triggerSosAlert(
        userName: 'Ananya',
        location: point,
        includeLocation: true,
        contacts: const [contact],
        explicitConsentConfirmed: true,
        client: offlineClient,
      );
      expect(failedState.status, SosStatus.failed);
      expect(failedState.preparedMessage, contains('https://maps.google.com/?q=12.971600,77.594600'));
    });

    testWidgets('SosScreen enforces explicit consent, shows demo/handoff status, and allows stop/cancel without auto-calling', (WidgetTester tester) async {
      final contactsService = EmergencyContactsService.forTest();
      bool smsOpened = false;
      bool dialerOpened = false;

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/sos/trigger')) {
          return http.Response(
            jsonEncode({
              'alert_id': 'sos-test01',
              'status': 'demo_only',
              'status_label': 'Demo Only (Prepared — Use Device SMS/Share)',
              'is_demo_mode': true,
              'emergency_services_notified': false,
              'google_maps_link': 'https://maps.google.com/?q=12.971600,77.594600',
              'prepared_message': 'EMERGENCY SOS from Ananya Sharma: https://maps.google.com/?q=12.971600,77.594600',
              'contact_statuses': [
                {
                  'contact_id': 'sample_1',
                  'contact_name': 'Mom (Rajeshwari)',
                  'phone': '+91 98765 11111',
                  'status': 'demo_only',
                  'channel': 'backend_demo_log',
                  'detail': 'Demo only log.',
                },
              ],
              'honest_notice': 'Demo Only: No real SMS sent automatically.',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'alert_id': 'sos-test01',
            'status': 'sent',
            'status_label': 'Handed Off',
            'is_demo_mode': true,
            'emergency_services_notified': false,
            'prepared_message': 'EMERGENCY SOS',
            'contact_statuses': [],
            'honest_notice': 'Handed off.',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: SosScreen(
            contactsService: contactsService,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(12.9716, 77.5946),
              accuracy: 10.0,
            ),
            httpClient: mockClient,
            smsLauncher: (contacts, body) async {
              smsOpened = true;
              return true;
            },
            dialerLauncher: (number) async {
              dialerOpened = true;
              return true;
            },
          ),
        ),
      );
      await tester.pump();

      // 1. Tap SOS button -> opens explicit confirmation dialog after acquiring GPS
      await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
      await tester.pumpAndSettle();

      expect(find.text('Confirm Emergency SOS'), findsOneWidget);
      expect(find.textContaining('https://maps.google.com/?q=12.971600,77.594600'), findsWidgets);

      // 2. Confirm button must be disabled until explicit consent checkbox is checked
      final confirmBtn = tester.widget<ElevatedButton>(find.byKey(const ValueKey('sos_confirm_send_btn')));
      expect(confirmBtn.onPressed, isNull);

      // 3. Check explicit consent & confirm
      await tester.tap(find.byKey(const ValueKey('sos_explicit_consent_checkbox')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sos_confirm_send_btn')));
      await tester.pumpAndSettle();

      // 4. Honest DEMO ONLY status card & Device SMS/Share fallback buttons appear
      expect(find.byKey(const ValueKey('sos_active_status_card')), findsOneWidget);
      expect(find.text('DEMO ONLY'), findsWidgets);
      expect(smsOpened, false);
      expect(dialerOpened, false);

      // 5. User-confirmed Device SMS handoff transitions to OPENED IN APP (PRESS SEND)
      await tester.ensureVisible(find.byKey(const ValueKey('sos_device_sms_btn')));
      await tester.tap(find.byKey(const ValueKey('sos_device_sms_btn')));
      await tester.pumpAndSettle();
      expect(smsOpened, true);
      expect(find.text('OPENED IN APP (PRESS SEND)'), findsWidgets);

      // 6. Stop active alert
      await tester.ensureVisible(find.byKey(const ValueKey('sos_stop_alert_btn')));
      await tester.tap(find.byKey(const ValueKey('sos_stop_alert_btn')));
      await tester.pumpAndSettle();
      expect(find.text('STOPPED'), findsWidgets);
      expect(dialerOpened, false);
    });

    testWidgets('SosScreen handles GPS permission denial & dialog cancellation cleanly', (WidgetTester tester) async {
      final contactsService = EmergencyContactsService.forTest();
      bool backendCalled = false;

      final mockClient = MockClient((_) async {
        backendCalled = true;
        return http.Response('{}', 200);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: SosScreen(
            contactsService: contactsService,
            locationFetcher: () async => LocationResult.failure(
              'Location permission was denied.',
              LocationErrorType.permissionDenied,
            ),
            httpClient: mockClient,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
      await tester.pumpAndSettle();

      expect(find.text('GPS Location Unavailable'), findsOneWidget);
      expect(find.text('Location permission was denied.'), findsOneWidget);
      expect(find.text('Retry GPS'), findsOneWidget);

      // Cancel in confirmation dialog -> nothing dispatched to backend
      await tester.tap(find.byKey(const ValueKey('sos_dialog_cancel_btn')));
      await tester.pumpAndSettle();

      expect(backendCalled, false);
      expect(find.text('CANCELLED'), findsWidgets);
    });

    testWidgets(
      'Regression: Confirm & Prepare Alert closes dialog safely during IME & exit animation without _dependents.isEmpty crash',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.625;
        addTearDown(() {
          tester.view.resetViewInsets();
          tester.view.resetPhysicalSize();
        });

        final contactsService = EmergencyContactsService.forTest();
        final mockClient = MockClient((request) async {
          await Future.delayed(const Duration(milliseconds: 20));
          return http.Response(
            jsonEncode({
              'alert_id': 'sos-reg01',
              'status': 'demo_only',
              'status_label': 'Demo Only (Prepared — Use Device SMS/Share)',
              'is_demo_mode': true,
              'emergency_services_notified': false,
              'google_maps_link': 'https://maps.google.com/?q=12.971600,77.594600',
              'prepared_message':
                  'EMERGENCY SOS from Ananya Sharma: https://maps.google.com/?q=12.971600,77.594600 Note: Near gate 2',
              'contact_statuses': [
                {
                  'contact_id': 'sample_1',
                  'contact_name': 'Mom (Rajeshwari)',
                  'phone': '+91 98765 11111',
                  'status': 'demo_only',
                  'channel': 'backend_demo_log',
                  'detail': 'Demo mode log only.',
                },
              ],
              'honest_notice': 'Demo Only: Prepared locally on backend.',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: SosScreen(
              contactsService: contactsService,
              locationFetcher: () async {
                await Future.delayed(const Duration(milliseconds: 30));
                return LocationResult(
                  success: true,
                  position: const LatLng(12.9716, 77.5946),
                  accuracy: 10.0,
                );
              },
              httpClient: mockClient,
            ),
          ),
        );
        await tester.pump();

        // Activate SOS -> acquire GPS -> open Confirm Emergency SOS dialog
        await tester.tap(find.byKey(const ValueKey('sos_trigger_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        await tester.pumpAndSettle();

        expect(find.text('Confirm Emergency SOS'), findsOneWidget);

        // Focus Optional Situation Note field and simulate soft keyboard opening
        await tester.enterText(find.byType(TextField), 'Near gate 2');
        await tester.pump();
        tester.view.viewInsets = const FakeViewPadding(bottom: 700);
        await tester.pump();

        // Select explicit consent checkbox
        await tester.ensureVisible(find.byKey(const ValueKey('sos_explicit_consent_checkbox')));
        await tester.tap(find.byKey(const ValueKey('sos_explicit_consent_checkbox')));
        await tester.pump();

        // Tap Confirm & Prepare Alert, then simulate keyboard closing mid-transition
        await tester.tap(find.byKey(const ValueKey('sos_confirm_send_btn')));
        await tester.pump();
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        // Verify dialog closed cleanly and prepared alert card is displayed
        expect(find.text('Confirm Emergency SOS'), findsNothing);
        expect(find.byKey(const ValueKey('sos_active_status_card')), findsOneWidget);
        expect(find.text('DEMO ONLY'), findsWidgets);
        expect(find.textContaining('Near gate 2'), findsWidgets);
      },
    );
  });

  group('Stage 9 – Community Reports & Nearby Help Points Tests', () {
    setUp(() {
      CommunityReportsService.resetLocalStore(includeDemo: true);
    });

    test('CommunityReportsService validates duplicates, privacy labels, and moderation 403', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path.endsWith('/reports')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['description'] == 'duplicate') {
            return http.Response(
              jsonEncode({'detail': 'A similar report was already submitted nearby.'}),
              409,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'id': 'rep-new1',
              'category': body['category'],
              'description': body['description'],
              'latitude': body['latitude'],
              'longitude': body['longitude'],
              'distance_meters': 0.0,
              'reported_at': DateTime.now().toUtc().toIso8601String(),
              'expires_at': DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String(),
              'is_stale': false,
              'is_expired': false,
              'status': 'Pending',
              'is_community_submitted': true,
              'is_verified': false,
              'is_demo_data': false,
              'verification_notice': 'Community-submitted (Unverified)',
            }),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'PATCH' && request.url.path.contains('/status')) {
          if (request.headers['X-Moderator-Token'] != 'saferoute-mod-demo') {
            return http.Response(jsonEncode({'detail': 'Unauthorized'}), 403);
          }
          return http.Response(
            jsonEncode({
              'id': 'rep-new1',
              'category': 'Broken Streetlight',
              'latitude': 12.9716,
              'longitude': 77.5946,
              'reported_at': DateTime.now().toUtc().toIso8601String(),
              'expires_at': DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String(),
              'is_stale': false,
              'is_expired': false,
              'status': 'Reviewed',
              'is_community_submitted': true,
              'is_verified': false,
              'is_demo_data': false,
              'verification_notice': 'Community-submitted (Unverified)',
            }),
            200,
          );
        }

        return http.Response(
          jsonEncode({
            'reports': [
              {
                'id': 'demo-rep-2',
                'category': 'Dark Road',
                'description': 'Demo old report',
                'latitude': 12.9708,
                'longitude': 77.5938,
                'distance_meters': 120.0,
                'reported_at': DateTime.now().toUtc().subtract(const Duration(hours: 60)).toIso8601String(),
                'expires_at': DateTime.now().toUtc().add(const Duration(days: 4)).toIso8601String(),
                'is_stale': true,
                'is_expired': false,
                'status': 'Reviewed',
                'is_community_submitted': true,
                'is_verified': false,
                'is_demo_data': true,
                'verification_notice': 'Demo Sample (Unverified — For Demonstration Only)',
                'stale_warning': 'Older report (>48h) — conditions may have changed.',
              },
            ],
            'total_count': 1,
            'radius_meters': 5000.0,
            'has_demo_data': true,
            'disclaimer': 'Community reports are unverified.',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final created = await CommunityReportsService.submitReport(
        category: 'Broken Streetlight',
        description: 'Out near main corner',
        location: const LatLng(12.9716, 77.5946),
        client: mockClient,
      );
      expect(created.id, 'rep-new1');
      expect(created.isVerified, false);
      expect(created.status, 'Pending');

      await expectLater(
        CommunityReportsService.submitReport(
          category: 'Broken Streetlight',
          description: 'duplicate',
          location: const LatLng(12.9716, 77.5946),
          client: mockClient,
        ),
        throwsA(isA<ReportException>().having((e) => e.isDuplicate, 'isDuplicate', true)),
      );

      final nearby = await CommunityReportsService.fetchNearbyReports(
        center: const LatLng(12.9716, 77.5946),
        client: mockClient,
      );
      expect(nearby.reports.length, 1);
      expect(nearby.reports.first.isStale, true);
      expect(nearby.reports.first.isDemoData, true);

      await expectLater(
        CommunityReportsService.updateReportStatus(
          reportId: 'rep-new1',
          status: 'Reviewed',
          moderatorToken: 'wrong',
          client: mockClient,
        ),
        throwsA(isA<ReportException>().having((e) => e.isUnauthorized, 'isUnauthorized', true)),
      );

      final moderated = await CommunityReportsService.updateReportStatus(
        reportId: 'rep-new1',
        status: 'Reviewed',
        moderatorToken: 'saferoute-mod-demo',
        client: mockClient,
      );
      expect(moderated.status, 'Reviewed');
    });

    test('HelpPointsService parses Overpass OSM places and fails honestly without fabricating data', () async {
      final places = HelpPointsService.parseOverpassElements(
        elements: [
          {
            'type': 'node',
            'id': 1,
            'lat': 12.9750,
            'lon': 77.5980,
            'tags': {
              'amenity': 'hospital',
              'name': 'City Hospital',
              'addr:street': 'Main Ave',
            },
          },
          {
            'type': 'way',
            'id': 2,
            'center': {'lat': 12.9720, 'lon': 77.5950},
            'tags': {'amenity': 'police'},
          },
        ],
        userLocation: const LatLng(12.9716, 77.5946),
      );

      expect(places.length, 2);
      expect(places[0].category, 'Police Station');
      expect(places[0].name, 'Unnamed Police Station (OSM)');
      expect(places[0].isVerifiedOpen, false);
      expect(places[1].name, 'City Hospital');
      expect(places[1].directionsUrl, startsWith('https://www.google.com/maps/dir/'));

      final offlineClient = MockClient((_) async => throw const SocketException('Offline'));
      final failed = await HelpPointsService.fetchNearbyHelpPoints(
        userLocation: const LatLng(12.9716, 77.5946),
        client: offlineClient,
        allowDirectOsmFallback: false,
      );
      expect(failed.dataAvailable, false);
      expect(failed.places, isEmpty);
    });

    test('HelpPointsService falls back on Overpass timeout to mirror and Nominatim, and fails honestly when all time out', () async {
      // 1. Backend 404 + primary Overpass timeout -> Overpass mirror returns 200
      final mirrorFallbackClient = MockClient((request) async {
        final url = request.url.toString();
        if (url.contains('/help-points/nearby')) {
          return http.Response('Not Found', 404);
        }
        if (url.contains('overpass-api.de')) {
          throw TimeoutException('Primary Overpass timed out');
        }
        if (url.contains('maps.mail.ru')) {
          return http.Response(
            jsonEncode({
              'elements': [
                {
                  'type': 'node',
                  'id': 501,
                  'lat': 37.3956,
                  'lon': -122.0816,
                  'tags': {'amenity': 'police', 'name': 'Mountain View Police Department'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Unavailable', 503);
      });

      final mirrorRes = await HelpPointsService.fetchNearbyHelpPoints(
        userLocation: const LatLng(37.4220, -122.0840),
        client: mirrorFallbackClient,
      );
      expect(mirrorRes.dataAvailable, true);
      expect(mirrorRes.places.length, 1);
      expect(mirrorRes.places.first.name, 'Mountain View Police Department');

      // 2. Backend offline + both Overpass endpoints time out -> Nominatim succeeds
      final nominatimFallbackClient = MockClient((request) async {
        final url = request.url.toString();
        if (url.contains('/help-points/nearby')) {
          throw const SocketException('Backend down');
        }
        if (url.contains('overpass')) {
          throw TimeoutException('Overpass timed out');
        }
        if (url.contains('nominatim.openstreetmap.org')) {
          final q = request.url.queryParameters['q'];
          if (q == 'police') {
            return http.Response(
              jsonEncode([
                {
                  'osm_type': 'way',
                  'osm_id': 77,
                  'lat': '37.3956',
                  'lon': '-122.0816',
                  'category': 'amenity',
                  'type': 'police',
                  'name': 'Mountain View Police Department',
                  'address': {'road': 'Villa Street', 'city': 'Mountain View'},
                },
              ]),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode([
              {
                'osm_type': 'way',
                'osm_id': 88,
                'lat': '37.3682',
                'lon': '-122.0798',
                'category': 'amenity',
                'type': 'hospital',
                'name': 'El Camino Hospital',
                'address': {'road': 'Grant Road', 'city': 'Mountain View'},
              },
            ]),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Unavailable', 503);
      });

      final nomRes = await HelpPointsService.fetchNearbyHelpPoints(
        userLocation: const LatLng(37.4220, -122.0840),
        client: nominatimFallbackClient,
      );
      expect(nomRes.dataAvailable, true);
      expect(nomRes.places.length, 2);
      expect(nomRes.places.map((p) => p.category).toSet(), {'Police Station', 'Hospital'});

      // 3. All servers time out -> honest failure with zero invented facilities
      final allTimeoutClient = MockClient((_) async => throw TimeoutException('All timed out'));
      final timeoutRes = await HelpPointsService.fetchNearbyHelpPoints(
        userLocation: const LatLng(37.4220, -122.0840),
        client: allTimeoutClient,
      );
      expect(timeoutRes.dataAvailable, false);
      expect(timeoutRes.places, isEmpty);
      expect(timeoutRes.errorMessage?.toLowerCase(), contains('timed out'));
    });

    testWidgets('ReportHazardDialog handles GPS permission denial and category submission', (WidgetTester tester) async {
      bool retried = false;
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'id': 'rep-ui-1',
            'category': 'Harassment Concern',
            'description': 'Poor visibility near alley',
            'latitude': 12.9716,
            'longitude': 77.5946,
            'reported_at': DateTime.now().toUtc().toIso8601String(),
            'expires_at': DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String(),
            'is_stale': false,
            'is_expired': false,
            'status': 'Pending',
            'is_community_submitted': true,
            'is_verified': false,
            'is_demo_data': false,
            'verification_notice': 'Community-submitted (Unverified)',
          }),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      CommunityReport? submitted;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  submitted = await showDialog<CommunityReport>(
                    context: ctx,
                    builder: (_) => ReportHazardDialog(
                      locationFetcher: () async {
                        if (!retried) {
                          retried = true;
                          return LocationResult.failure(
                            'Location permission denied.',
                            LocationErrorType.permissionDenied,
                          );
                        }
                        return LocationResult(
                          success: true,
                          position: const LatLng(12.9716, 77.5946),
                          accuracy: 10.0,
                        );
                      },
                      httpClient: mockClient,
                    ),
                  );
                },
                child: const Text('Open Report Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Report Dialog'));
      await tester.pumpAndSettle();

      // Initially permission denied -> submit disabled
      expect(find.text('GPS Location Required'), findsOneWidget);
      final submitBtnBefore = tester.widget<ElevatedButton>(find.byKey(const ValueKey('report_submit_btn')));
      expect(submitBtnBefore.onPressed, isNull);

      // Retry GPS succeeds -> submit enabled
      await tester.tap(find.text('Retry GPS'));
      await tester.pumpAndSettle();
      expect(find.textContaining('12.97160, 77.59460'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('report_cat_Harassment Concern')));
      await tester.enterText(find.byKey(const ValueKey('report_description_field')), 'Poor visibility near alley');
      await tester.pump();

      await tester.ensureVisible(find.byKey(const ValueKey('report_submit_btn')));
      await tester.tap(find.byKey(const ValueKey('report_submit_btn')));
      await tester.pumpAndSettle();

      expect(submitted, isNotNull);
      expect(submitted!.category, 'Harassment Concern');
      expect(submitted!.isVerified, false);
    });

    testWidgets('MapScreen displays Stage 9 controls and Nearby Help Points sheet selection', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/help-points/nearby')) {
          return http.Response(
            jsonEncode({
              'places': [
                {
                  'osm_id': 'node/99',
                  'name': 'Central Police Station',
                  'category': 'Police Station',
                  'latitude': 12.9725,
                  'longitude': 77.5955,
                  'distance_meters': 140.0,
                  'location_text': 'Cubbon Park Road, Bengaluru',
                  'source': 'OpenStreetMap',
                  'is_verified_open': false,
                },
              ],
              'total_count': 1,
              'radius_meters': 5000.0,
              'data_available': true,
              'source_notice': 'Source: OpenStreetMap',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'reports': [],
            'total_count': 0,
            'radius_meters': 5000.0,
            'has_demo_data': false,
            'disclaimer': 'Unverified community reports.',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MapScreen(
            httpClient: mockClient,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(12.9716, 77.5946),
              accuracy: 10.0,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byKey(const ValueKey('map_report_hazard_btn')), findsOneWidget);
      expect(find.byKey(const ValueKey('map_nearby_help_btn')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('map_nearby_help_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Nearby Help Points (OpenStreetMap)'), findsOneWidget);
      expect(find.text('Central Police Station'), findsOneWidget);

      // Select place -> bottom card shows details and Open Directions button
      await tester.tap(find.text('Central Police Station'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const ValueKey('selected_help_point_card')), findsOneWidget);
      expect(find.byKey(const ValueKey('help_point_directions_btn')), findsOneWidget);
    });

    test('HelpPointsService openDirections formats exact coordinates, handles browser fallback, and reports launch failure', () async {
      const place = HelpPoint(
        osmId: 'node/4884928806',
        name: 'Mountain View Police Department',
        category: 'Police Station',
        point: LatLng(37.395615, -122.081646),
        distanceMeters: 2941.0,
        locationText: 'Villa Street, Mountain View',
      );

      expect(
        place.directionsUrl,
        'https://www.google.com/maps/dir/?api=1&destination=37.395615,-122.081646&travelmode=walking',
      );
      expect(
        place.geoUri,
        startsWith('geo:37.395615,-122.081646?q=37.395615,-122.081646('),
      );

      // 1. Native openDirections succeeds via browser fallback
      final browserRes = await HelpPointsService.openDirections(
        place,
        channelInvoker: (method, args) async {
          expect(method, 'openDirections');
          expect(args['url'], place.directionsUrl);
          expect(args['geoUrl'], place.geoUri);
          return {'success': true, 'launchedVia': 'browser'};
        },
      );
      expect(browserRes.success, true);
      expect(browserRes.launchedVia, 'browser');

      // 2. If openDirections throws, falls back to openUrl with HTTPS URL
      final calledMethods = <String>[];
      final urlFallbackRes = await HelpPointsService.openDirections(
        place,
        channelInvoker: (method, args) async {
          calledMethods.add(method);
          if (method == 'openDirections') {
            throw Exception('Method unavailable');
          }
          expect(method, 'openUrl');
          expect(args['url'], place.directionsUrl);
          return true;
        },
      );
      expect(calledMethods, ['openDirections', 'openUrl']);
      expect(urlFallbackRes.success, true);
      expect(urlFallbackRes.launchedVia, 'browser');

      // 3. Native openDirections succeeds via installed map app
      final mapAppRes = await HelpPointsService.openDirections(
        place,
        channelInvoker: (method, args) async {
          expect(method, 'openDirections');
          expect(args['url'], place.directionsUrl);
          return {'success': true, 'launchedVia': 'map_app'};
        },
      );
      expect(mapAppRes.success, true);
      expect(mapAppRes.launchedVia, 'map_app');

      // 4. Rejects invalid/zero coordinates without calling channel or faking destinations
      bool invalidCalled = false;
      const zeroPlace = HelpPoint(
        osmId: 'node/0',
        name: 'Zero Coords',
        category: 'Hospital',
        point: LatLng(0.0, 0.0),
        distanceMeters: 0.0,
        locationText: 'Unknown',
      );
      final invalidRes = await HelpPointsService.openDirections(
        zeroPlace,
        channelInvoker: (_, _) async {
          invalidCalled = true;
          return {'success': true};
        },
      );
      expect(invalidCalled, false);
      expect(invalidRes.success, false);
      expect(invalidRes.errorMessage, contains('Invalid destination coordinates'));

      // 5. When neither map app nor browser is available, returns useful error message
      final failRes = await HelpPointsService.openDirections(
        place,
        channelInvoker: (method, _) async {
          return {'success': false, 'error': 'No map app or web browser available.'};
        },
      );
      expect(failRes.success, false);
      expect(failRes.errorMessage, contains('No map app or web browser'));
    });

    testWidgets('MapScreen Open Directions triggers directionsLauncher and handles failure gracefully', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(() => tester.view.resetPhysicalSize());

      HelpPoint? launchedPlace;
      bool simulateLaunchFailure = false;

      final mockClient = MockClient((request) async {
        if (request.url.host.contains('routing.openstreetmap.de')) {
          return http.Response(
            jsonEncode({
              'code': 'Ok',
              'routes': [
                {
                  'distance': 1200.0,
                  'duration': 900.0,
                  'geometry': {
                    'coordinates': [
                      [-122.0840, 37.4220],
                      [-122.0830, 37.4100],
                      [-122.081646, 37.395615],
                    ],
                  },
                },
                {
                  'distance': 950.0,
                  'duration': 720.0,
                  'geometry': {
                    'coordinates': [
                      [-122.0840, 37.4220],
                      [-122.0825, 37.4080],
                      [-122.081646, 37.395615],
                    ],
                  },
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path.contains('/safety/compare-routes')) {
          return http.Response(
            jsonEncode({
              'recommended_route_index': 0,
              'recommendation_reason': 'Well-lit main corridor with nearby help points.',
              'routes': [
                {
                  'route_index': 0,
                  'route_name': 'Route 1',
                  'safety_score': 84,
                  'risk_level': 'Low Risk',
                  'color_code': '#00A896',
                  'recommendation_reason': 'Higher street lighting and lower report density.',
                  'distance_meters': 1200.0,
                  'duration_seconds': 900.0,
                  'is_recommended': true,
                  'factors': [
                    {
                      'factor_id': 'street_lighting',
                      'name': 'Street Lighting',
                      'score': 88.0,
                      'weight': 0.25,
                      'weighted_score': 22.0,
                      'rating': 'Good',
                      'details': 'Main avenue lighting.',
                      'is_simulated': true,
                    },
                  ],
                  'safety_tips': ['Stay on well-lit sidewalks.'],
                },
                {
                  'route_index': 1,
                  'route_name': 'Route 2',
                  'safety_score': 66,
                  'risk_level': 'Medium Risk',
                  'color_code': '#F59E0B',
                  'recommendation_reason': 'Shorter shortcut with fewer lit segments.',
                  'distance_meters': 950.0,
                  'duration_seconds': 720.0,
                  'is_recommended': false,
                  'factors': [
                    {
                      'factor_id': 'street_lighting',
                      'name': 'Street Lighting',
                      'score': 62.0,
                      'weight': 0.25,
                      'weighted_score': 15.5,
                      'rating': 'Moderate',
                      'details': 'Side street segments.',
                      'is_simulated': true,
                    },
                  ],
                  'safety_tips': ['Share live route if walking late.'],
                },
              ],
              'disclaimer': 'Advisory safety score only.',
              'data_notice': 'Simulated road & lighting factors.',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path.contains('/help-points/nearby')) {
          return http.Response(
            jsonEncode({
              'places': [
                {
                  'osm_id': 'node/4884928806',
                  'name': 'Mountain View Police Department',
                  'category': 'Police Station',
                  'latitude': 37.395615,
                  'longitude': -122.081646,
                  'distance_meters': 2941.0,
                  'location_text': 'Villa Street, Mountain View',
                  'source': 'OpenStreetMap',
                  'is_verified_open': false,
                },
                {
                  'osm_id': 'node/99887766',
                  'name': 'El Camino Hospital',
                  'category': 'Hospital',
                  'latitude': 37.3689,
                  'longitude': -122.0795,
                  'distance_meters': 4200.0,
                  'location_text': 'Grant Road, Mountain View',
                  'source': 'OpenStreetMap',
                  'is_verified_open': false,
                },
              ],
              'total_count': 2,
              'radius_meters': 8000.0,
              'data_available': true,
              'source_notice': 'Source: OpenStreetMap',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'reports': [],
            'total_count': 0,
            'radius_meters': 5000.0,
            'has_demo_data': false,
            'disclaimer': 'Unverified reports.',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MapScreen(
            httpClient: mockClient,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(37.4220, -122.0840),
              accuracy: 10.0,
            ),
            directionsLauncher: (place) async {
              launchedPlace = place;
              if (simulateLaunchFailure) {
                return const DirectionsLaunchResult(
                  success: false,
                  errorMessage: 'No browser or map app available.',
                );
              }
              return const DirectionsLaunchResult(success: true, launchedVia: 'browser');
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byKey(const ValueKey('map_nearby_help_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Mountain View Police Department'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Requesting directions previews the route inside SafeRoute WITHOUT opening Google Maps
      await tester.tap(find.byKey(const ValueKey('help_point_directions_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(launchedPlace, isNull);
      // Collapsed route panel is shown by default with summary metrics
      expect(find.byKey(const ValueKey('collapsed_route_panel')), findsOneWidget);
      expect(find.text('Available Routes'), findsOneWidget);
      expect(find.text('2 routes'), findsOneWidget);
      expect(find.byKey(const ValueKey('open_google_maps_btn')), findsOneWidget);
      expect(find.text('1.2 km'), findsOneWidget);
      expect(find.text('15 mins'), findsOneWidget);
      expect(find.textContaining('84'), findsWidgets);

      // Expand route panel -> select Route 2 -> panel automatically collapses
      await tester.tap(find.byKey(const ValueKey('expand_route_panel_tap')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('expanded_route_panel')), findsOneWidget);

      await tester.tap(find.text('Route 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('collapsed_route_panel')), findsOneWidget);
      expect(find.text('950 m'), findsOneWidget);
      expect(find.text('12 mins'), findsOneWidget);

      // Explicit "Open in Google Maps" launches external navigation with exact coordinates
      await tester.ensureVisible(find.byKey(const ValueKey('open_google_maps_btn')));
      await tester.tap(find.byKey(const ValueKey('open_google_maps_btn')));
      await tester.pump();
      expect(launchedPlace?.point.latitude, closeTo(37.395615, 0.0001));
      expect(launchedPlace?.point.longitude, closeTo(-122.081646, 0.0001));

      // Failure tap displays helpful snackbar + Copy Link action
      simulateLaunchFailure = true;
      await tester.tap(find.byKey(const ValueKey('open_google_maps_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('No browser or map app available.'), findsOneWidget);
      expect(find.text('Copy Link'), findsOneWidget);

      // Dismiss SnackBar and clear routes to reset the in-app preview
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Clear Routes'));
      await tester.tap(find.text('Clear Routes'));
      await tester.pump();
      expect(find.byKey(const ValueKey('open_google_maps_btn')), findsNothing);
    });

    testWidgets('Hospital selection previews route in-app and handles OSRM routing failure gracefully', (WidgetTester tester) async {
      HelpPoint? launchedPlace;
      final failRouteClient = MockClient((request) async {
        if (request.url.host.contains('routing.openstreetmap.de')) {
          return http.Response('Service Unavailable', 503);
        }
        if (request.url.path.contains('/help-points/nearby')) {
          return http.Response(
            jsonEncode({
              'places': [
                {
                  'osm_id': 'node/99887766',
                  'name': 'El Camino Hospital',
                  'category': 'Hospital',
                  'latitude': 37.3689,
                  'longitude': -122.0795,
                  'distance_meters': 4200.0,
                  'location_text': 'Grant Road, Mountain View',
                  'source': 'OpenStreetMap',
                  'is_verified_open': false,
                },
              ],
              'total_count': 1,
              'radius_meters': 8000.0,
              'data_available': true,
              'source_notice': 'Source: OpenStreetMap',
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'reports': [],
            'total_count': 0,
            'radius_meters': 5000.0,
            'has_demo_data': false,
            'disclaimer': 'Unverified reports.',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MapScreen(
            httpClient: failRouteClient,
            locationFetcher: () async => LocationResult(
              success: true,
              position: const LatLng(37.4220, -122.0840),
              accuracy: 10.0,
            ),
            directionsLauncher: (place) async {
              launchedPlace = place;
              return const DirectionsLaunchResult(success: true, launchedVia: 'browser');
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byKey(const ValueKey('map_nearby_help_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('El Camino Hospital'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(const ValueKey('help_point_directions_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(launchedPlace, isNull);
      expect(find.byKey(const ValueKey('open_google_maps_fallback_btn')), findsOneWidget);
    });
  });
}
