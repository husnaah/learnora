import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:learnora/data/mock/lesson_data.dart';
import 'package:learnora/data/providers/learning_provider.dart';
import 'package:learnora/data/services/progress_service.dart';
import 'package:learnora/services/connectivity_service.dart';
import 'package:learnora/features/lessons/widgets/continue_learning_hero.dart';
import 'package:learnora/features/lessons/widgets/illustrated_topic_card.dart';
import 'package:learnora/features/lessons/widgets/recommended_lesson_tile.dart';
import 'package:learnora/main.dart';
import 'package:learnora/widgets/learnora_avatar.dart';
import 'package:learnora/widgets/learnora_logo.dart';
import 'package:learnora/widgets/learnora_thumbnail.dart';

Future<void> _pumpAppReady(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1850));
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pump(const Duration(milliseconds: 800));
}

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Video Home Dashboard renders cleanly without overflow on 360x800 and 412x915',
    (WidgetTester tester) async {
      for (final Size size in const <Size>[Size(360, 800), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressService.isLoggedInKey: true,
        });

        await tester.pumpWidget(LearnoraApp(key: ValueKey<Size>(size)));
        await _pumpAppReady(tester);

        expect(find.text('Welcome back, Maya'), findsOneWidget);
        expect(find.text('🔥 12d'), findsOneWidget);
        expect(find.byType(LearnoraAvatar), findsOneWidget);
        expect(find.byType(LearnoraThumbnail), findsWidgets);
        expect(find.byType(PageView), findsOneWidget);
        expect(
          find.text('0 of ${LessonData.lessons.length} videos watched • 0%'),
          findsWidgets,
        );
        expect(find.text('UI/UX DESIGN • EP 01'), findsOneWidget);
        expect(find.text('Explore Topics'), findsOneWidget);
        expect(find.text('Recommended Lessons'), findsOneWidget);
        expect(find.text('View track'), findsOneWidget);
        expect(find.text('Clear'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(RecommendedLessonTile),
            matching: find.text(LessonData.lessons.first.title),
          ),
          findsNothing,
        );

        // Swipe continuously right: 1 -> 2 -> 3 -> 1 -> 2
        await tester.drag(find.byType(PageView), const Offset(-260, 0));
        await _pumpTransition(tester);
        expect(find.text('DART PROGRAMMING • EP 01'), findsOneWidget);

        await tester.drag(find.byType(PageView), const Offset(-260, 0));
        await _pumpTransition(tester);
        expect(find.text('FLUTTER DEVELOPMENT • EP 01'), findsOneWidget);

        await tester.drag(find.byType(PageView), const Offset(-260, 0));
        await _pumpTransition(tester);
        expect(find.text('UI/UX DESIGN • EP 01'), findsOneWidget);

        await tester.drag(find.byType(PageView), const Offset(-260, 0));
        await _pumpTransition(tester);
        expect(find.text('DART PROGRAMMING • EP 01'), findsOneWidget);

        // Swipe continuously left: 2 -> 1 -> 3 -> 2 -> 1
        await tester.drag(find.byType(PageView), const Offset(260, 0));
        await _pumpTransition(tester);
        expect(find.text('UI/UX DESIGN • EP 01'), findsOneWidget);

        await tester.drag(find.byType(PageView), const Offset(260, 0));
        await _pumpTransition(tester);
        expect(find.text('FLUTTER DEVELOPMENT • EP 01'), findsOneWidget);

        await tester.drag(find.byType(PageView), const Offset(260, 0));
        await _pumpTransition(tester);
        expect(find.text('DART PROGRAMMING • EP 01'), findsOneWidget);

        await tester.drag(find.byType(PageView), const Offset(260, 0));
        await _pumpTransition(tester);
        expect(find.text('UI/UX DESIGN • EP 01'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Inline search bar expands smoothly with keyboard open on 360x800 & 412x915 and filters live',
    (WidgetTester tester) async {
      for (final Size size in const <Size>[Size(360, 800), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressService.isLoggedInKey: true,
        });

        await tester.pumpWidget(LearnoraApp(key: ValueKey<Size>(size)));
        await _pumpAppReady(tester);

        // Tap circular Search icon on Home Top Bar
        await tester.tap(find.byIcon(Icons.search_rounded).first);
        // Simulate soft keyboard opening
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        addTearDown(tester.view.resetViewInsets);
        await _pumpTransition(tester);

        expect(
          find.text('Search videos, topics, instructors...'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // Live filter by instructor name
        await tester.enterText(find.byType(TextField).first, 'Sarah Lin');
        await _pumpTransition(tester);
        expect(find.text('Matching Topics'), findsOneWidget);
        expect(find.text('Matching Videos (4)'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // No results empty state & Clear search button
        await tester.enterText(find.byType(TextField).first, 'xyznomatch');
        await _pumpTransition(tester);
        expect(find.text("No videos found for 'xyznomatch'"), findsOneWidget);

        await tester.tap(find.text('Clear search'));
        await _pumpTransition(tester);
        expect(find.text("No videos found for 'xyznomatch'"), findsNothing);

        // Collapse search bar via close button when empty
        await tester.tap(find.byIcon(Icons.close_rounded).first);
        tester.view.resetViewInsets();
        await _pumpTransition(tester);
        expect(find.text('Welcome back, Maya'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Notification bell opens dedicated NotificationsScreen with filters, swipe dismiss & mark all read',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        ProgressService.isLoggedInKey: true,
      });

      await tester.pumpWidget(const LearnoraApp());
      await _pumpAppReady(tester);

      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await _pumpTransition(tester);

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Unread (2)'), findsOneWidget);

      // Filter to Unread
      await tester.tap(find.text('Unread (2)'));
      await _pumpTransition(tester);
      expect(find.text('Earlier'), findsNothing);

      // Swipe to dismiss an unread notification
      await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Notification dismissed'), findsOneWidget);
      expect(find.text('Unread (1)'), findsOneWidget);

      // Mark remaining notification read
      await tester.tap(find.text('Mark all read'));
      await _pumpTransition(tester);
      expect(find.text('Unread (0)'), findsOneWidget);
      expect(find.text("You're all caught up!"), findsOneWidget);

      // Rapidly switch between All and Unread (0) and verify zero single-frame overlap
      await tester.tap(find.text('All'));
      await tester.pump();
      expect(find.text('Today'), findsOneWidget);
      expect(find.text("You're all caught up!"), findsNothing);

      await tester.tap(find.text('Unread (0)'));
      await tester.pump();
      expect(find.text("You're all caught up!"), findsOneWidget);
      expect(find.text('Today'), findsNothing);

      // Return to Home
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _pumpTransition(tester);
      expect(find.text('Welcome back, Maya'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Explore video grid filters by search and difficulty without overflow on 360x800',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        ProgressService.isLoggedInKey: true,
      });

      await tester.pumpWidget(const LearnoraApp());
      await _pumpAppReady(tester);

      // Tap topic card to open Explore filtered to Dart Programming
      final Finder topicCard = find.widgetWithText(
        IllustratedTopicCard,
        LessonData.categoryDart,
      );
      await tester.ensureVisible(topicCard);
      await tester.tap(topicCard);
      await _pumpTransition(tester);

      final int dartCount = LessonData.getByCategory(LessonData.categoryDart)
          .length;
      expect(find.text('Explore Lessons'), findsOneWidget);
      expect(find.text('$dartCount lessons'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField).last, 'Null Safety');
      await _pumpTransition(tester);
      expect(find.text('1 lesson'), findsOneWidget);
      expect(find.text('Sound Null Safety in Practice'), findsOneWidget);

      await tester.ensureVisible(find.text(LessonData.difficultyAdvanced));
      await tester.tap(find.text(LessonData.difficultyAdvanced));
      await _pumpTransition(tester);
      expect(find.text('No matching lessons'), findsOneWidget);

      await tester.ensureVisible(find.text('Clear Filters'));
      await tester.tap(find.text('Clear Filters'));
      await _pumpTransition(tester);
      expect(find.text('${LessonData.lessons.length} lessons'), findsOneWidget);
    },
  );

  testWidgets(
    'Video player auto-tracks YouTube-style progress, resumes saved time, completes at >=90%, and updates My Learning & Progress',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues(<String, Object>{
        ProgressService.isLoggedInKey: true,
      });

      await tester.pumpWidget(const LearnoraApp());
      await _pumpAppReady(tester);

      final String firstTitle = LessonData.lessons.first.title;
      await tester.tap(find.byType(ContinueLearningHero));
      await _pumpTransition(tester);

      // Manual Mark Video Watched button is removed
      expect(find.text('Mark Video Watched'), findsNothing);
      expect(find.text('1.0x'), findsOneWidget);
      expect(find.text('Course Playlist (4)'), findsOneWidget);
      expect(find.text('Overview & Resources'), findsOneWidget);

      await tester.tap(find.text('1.0x'));
      await _pumpTransition(tester);
      expect(find.text('1.25x'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('PLAYING'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await _pumpTransition(tester);

      // Leave and reopen -> verify saved timestamp resumes instead of 00:00
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _pumpTransition(tester);
      await tester.tap(find.byType(ContinueLearningHero));
      await _pumpTransition(tester);
      expect(find.textContaining('00:00 /'), findsNothing);

      // Bookmark video
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      await _pumpTransition(tester);

      // Scrub slider past 90% -> auto-completes with green check & streak toast
      final Rect sliderBox = tester.getRect(find.byType(Slider));
      final Offset dragEnd = Offset(sliderBox.right - 18, sliderBox.center.dy);
      await tester.dragFrom(
        sliderBox.centerLeft + const Offset(8, 0),
        dragEnd - (sliderBox.centerLeft + const Offset(8, 0)),
      );
      await _pumpTransition(tester);

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('🔥 Streak extended to 13 days!'), findsOneWidget);

      // Scrub to 100% -> shows Up Next 3s countdown & auto-advances
      await tester.tapAt(Offset(sliderBox.right - 2, sliderBox.center.dy));
      await _pumpTransition(tester);
      expect(
        find.textContaining('UP NEXT • Playing next episode in'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
      await _pumpTransition(tester);
      expect(find.text(LessonData.lessons[1].title), findsWidgets);

      // Pause auto-playing episode 2 and go back to Home
      await tester.tap(find.byIcon(Icons.pause_rounded));
      await _pumpTransition(tester);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _pumpTransition(tester);

      expect(find.text('🔥 13d'), findsOneWidget);
      expect(
        find.text('1 of ${LessonData.lessons.length} videos watched • 7%'),
        findsWidgets,
      );

      await tester.tap(find.text('My Learning'));
      await _pumpTransition(tester);
      expect(
        find.text('Watching (${LessonData.lessons.length - 1})'),
        findsOneWidget,
      );
      expect(find.text('Saved (1)'), findsOneWidget);
      expect(find.text('Resume Video'), findsOneWidget);

      await tester.tap(find.text('Saved (1)'));
      await _pumpTransition(tester);
      expect(find.text(firstTitle), findsOneWidget);

      await tester.tap(find.text('Progress'));
      await _pumpTransition(tester);
      expect(find.text('Videos Watched'), findsOneWidget);
      expect(find.text('1/${LessonData.lessons.length}'), findsOneWidget);
      expect(find.text('Watch Time'), findsOneWidget);
      expect(find.text('Daily Streak'), findsOneWidget);
      expect(find.text('13 Days'), findsOneWidget);
      expect(find.text('Topics Active'), findsOneWidget);
      expect(find.text('Weekly Watch Time'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Daily Streak dialog and EditProfileScreen work cleanly across 360x800 and 412x915',
    (WidgetTester tester) async {
      for (final Size size in const <Size>[Size(360, 800), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressService.isLoggedInKey: true,
        });

        await tester.pumpWidget(LearnoraApp(key: ValueKey<Size>(size)));
        await _pumpAppReady(tester);

        // 1. Open Daily Streak modal card from "🔥 12d" pill
        await tester.tap(find.text('🔥 12d'));
        await _pumpTransition(tester);
        expect(find.text('12 Day Streak'), findsOneWidget);
        expect(find.text("Today's Goal"), findsOneWidget);
        expect(find.text('Watch 1 video'), findsOneWidget);
        expect(find.text('1 video left'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded).last);
        await _pumpTransition(tester);

        // 2. Open EditProfileScreen from top-bar circular avatar
        await tester.tap(find.byType(LearnoraAvatar).first);
        await _pumpTransition(tester);
        expect(find.text('Edit Profile'), findsOneWidget);
        expect(find.text('Change profile photo'), findsOneWidget);

        // Open photo picker bottom sheet and choose preset #2
        await tester.tap(find.text('Change profile photo'));
        await _pumpTransition(tester);
        expect(find.text('Choose Photo or Preset'), findsOneWidget);
        expect(find.text('Choose from Gallery'), findsOneWidget);
        expect(find.text('Take a Photo'), findsOneWidget);
        expect(find.text('Quick Studio Avatars'), findsOneWidget);
        await tester.tap(find.byType(ClipOval).last);
        await _pumpTransition(tester);

        // Edit Full Name and Daily Goal -> 2 videos/day
        await tester.enterText(find.byType(TextFormField).first, 'Elena Vance');
        await tester.tap(find.text('2 videos/day'));
        await _pumpTransition(tester);

        // Save changes
        await tester.tap(find.text('Save'));
        await _pumpTransition(tester);
        expect(find.text('Profile updated'), findsOneWidget);
        expect(find.text('Welcome back, Elena'), findsOneWidget);

        // Confirm synced goal inside Daily Streak modal
        await tester.tap(find.text('🔥 12d'));
        await _pumpTransition(tester);
        expect(find.text('Watch 2 videos'), findsOneWidget);
        expect(find.text('2 videos left'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded).last);
        await _pumpTransition(tester);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'SplashScreen renders Learnora branding and routes logged-out users to LoginScreen, supports Sign In/Sign Up & Sign Out on 360x800 and 412x915',
    (WidgetTester tester) async {
      for (final Size size in const <Size>[Size(360, 800), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{});

        await tester.pumpWidget(LearnoraApp(key: ValueKey<Size>(size)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));

        // Custom Flutter SplashScreen is visible first
        expect(find.byType(LearnoraLogo), findsOneWidget);
        expect(find.text('Learnora'), findsOneWidget);
        expect(
          find.text('Your Personal Video Learning Companion'),
          findsOneWidget,
        );

        // Wait for 1.8s splash + 350ms fade transition to LoginScreen
        await tester.pump(const Duration(milliseconds: 1450));
        await _pumpTransition(tester);

        expect(find.byType(LearnoraLogo), findsOneWidget);
        expect(find.text('Welcome to Learnora'), findsOneWidget);
        expect(find.text('Continue Learning'), findsOneWidget);
        expect(find.text('Instant Demo'), findsNothing);
        expect(find.text('Google'), findsNothing);

        // Toggle Create Account mode & simulate keyboard open
        await tester.tap(find.text('Create Account'));
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        addTearDown(tester.view.resetViewInsets);
        await _pumpTransition(tester);
        expect(find.text('Full Name'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Switch back to Sign In and check Forgot password snackbar
        tester.view.resetViewInsets();
        await tester.tap(find.text('Sign In'));
        await _pumpTransition(tester);

        await tester.tap(find.text('Forgot password?'));
        await _pumpTransition(tester);
        expect(
          find.text('Password reset link sent to your email'),
          findsOneWidget,
        );

        // Sign in via primary CTA
        await tester.tap(find.text('Continue Learning'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        await _pumpTransition(tester);
        expect(find.text('Welcome back, Maya'), findsOneWidget);

        // Open EditProfileScreen and Sign Out -> returns cleanly to LoginScreen
        await tester.tap(find.byType(LearnoraAvatar).first);
        await _pumpTransition(tester);
        await tester.scrollUntilVisible(
          find.text('Sign Out'),
          120,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('Sign Out'));
        await _pumpTransition(tester);
        expect(find.byType(LearnoraLogo), findsOneWidget);
        expect(find.text('Welcome to Learnora'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Offline mode shows Network offline banner and No internet connection screen with Refresh recovery across 360x800 and 412x915',
    (WidgetTester tester) async {
      for (final Size size in const <Size>[Size(360, 800), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{
          ProgressService.isLoggedInKey: true,
        });

        bool simulatedReachable = true;
        final ConnectivityService connectivity = ConnectivityService(
          initialOnline: true,
          enablePlatformPlugin: false,
          reachabilityCheck: () async => simulatedReachable,
        );
        addTearDown(connectivity.dispose);

        await tester.pumpWidget(
          LearnoraApp(
            key: ValueKey<String>('offline_test_$size'),
            connectivityService: connectivity,
          ),
        );
        await _pumpAppReady(tester);

        // Online: renders real photography thumbnails & Home Dashboard
        expect(find.text('Welcome back, Maya'), findsOneWidget);
        expect(find.byType(LearnoraThumbnail), findsWidgets);

        // Simulate Wi-Fi / mobile data drop
        simulatedReachable = false;
        connectivity.setOnline(false);
        await _pumpTransition(tester);

        expect(find.text('Network offline.'), findsOneWidget);
        expect(find.text('No internet connection'), findsWidgets);
        expect(
          find.text('Check your connection, then refresh the page.'),
          findsWidgets,
        );
        // Top bar and bottom navigation bar remain visible
        expect(find.text('Welcome back, Maya'), findsOneWidget);
        expect(find.text('Explore'), findsOneWidget);
        expect(find.text('My Learning'), findsOneWidget);
        expect(find.text('Progress'), findsOneWidget);

        // Tap Refresh while still offline -> feedback snackbar
        await tester.tap(find.text('Refresh').hitTestable().first);
        await _pumpTransition(tester);
        expect(
          find.text('Still offline — check Wi-Fi or mobile data'),
          findsOneWidget,
        );

        // Switch to Explore tab while offline -> keeps Explore header intact
        await tester.tap(find.text('Explore'));
        await _pumpTransition(tester);
        expect(find.text('Explore Lessons'), findsOneWidget);

        // Switch back Home, open Notifications while offline
        await tester.tap(find.text('Home'));
        await _pumpTransition(tester);
        await tester.tap(find.byIcon(Icons.notifications_none_rounded));
        await _pumpTransition(tester);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('No internet connection'), findsWidgets);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await _pumpTransition(tester);
        expect(tester.takeException(), isNull);

        // Restore connection and tap Refresh
        simulatedReachable = true;
        await tester.tap(find.text('Refresh').hitTestable().first);
        await _pumpTransition(tester);

        expect(find.text('No internet connection'), findsNothing);
        expect(find.text('Welcome back, Maya'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Guest Demo Mode opens directly from LoginScreen with sample progress, supports interactive video completion, and exits cleanly on 360x800 and 412x915',
    (WidgetTester tester) async {
      for (final Size size in const <Size>[Size(360, 800), Size(412, 915)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues(<String, Object>{});

        await tester.pumpWidget(LearnoraApp(key: ValueKey<String>('guest_$size')));
        await _pumpAppReady(tester);

        expect(find.text('Welcome to Learnora'), findsOneWidget);
        expect(find.text('Continue as Guest'), findsOneWidget);
        expect(find.text('Demo'), findsOneWidget);

        // Clear email and password fields to verify guest access requires no credentials
        await tester.enterText(find.byType(TextFormField).at(0), '');
        await tester.enterText(find.byType(TextFormField).at(1), '');
        await _pumpTransition(tester);

        await tester.ensureVisible(find.text('Continue as Guest'));
        await tester.tap(find.text('Continue as Guest'));
        await _pumpTransition(tester);

        // Home Dashboard renders Guest Demo Mode with seeded sample learning data
        expect(find.text('Welcome back, Guest'), findsOneWidget);
        expect(find.text('🔥 5d'), findsOneWidget);
        expect(find.text('Guest Demo Mode'), findsOneWidget);
        expect(find.text('Exit Guest'), findsOneWidget);
        expect(
          find.text('3 of ${LessonData.lessons.length} videos watched • 20%'),
          findsWidgets,
        );
        expect(find.text('UI/UX DESIGN • EP 03'), findsOneWidget);

        // My Learning reflects guest Watching (12) and Saved (2)
        await tester.tap(find.text('My Learning'));
        await _pumpTransition(tester);
        expect(
          find.text('Watching (${LessonData.lessons.length - 3})'),
          findsOneWidget,
        );
        expect(find.text('Saved (2)'), findsOneWidget);

        // Progress Dashboard reflects guest sample activity
        await tester.tap(find.text('Progress'));
        await _pumpTransition(tester);
        expect(find.text('3/${LessonData.lessons.length}'), findsOneWidget);
        expect(find.text('39m'), findsOneWidget);
        expect(find.text('5 Days'), findsOneWidget);
        expect(find.text('3/4'), findsOneWidget);

        // Return Home and complete partially watched hero video (uiux-03 at 78%)
        await tester.tap(find.text('Home'));
        await _pumpTransition(tester);
        await tester.tap(find.byType(ContinueLearningHero));
        await _pumpTransition(tester);

        // Resumes saved timestamp (~08:06 / 10:24) instead of 00:00
        expect(find.text('08:06 / 10:24'), findsOneWidget);

        final Rect sliderBox = tester.getRect(find.byType(Slider));
        final Offset dragEnd = Offset(sliderBox.right - 16, sliderBox.center.dy);
        await tester.dragFrom(
          sliderBox.centerLeft + const Offset(8, 0),
          dragEnd - (sliderBox.centerLeft + const Offset(8, 0)),
        );
        await _pumpTransition(tester);
        expect(find.text('🔥 Streak extended to 6 days!'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await _pumpTransition(tester);
        expect(find.text('🔥 6d'), findsOneWidget);
        expect(
          find.text('4 of ${LessonData.lessons.length} videos watched • 27%'),
          findsWidgets,
        );

        // EditProfileScreen displays Guest Demo Session and Exit Guest Mode
        await tester.tap(find.byType(LearnoraAvatar).first);
        await _pumpTransition(tester);
        expect(find.text('Guest Demo Session'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Exit Guest Mode'),
          120,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Exit Guest Mode'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await _pumpTransition(tester);

        // One-tap Exit Guest on Home returns cleanly to LoginScreen
        await tester.tap(find.text('Exit Guest'));
        await _pumpTransition(tester);
        expect(find.text('Welcome to Learnora'), findsOneWidget);
        expect(find.text('Continue as Guest'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  test(
    'Guest Demo Mode persists locally and keeps registered-user data isolated',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        ProgressService.completedLessonsKey: <String>['fund-03'],
        ProgressService.savedLessonsKey: <String>['dart-04'],
      });

      const ProgressService service = ProgressService();
      final LearningProvider provider = LearningProvider(
        progressService: service,
      );

      // 1. Registered user starts with 1 completed lesson & 1 saved lesson
      await provider.signIn(email: 'maya.lin@learnora.app');
      expect(provider.isGuestMode, isFalse);
      expect(provider.completedLessonIds, <String>{'fund-03'});
      expect(provider.savedLessonIds, <String>{'dart-04'});
      expect(provider.userProfile.fullName, 'Maya Lin');

      // 2. Sign out and enter Guest Demo Mode
      await provider.signOut();
      final bool guestOk = await provider.signInAsGuest();
      expect(guestOk, isTrue);
      expect(provider.isGuestMode, isTrue);
      expect(provider.userProfile.fullName, 'Guest Reviewer');
      expect(provider.completedLessonsCount, 3);
      expect(provider.currentStreakDays, 5);

      // 3. Interact in Guest Mode and verify guest changes persist across reload
      await provider.markLessonCompleted('flutter-02');
      await provider.toggleLessonSaved('dart-03');
      expect(provider.completedLessonsCount, 4);
      expect(provider.currentStreakDays, 6);

      final LearningProvider reloadedGuestProvider = LearningProvider(
        progressService: service,
      );
      await reloadedGuestProvider.loadProgress();
      expect(reloadedGuestProvider.isLoggedIn, isTrue);
      expect(reloadedGuestProvider.isGuestMode, isTrue);
      expect(reloadedGuestProvider.completedLessonsCount, 4);
      expect(reloadedGuestProvider.isLessonCompleted('flutter-02'), isTrue);
      expect(reloadedGuestProvider.isLessonSaved('dart-03'), isTrue);
      expect(reloadedGuestProvider.isLessonCompleted('fund-03'), isFalse);

      // 4. Exit Guest Mode and sign back in as registered user -> user data intact
      await reloadedGuestProvider.signOut();
      await reloadedGuestProvider.signIn(email: 'maya.lin@learnora.app');
      expect(reloadedGuestProvider.isGuestMode, isFalse);
      expect(reloadedGuestProvider.userProfile.fullName, 'Maya Lin');
      expect(reloadedGuestProvider.completedLessonIds, <String>{'fund-03'});
      expect(reloadedGuestProvider.savedLessonIds, <String>{'dart-04'});
      expect(reloadedGuestProvider.currentStreakDays, 12);

      provider.dispose();
      reloadedGuestProvider.dispose();
    },
  );
}
