// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common/safe_notice_banner.dart';
import '../widgets/common/safe_status_pill.dart';

/// Compact metric/highlight item displayed inside a User Guide topic card.
class UserGuideHighlight {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const UserGuideHighlight({
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor = AppTheme.accentTealDark,
  });
}

/// Data model describing one interactive topic in SafeRoute's beginner guide.
class UserGuideTopic {
  final String id;
  final String shortLabel;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final String badgeLabel;
  final SafeStatusTone badgeTone;
  final String summary;
  final List<String> steps;
  final List<UserGuideHighlight> highlights;
  final String? honestNoticeTitle;
  final String? honestNoticeMessage;
  final SafeNoticeTone honestNoticeTone;

  const UserGuideTopic({
    required this.id,
    required this.shortLabel,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.badgeLabel,
    required this.badgeTone,
    required this.summary,
    required this.steps,
    required this.highlights,
    this.honestNoticeTitle,
    this.honestNoticeMessage,
    this.honestNoticeTone = SafeNoticeTone.info,
  });
}

/// All 9 beginner-friendly walkthrough topics for SafeRoute.
const List<UserGuideTopic> kSafeRouteGuideTopics = [
  UserGuideTopic(
    id: 'home_dashboard',
    shortLabel: 'Home',
    title: 'Home Dashboard',
    subtitle: 'Your starting point for navigation tools, backend status, and SOS access.',
    icon: Icons.home_rounded,
    accentColor: AppTheme.primaryNavy,
    badgeLabel: 'OVERVIEW',
    badgeTone: SafeStatusTone.navy,
    summary:
        'The Home tab gives you a calm overview without clutter. From here you can jump directly to destination search, open Nearby Help, check community reports, inspect server connectivity, or reach Emergency SOS.',
    steps: [
      'Check the top-right status pill ("API Connected" or "API Offline") — tap it anytime to re-check backend connectivity.',
      'Tap "Search safe destination..." to jump straight to the Map tab and plan a walk.',
      'Use the 4 feature cards ("Safe Routes", "SOS Handoff", "Safety Reports", "Nearby Help") as one-tap shortcuts.',
      'Tap the settings gear icon at the top right to view safety preferences and connectivity diagnostics.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.cloud_done_outlined,
        label: 'Status Pill',
        value: 'Live API Check',
        accentColor: AppTheme.accentTealDark,
      ),
      UserGuideHighlight(
        icon: Icons.grid_view_rounded,
        label: 'Shortcuts',
        value: '4 Core Tools',
        accentColor: AppTheme.primaryNavy,
      ),
    ],
    honestNoticeTitle: 'About Sample & Demo Information',
    honestNoticeMessage:
        'Sign-in accounts and profile details use Local Demo Mode on your device. Home overview cards labeled SAMPLE / MODEL INFO explain capabilities rather than showing live crime or street-sensor streams.',
    honestNoticeTone: SafeNoticeTone.info,
  ),
  UserGuideTopic(
    id: 'map_location',
    shortLabel: 'Map & GPS',
    title: 'Map & Current Location',
    subtitle: 'View OpenStreetMap streets and request your live GPS position safely.',
    icon: Icons.my_location_rounded,
    accentColor: AppTheme.accentTealDark,
    badgeLabel: 'ON-DEMAND GPS',
    badgeTone: SafeStatusTone.teal,
    summary:
        'SafeRoute displays interactive OpenStreetMap street maps centered around your current position. GPS is requested only when needed for navigation, reporting, or SOS — never tracked secretly in the background.',
    steps: [
      'Allow location permission when prompted so SafeRoute can center the map on your position.',
      'Look at the bottom status card to confirm "ACQUIRED" coordinates and accuracy in meters.',
      'Use the floating "+" and "-" buttons on the right to zoom, or tap the target button to recenter on yourself.',
      'Tap the top-right location icon anytime if you walked to a new spot and want a fresh GPS reading.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.public_rounded,
        label: 'Map Tiles',
        value: 'OpenStreetMap',
        accentColor: AppTheme.accentTealDark,
      ),
      UserGuideHighlight(
        icon: Icons.lock_outline_rounded,
        label: 'Privacy',
        value: 'No Background Track',
        accentColor: AppTheme.primaryNavy,
      ),
    ],
    honestNoticeTitle: 'Map & GPS Availability',
    honestNoticeMessage:
        'Map tiles and addresses rely on public OpenStreetMap services and active device GPS permissions. Indoors or on emulators without a mock location fix, GPS may stay pending until granted or set.',
    honestNoticeTone: SafeNoticeTone.neutral,
  ),
  UserGuideTopic(
    id: 'destination_search',
    shortLabel: 'Search',
    title: 'Destination Search',
    subtitle: 'Find landmarks, bus stops, stations, and streets before you start walking.',
    icon: Icons.search_rounded,
    accentColor: AppTheme.accentTeal,
    badgeLabel: 'NOMINATIM SEARCH',
    badgeTone: SafeStatusTone.teal,
    summary:
        'Type any nearby destination in the white search bar at the top of the Map screen. Matching places from OpenStreetMap Nominatim appear automatically after a short pause so you can pick the exact spot.',
    steps: [
      'Tap the "Search destination..." bar at the top of the Map screen and type a landmark, road, or station name.',
      'Wait briefly (under a second) for Nominatim suggestions to load below the bar.',
      'Tap the matching place in the list to place a red destination flag on the map.',
      'Tap the clear ("X") icon inside the search bar or "Clear" on the bottom card anytime to start over.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.place_outlined,
        label: 'Geocoding',
        value: 'OSM Nominatim',
        accentColor: AppTheme.accentTealDark,
      ),
      UserGuideHighlight(
        icon: Icons.touch_app_outlined,
        label: 'Selection',
        value: 'One-Tap Pin',
        accentColor: AppTheme.primaryNavy,
      ),
    ],
    honestNoticeTitle: 'Public Search Rate Limits',
    honestNoticeMessage:
        'Public OpenStreetMap Nominatim servers limit rapid requests. If a search fails or returns no matches, wait a few seconds or try a clearer street or landmark name.',
    honestNoticeTone: SafeNoticeTone.neutral,
  ),
  UserGuideTopic(
    id: 'walking_routes',
    shortLabel: 'Routes',
    title: 'Walking Route Generation',
    subtitle: 'Generate practical pedestrian walking paths from your live GPS location.',
    icon: Icons.directions_walk_rounded,
    accentColor: AppTheme.primaryNavy,
    badgeLabel: 'OSRM ROUTING',
    badgeTone: SafeStatusTone.blue,
    summary:
        'As soon as you choose a destination with GPS active, SafeRoute requests pedestrian walking routes from OpenStreetMap OSRM and calculates walking distance and estimated walk duration.',
    steps: [
      'Ensure your live GPS status shows ACQUIRED before or right after selecting a destination.',
      'SafeRoute automatically fetches up to two practical walking routes and draws them on the map.',
      'Check the Distance and Walk Time metric tiles for the currently selected route.',
      'Tap "Fit Map" to zoom out smoothly and see your entire walking path from start to finish.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.alt_route_rounded,
        label: 'Path Engine',
        value: 'OSRM Pedestrian',
        accentColor: AppTheme.infoBlue,
      ),
      UserGuideHighlight(
        icon: Icons.timer_outlined,
        label: 'Metrics',
        value: 'km & Walk Mins',
        accentColor: AppTheme.accentTealDark,
      ),
    ],
    honestNoticeTitle: 'Routing Data Disclosure',
    honestNoticeMessage:
        'Walking directions come from OpenStreetMap road and footpath data. Temporary construction, closed gates, or local obstructions may not appear on the map — always follow real-world sidewalks and signals.',
    honestNoticeTone: SafeNoticeTone.neutral,
  ),
  UserGuideTopic(
    id: 'safety_scores',
    shortLabel: 'Safety Score',
    title: 'Alternative Routes & Safety Scores',
    subtitle: 'Compare alternative walking options with transparent 0–100 estimates.',
    icon: Icons.verified_user_outlined,
    accentColor: AppTheme.accentTealDark,
    badgeLabel: 'ADVISORY ESTIMATE',
    badgeTone: SafeStatusTone.amber,
    summary:
        'When multiple walking routes exist, SafeRoute compares them side by side so you do not have to guess blindly. Each route gets a transparent rule-based score from 0 to 100 and highlights why the recommended route scored higher.',
    steps: [
      'Scroll horizontally across Route 1 ("SAFEST") and Route 2 ("ALT") cards to compare scores, distances, and walk times.',
      'Tap any route card to highlight its path on the map and update the recommendation banner and score index.',
      'Tap "Factors" inside the Safety Index card to inspect all 5 weighted factor scores (Street Lighting, Community Reports, Road Type, Nearby Help, and Data Coverage).',
      'Review the contextual safety tips listed below the factor bars for your chosen path.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.star_outline_rounded,
        label: 'Scale',
        value: '0 – 100 Score',
        accentColor: AppTheme.accentTealDark,
      ),
      UserGuideHighlight(
        icon: Icons.analytics_outlined,
        label: 'Breakdown',
        value: '5 Factors',
        accentColor: AppTheme.warningAmber,
      ),
    ],
    honestNoticeTitle: 'Important Safety Score Limitations',
    honestNoticeMessage:
        'Safety scores are informational rule-based estimates derived from map attributes, time of day, and unverified/demo hazard notices. They do NOT monitor live CCTV or real-time crime and never guarantee personal safety.',
    honestNoticeTone: SafeNoticeTone.warning,
  ),
  UserGuideTopic(
    id: 'community_reports',
    shortLabel: 'Reports',
    title: 'Community Hazard Reports',
    subtitle: 'View nearby hazard notices and submit anonymous concern reports.',
    icon: Icons.report_problem_outlined,
    accentColor: AppTheme.warningAmber,
    badgeLabel: 'UNVERIFIED DATA',
    badgeTone: SafeStatusTone.amber,
    summary:
        'Travelers can view nearby hazard pins (like broken streetlights or dark stretches) and anonymously flag new concerns at their current GPS location to inform others nearby.',
    steps: [
      'Tap the "Reports" filter chip on the Map or tap any colored hazard marker on the map to read details.',
      'To report an issue where you are standing, tap the amber "Report" button on the left side of the Map.',
      'Wait for your GPS coordinates to lock, choose a category (e.g., Broken Streetlight), optionally add a brief description without personal details, and tap "Submit Report".',
      'Look out for "Pending", "DEMO SAMPLE", and "Older (>48h)" badges when reading any report.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.visibility_off_outlined,
        label: 'Identity',
        value: 'Anonymous',
        accentColor: AppTheme.accentTealDark,
      ),
      UserGuideHighlight(
        icon: Icons.schedule_rounded,
        label: 'Freshness',
        value: 'Stale >48h Flag',
        accentColor: AppTheme.warningAmber,
      ),
    ],
    honestNoticeTitle: 'Unverified & In-Memory Report Storage',
    honestNoticeMessage:
        'Community reports are user-submitted, NOT automatically verified, and NOT sent to police. Sample reports labeled DEMO SAMPLE exist for demonstration, and backend report storage resets when the server restarts.',
    honestNoticeTone: SafeNoticeTone.warning,
  ),
  UserGuideTopic(
    id: 'nearby_help',
    shortLabel: 'Help Points',
    title: 'Nearby Police Stations & Hospitals',
    subtitle: 'Discover real OpenStreetMap public help locations and open walking directions.',
    icon: Icons.local_hospital_rounded,
    accentColor: AppTheme.infoBlue,
    badgeLabel: 'LIVE OSM DATA',
    badgeTone: SafeStatusTone.blue,
    summary:
        'Use Help Points to locate documented police stations and hospitals near your GPS location from OpenStreetMap, filter by category, preview distance, and hand off to your maps app for turn-by-turn directions.',
    steps: [
      'Tap "Help Points" on the Map (or choose the "Police" or "Hospitals" filter chips at the top).',
      'Wait a few seconds for genuine nearby OpenStreetMap Overpass/Nominatim locations to load.',
      'Switch cleanly between "All", "Police", and "Hospitals" inside the sheet without closing it.',
      'Tap any listing to focus it on the map, or tap "Open Directions" to open Google Maps or your browser.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.local_police_outlined,
        label: 'Categories',
        value: 'Police & Clinics',
        accentColor: AppTheme.infoBlue,
      ),
      UserGuideHighlight(
        icon: Icons.directions_rounded,
        label: 'Navigation',
        value: 'Maps Handoff',
        accentColor: AppTheme.accentTealDark,
      ),
    ],
    honestNoticeTitle: 'Availability Not Verified in Real Time',
    honestNoticeMessage:
        'Help Point names, addresses, and hours come from OpenStreetMap contributors. SafeRoute cannot confirm whether a clinic or police post is currently open, staffed, or accepting walk-ins.',
    honestNoticeTone: SafeNoticeTone.info,
  ),
  UserGuideTopic(
    id: 'profile_contacts',
    shortLabel: 'Contacts',
    title: 'Profile & Trusted Contacts',
    subtitle: 'Manage the people who will be included when you prepare an SOS alert.',
    icon: Icons.contacts_rounded,
    accentColor: AppTheme.primaryNavy,
    badgeLabel: 'SAVED ON DEVICE',
    badgeTone: SafeStatusTone.navy,
    summary:
        'Your Profile screen holds your trusted emergency contact list. Choosing who is checked determines whose phone numbers are prefilled if you activate Emergency SOS.',
    steps: [
      'Open the Profile tab at the bottom right to inspect your Demo Profile card and contact list.',
      'Use the checkbox beside each contact to include or exclude them from SOS alert preparation.',
      'Tap "Add Contact" to save a family member, friend, or guardian with their name, phone, and relation.',
      'Keep at least 1 trusted contact checked — Emergency SOS will ask you to select someone before activating.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.checklist_rounded,
        label: 'Selection',
        value: 'Check for SOS',
        accentColor: AppTheme.accentTealDark,
      ),
      UserGuideHighlight(
        icon: Icons.phone_android_rounded,
        label: 'Storage',
        value: 'Local Device',
        accentColor: AppTheme.primaryNavy,
      ),
    ],
    honestNoticeTitle: 'Demo Profile Disclosure',
    honestNoticeMessage:
        'Sample identity details ("Ananya Sharma" / "DEMO PROFILE") are stored locally for demonstration without cloud account sync. Always verify real phone numbers when testing with people you trust.',
    honestNoticeTone: SafeNoticeTone.info,
  ),
  UserGuideTopic(
    id: 'emergency_sos',
    shortLabel: 'Emergency SOS',
    title: 'Emergency SOS Process',
    subtitle: 'Consent-first alert preparation, manual SMS handoff, and hotline dialer.',
    icon: Icons.emergency_rounded,
    accentColor: AppTheme.alertRed,
    badgeLabel: 'MANUAL SEND',
    badgeTone: SafeStatusTone.red,
    summary:
        'SafeRoute is built so you are always in control. Tapping SOS gathers one-time GPS and opens a confirmation dialog where you explicitly decide whether to attach coordinates and share a prepared message.',
    steps: [
      'In the SOS tab, tap the large red "SOS — TAP FOR HELP" button (at least 1 trusted contact must be selected).',
      'Review the "Confirm Emergency SOS" dialog: check the GPS link, add an optional note, and tick the required explicit consent box.',
      'Tap "Confirm & Prepare Alert" to generate your formatted emergency message and backend demo record.',
      'Tap "Open Device SMS" to open your messaging app pre-filled — review the message and press Send yourself, or tap 112 / 1091 / 108 to confirm opening your phone dialer.',
    ],
    highlights: [
      UserGuideHighlight(
        icon: Icons.verified_outlined,
        label: 'Safety Gate',
        value: 'Explicit Consent',
        accentColor: AppTheme.alertRed,
      ),
      UserGuideHighlight(
        icon: Icons.sms_outlined,
        label: 'SMS Delivery',
        value: 'You Press Send',
        accentColor: AppTheme.primaryNavy,
      ),
    ],
    honestNoticeTitle: 'Critical SOS Disclosure (No Automatic Dispatch)',
    honestNoticeMessage:
        'SafeRoute prepares an SMS handoff and opens your device messaging app — YOU must press Send inside your SMS app for messages to leave your phone. Police or 112 are never contacted automatically; dial 112 directly in immediate danger.',
    honestNoticeTone: SafeNoticeTone.danger,
  ),
];
