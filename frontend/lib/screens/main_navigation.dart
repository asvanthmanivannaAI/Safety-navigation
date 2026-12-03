// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'map_screen.dart';
import 'sos_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  const MainNavigation({super.key, this.initialIndex = 0});

  @override
  State<MainNavigation> createState() => MainNavigationState();

  static MainNavigationState? of(BuildContext context) {
    return context.findAncestorStateOfType<MainNavigationState>();
  }
}

class MainNavigationState extends State<MainNavigation> {
  late int _currentIndex;
  final ValueNotifier<String?> _mapActionNotifier = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void dispose() {
    _mapActionNotifier.dispose();
    super.dispose();
  }

  void switchTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void openMapFeature(String action) {
    setState(() {
      _currentIndex = 1;
    });
    _mapActionNotifier.value = action;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onNavigateToTab: switchTab),
      MapScreen(mapActionNotifier: _mapActionNotifier),
      const SosScreen(),
      const ProfileScreen(),
    ];

    final isSosSelected = _currentIndex == 2;
    final l10n = LocaleController.l10nOf(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          border: const Border(
            top: BorderSide(color: AppTheme.borderHairline, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryNavy.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            key: const ValueKey('main_bottom_navigation'),
            selectedIndex: _currentIndex,
            onDestinationSelected: switchTab,
            animationDuration: const Duration(milliseconds: 240),
            backgroundColor: AppTheme.surfaceWhite,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            indicatorColor: isSosSelected
                ? AppTheme.alertRed.withValues(alpha: 0.14)
                : AppTheme.accentTeal.withValues(alpha: 0.14),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(
                  Icons.home_rounded,
                  color: AppTheme.primaryNavy,
                ),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.map_outlined),
                selectedIcon: const Icon(
                  Icons.map_rounded,
                  color: AppTheme.primaryNavy,
                ),
                label: l10n.navMap,
              ),
              NavigationDestination(
                icon: const Icon(
                  Icons.emergency_outlined,
                  color: AppTheme.alertRed,
                ),
                selectedIcon: const Icon(
                  Icons.emergency_rounded,
                  color: AppTheme.alertRed,
                ),
                label: l10n.navSos,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(
                  Icons.person_rounded,
                  color: AppTheme.primaryNavy,
                ),
                label: l10n.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
