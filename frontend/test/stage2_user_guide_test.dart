// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute_app/models/user_guide_topic.dart';
import 'package:saferoute_app/screens/user_guide_screen.dart';
import 'package:saferoute_app/theme/app_theme.dart';

void main() {
  test('kSafeRouteGuideTopics includes all 9 topics with honest disclosures', () {
    expect(kSafeRouteGuideTopics.length, 9);
    expect(kSafeRouteGuideTopics.map((t) => t.title).toList(), [
      'Home Dashboard',
      'Map & Current Location',
      'Destination Search',
      'Walking Route Generation',
      'Alternative Routes & Safety Scores',
      'Community Hazard Reports',
      'Nearby Police Stations & Hospitals',
      'Profile & Trusted Contacts',
      'Emergency SOS Process',
    ]);

    for (final topic in kSafeRouteGuideTopics) {
      expect(topic.steps, isNotEmpty);
      expect(topic.summary.trim(), isNotEmpty);
      expect(topic.honestNoticeMessage, isNotNull);
    }

    expect(
      kSafeRouteGuideTopics[4].honestNoticeMessage,
      contains('do NOT guarantee personal safety'.replaceFirst('do NOT', 'never')),
    );
    expect(kSafeRouteGuideTopics[5].honestNoticeMessage, contains('NOT automatically verified'));
    expect(kSafeRouteGuideTopics[8].honestNoticeMessage, contains('press Send inside your SMS app'));
  });

  testWidgets(
    'UserGuideScreen tracks progress 1..9, supports Next/Previous, topic chips, sheet jump, and Finish pop',
    (WidgetTester tester) async {
      bool popped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    await Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const UserGuideScreen(),
                      ),
                    );
                    popped = true;
                  },
                  child: const Text('Launch Guide'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Launch Guide'));
      await tester.pumpAndSettle();

      // Starts on Step 1 of 9 with Previous disabled
      expect(find.text('Interactive User Guide'), findsOneWidget);
      expect(find.text('Step 1 of 9'), findsOneWidget);
      expect(find.text('Home Dashboard'), findsOneWidget);
      final prevDisabled = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('guide_prev_btn')),
      );
      expect(prevDisabled.onPressed, isNull);

      // Next advances to Step 2
      await tester.tap(find.byKey(const ValueKey('guide_next_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 9'), findsOneWidget);
      expect(find.text('Map & Current Location'), findsOneWidget);

      // Previous navigates back to Step 1
      await tester.tap(find.byKey(const ValueKey('guide_prev_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 9'), findsOneWidget);

      // Jump directly to Topic 5 via topic chip
      await tester.ensureVisible(find.byKey(const ValueKey('guide_topic_chip_4')));
      await tester.tap(find.byKey(const ValueKey('guide_topic_chip_4')));
      await tester.pumpAndSettle();
      expect(find.text('Step 5 of 9'), findsOneWidget);
      expect(find.text('Alternative Routes & Safety Scores'), findsOneWidget);

      // Jump to Step 9 via All Topics bottom sheet
      await tester.tap(find.byKey(const ValueKey('guide_topics_menu_btn')));
      await tester.pumpAndSettle();
      expect(find.text('All Guide Topics'), findsOneWidget);

      final topic8Card = find.byKey(const ValueKey('guide_sheet_topic_8'));
      final sheetScrollable = find.descendant(
        of: find.byType(DraggableScrollableSheet),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        topic8Card,
        200,
        scrollable: sheetScrollable,
      );
      await tester.tap(topic8Card);
      await tester.pumpAndSettle();

      expect(find.text('Step 9 of 9'), findsOneWidget);
      expect(find.text('Emergency SOS Process'), findsOneWidget);
      expect(find.textContaining('press Send inside your SMS app'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);

      // Finish cleanly pops UserGuideScreen
      await tester.tap(find.byKey(const ValueKey('guide_next_btn')));
      await tester.pumpAndSettle();
      expect(popped, isTrue);
    },
  );

  testWidgets(
    'UserGuideScreen renders cleanly without overflow at 1.25x text scale on 360x640 viewport',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
            child: UserGuideScreen(initialTopicIndex: 4),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Alternative Routes & Safety Scores'), findsOneWidget);

      // Move to Step 6 and Step 9 as well
      await tester.tap(find.byKey(const ValueKey('guide_next_btn')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Community Hazard Reports'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('guide_topic_chip_8')));
      await tester.tap(find.byKey(const ValueKey('guide_topic_chip_8')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Emergency SOS Process'), findsOneWidget);
    },
  );
}
