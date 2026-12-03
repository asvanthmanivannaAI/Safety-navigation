// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute_app/theme/app_theme.dart';
import 'package:saferoute_app/widgets/common/safe_common_widgets.dart';

void main() {
  test('AppTheme defines Clean & Premium palette, AppBar, NavigationBar, Switch, and accessible typography', () {
    final theme = AppTheme.lightTheme;

    expect(theme.scaffoldBackgroundColor, AppTheme.backgroundLight);
    expect(theme.appBarTheme.backgroundColor, AppTheme.surfaceWhite);
    expect(theme.appBarTheme.foregroundColor, AppTheme.primaryNavy);
    expect(theme.appBarTheme.elevation, 0);

    expect(theme.navigationBarTheme.backgroundColor, AppTheme.surfaceWhite);
    expect(theme.navigationBarTheme.elevation, 0);

    final selectedTrack = theme.switchTheme.trackColor?.resolve({WidgetState.selected});
    expect(selectedTrack, AppTheme.accentTeal);

    expect(theme.textTheme.bodyMedium?.fontSize, greaterThanOrEqualTo(14));
    expect(theme.textTheme.bodySmall?.fontSize, greaterThanOrEqualTo(12));
  });

  testWidgets('SafeSurfaceCard and SafeStatusPill render cleanly and handle taps', (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              SafeSurfaceCard(
                onTap: () => tapped = true,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Route Summary'),
                    SafeStatusPill(
                      label: 'LOW RISK',
                      tone: SafeStatusTone.teal,
                      showDot: true,
                    ),
                  ],
                ),
              ),
              const SafeStatusPill(
                label: 'UNVERIFIED',
                tone: SafeStatusTone.amber,
                icon: Icons.warning_amber_rounded,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Route Summary'), findsOneWidget);
    expect(find.text('LOW RISK'), findsOneWidget);
    expect(find.text('UNVERIFIED'), findsOneWidget);

    await tester.tap(find.text('Route Summary'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('SafeSectionHeader, SafeMetricTile, SafeNoticeBanner, and SafeSheetScaffold render without overflow', (WidgetTester tester) async {
    bool actionClicked = false;
    bool retryClicked = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SizedBox(
            height: 560,
            child: SafeSheetScaffold(
              title: 'Nearby Help Points',
              subtitle: 'OpenStreetMap data',
              filterBar: SafeSectionHeader(
                title: 'Quick Stats',
                subtitle: 'Estimated walking route',
                actionLabel: 'Details',
                onActionTap: () => actionClicked = true,
              ),
              noticeBanner: SafeNoticeBanner(
                title: 'Advisory',
                message: 'Opening hours are not verified in real time.',
                tone: SafeNoticeTone.warning,
                actionLabel: 'Retry',
                onActionTap: () => retryClicked = true,
              ),
              child: const SingleChildScrollView(
                child: Row(
                  children: [
                    Expanded(
                      child: SafeMetricTile(
                        icon: Icons.straighten_rounded,
                        label: 'DISTANCE',
                        value: '1.4 km',
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: SafeMetricTile(
                        icon: Icons.lightbulb_outline_rounded,
                        label: 'Lighting',
                        value: 'Good',
                        centered: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Nearby Help Points'), findsOneWidget);
    expect(find.text('Quick Stats'), findsOneWidget);
    expect(find.text('1.4 km'), findsOneWidget);
    expect(find.text('Advisory'), findsOneWidget);

    await tester.tap(find.text('Details'));
    await tester.pump();
    expect(actionClicked, isTrue);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retryClicked, isTrue);
  });
}
