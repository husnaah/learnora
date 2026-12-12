# Learnora – Personal Learning Companion

Learnora is a Flutter mobile learning companion designed around **Tactile Editorial Minimalism** (`#F7F8FC` canvas, crisp `#FFFFFF` cards, hairline borders, and royal-blue/indigo accents). It provides a curated 15-video curriculum across four tracks (**UI/UX Design**, **Dart Programming**, **Flutter Development**, and **Software Fundamentals**) with interactive video playback simulation, local progress persistence, daily learning streaks, profile customization, and responsive layouts verified on `360x800` and `412x915` viewports.

---

## Project Overview

Learnora organizes self-paced technical and design education into structured video tracks with episode playlists, key takeaways, bookmarks, and daily study goals. All curriculum data is bundled locally via `LessonData`, and all user state—watched videos, playback timestamps, saved bookmarks, profile details, daily streaks, and local sign-in state—is persisted on-device using `SharedPreferences` without requiring an external backend.

---

## Key Implemented Features

- **Animated Splash & Local Sign-In Flow**
  - `SplashScreen` animates the custom-painted `LearnoraLogoMark`, wordmark, tagline, and progress bar while reading persisted session and learning state, then fades into either `MainShell` (if signed in) or `LoginScreen`.
  - `LoginScreen` offers a compact single-screen **Sign In / Create Account** toggle, pre-filled demo credentials, password visibility toggle, `"Forgot password?"` confirmation snackbar, and loading state before entering the app.
- **Home Dashboard (`HomeScreen`)**
  - **Compact Top Bar (`LearnoraTopBar`)**: Interactive profile avatar (opens `EditProfileScreen`), tappable daily streak pill (`🔥 12d`), inline expandable right-to-left top search bar filtering videos and topics live, and a notification bell with a live unread indicator routing to `NotificationsScreen`.
  - **Endless Circular "Continue Watching" Carousel (`ContinueLearningHero`)**: 3-card `PageView.builder` carousel with multi-stop gradients, glass light blooms, scale interpolation (`0.96` side cards), 5-second touch-pausing auto-orbit, and synced animated indicator dots.
  - **Explore Topics & Recommended Lessons**: Category filter pills, landscape topic cards with completion progress bars, and recommended horizontal video cards with duration badges, ratings, and bookmark toggles.
- **Interactive Video Course Player (`LessonDetailScreen`)**
  - Pinned 16:9 video stage with simulated playback timer, play/pause, `±10s` skip controls, `1.0x / 1.25x / 1.5x` speed cycling, and a scrubbable seekbar.
  - Automatically marks a video watched when progress reaches `>= 90%` (or via manual toggle) and switches between **Course Playlist** and **Overview & Resources** (lesson notes + key takeaways).
- **Explore (`ExploreScreen`)**
  - Live search across titles, descriptions, categories, and instructors, combined with category chips (`All` + `LessonData.categories`), difficulty filters (`All`, `Beginner`, `Intermediate`, `Advanced`), and a 2-column video card grid.
- **My Learning (`MyLearningScreen`)**
  - Synchronized segmented toggle between **Watching** (prioritizing partially watched videos) and **Saved** (bookmarked videos), plus a quick-resume featured card.
- **Progress Dashboard (`ProgressScreen`) & Daily Streak System**
  - 2x2 Bento metrics (**Videos Watched**, **Watch Time**, **Daily Streak**, **Topics Active**), interactive 7-day **Weekly Watch Time** bar chart (`Mon–Sun`), and per-topic progress bars.
  - Automatic daily streak calculation seeded at 12 days (`StreakState`), updating when daily video goals (`1–3 videos/day`) are met, displaying celebratory streak extension toasts (`🔥 Streak extended to N days!`), and opening a compact `DailyStreakDialog` modal with Mon–Sun checkmarks.
- **Notifications (`NotificationsScreen`)**
  - Grouped `"Today"` and `"Earlier"` cards, `All` / `Unread (N)` filtering, `"Mark all read"`, rounded `Dismissible` swipe-to-dismiss, empty caught-up state, and tap-to-open linked video lessons.
- **Edit Profile (`EditProfileScreen`)**
  - Live updates for **Full Name**, **Headline / Role**, **Email Address**, and **Daily Learning Goal** (`1–3 videos/day`), plus profile picture selection via `image_picker` (Device Gallery / Camera) or 5 instant studio avatar presets, and a **Sign Out** action.

---

## Technologies & Packages Used

| Technology / Package | Version / Source | Role in Project |
| --- | --- | --- |
| **Flutter & Dart** | Dart SDK `^3.13.5` | Cross-platform UI framework, Material 3, `CustomPainter`, animations |
| **ChangeNotifier & InheritedNotifier** | Flutter SDK (`LearningProvider` + `LearningScope`) | Reactive state management without external state packages |
| **`shared_preferences`** | `^2.5.6` | On-device key-value persistence for progress, streaks, profile, and session |
| **`google_fonts`** | `^9.0.0` | `Plus Jakarta Sans` headings and `Inter` body/metadata typography |
| **`image_picker`** | `^1.2.4` | Selecting profile photos from device gallery or camera |
| **`cupertino_icons`** | `^1.0.8` | Cupertino icon set and `CupertinoPageRoute` transitions |
| **`flutter_lints`** | `^6.0.0` | Static analysis lint rules (`analysis_options.yaml`) |

---

## Project Architecture & Folder Structure

Learnora uses a layered, beginner-friendly architecture separating design tokens, immutable models/services, state coordination, reusable UI components, and screens:

```text
lib/
├── main.dart                                   # App root: LearningScope + MaterialApp -> SplashScreen
├── core/
│   ├── constants/
│   │   ├── app_colors.dart                     # Centralized color palette (#F7F8FC, #2563EB, #0F172A, etc.)
│   │   └── app_constants.dart                  # Spacing, radii, shadows, animation durations/curves
│   └── theme/
│       └── app_theme.dart                      # Material 3 ThemeData, typography scale, input/button styles
├── data/
│   ├── mock/
│   │   └── lesson_data.dart                    # 15 curated video lessons across 4 categories + cover URLs
│   ├── models/
│   │   ├── lesson_model.dart                   # Immutable Lesson model (JSON serialization & MM:SS formatting)
│   │   ├── notification_model.dart             # Immutable NotificationModel for NotificationsScreen
│   │   ├── streak_state.dart                   # Immutable StreakState & calendar-day normalization logic
│   │   └── user_profile.dart                   # Immutable UserProfile & 5 studio avatar presets
│   ├── providers/
│   │   ├── learning_provider.dart              # Central ChangeNotifier connecting LessonData & ProgressService
│   │   └── learning_scope.dart                 # InheritedNotifier wrapper exposing LearningProvider cleanly
│   └── services/
│       └── progress_service.dart               # Async SharedPreferences persistence layer
├── features/
│   └── lessons/
│       └── widgets/
│           ├── bouncy_tap.dart                 # Tactile 0.97 scale press wrapper with light haptic feedback
│           ├── category_card.dart              # Category summary card widget
│           ├── category_pill_bar.dart          # Horizontal stadium category pill selector
│           ├── continue_learning_card.dart     # Legacy compact continue-learning card widget
│           ├── continue_learning_hero.dart     # Endless circular 3-card hero carousel & dot indicators
│           ├── daily_streak_dialog.dart        # Interactive Daily Streak modal card (Mon–Sun tracker)
│           ├── empty_state_card.dart           # Reusable empty-state card with optional action
│           ├── illustrated_topic_card.dart     # Topic card with 16:9 cover, favorite toggle, & progress
│           ├── learnora_logo_mark.dart         # CustomPainter book/play-prism mark & ambient background
│           ├── learnora_top_bar.dart           # Top bar with avatar, streak pill, inline search, & bell
│           ├── lesson_card.dart                # Standard reusable lesson card
│           ├── lesson_icon.dart                # Topic icon badge helper
│           ├── lesson_metadata_pill.dart       # Compact category/duration/difficulty badge
│           ├── overall_progress_card.dart      # Compact overall completion summary card
│           ├── profile_avatar.dart             # Local file / network URL / monogram circular avatar
│           ├── recommended_lesson_tile.dart    # Horizontal video lesson card with thumbnail & bookmark
│           └── video_thumbnail_cover.dart      # 16:9 thumbnail cover with play overlay, badge, & bar
└── screens/
    ├── splash_screen.dart                      # Animated entry route checking saved login state
    ├── login_screen.dart                       # Single-screen Sign In / Create Account flow
    ├── main_shell.dart                         # 4-tab IndexedStack shell + floating bottom navigation bar
    ├── home_screen.dart                        # Home Dashboard + live inline search results
    ├── explore_screen.dart                     # Course catalog search, filters, and 2-column video grid
    ├── my_learning_screen.dart                 # Watching queue & Saved bookmarks
    ├── progress_screen.dart                    # Bento metrics, Mon–Sun watch chart, & topic progress
    ├── lesson_detail_screen.dart               # Interactive video player, playlist, & overview/takeaways
    ├── notifications_screen.dart               # Filtered, grouped notifications with swipe-to-dismiss
    └── edit_profile_screen.dart                # Profile editor, DP picker, daily goal, & Sign Out

test/
└── widget_test.dart                            # End-to-end widget tests across 360x800 & 412x915 viewports
```

---

## Installation & Running the App

### Prerequisites
- Flutter SDK installed and configured (`flutter doctor`)
- Dart SDK `^3.13.5`
- An Android emulator, iOS simulator, or physical device

### Steps

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the application:**
   ```bash
   flutter run
   ```

> **Note:** `LoginScreen` validates email format (`@` and `.`) and minimum password length (`>= 4`), and pre-fills demo credentials (`maya.lin@learnora.app` / `learnora123`) so reviewers can immediately sign in and test all flows offline or online.

---

## How Local Progress Persistence Works

Local persistence is handled cleanly without external state or database packages via two classes:

1. **`ProgressService` (`lib/data/services/progress_service.dart`)**
   - Wraps `SharedPreferences` with six consistent storage keys:
     - `learnora_completed_lesson_ids`: Deduplicated `List<String>` of watched video IDs.
     - `learnora_watched_seconds_map`: JSON-encoded `Map<String, int>` storing playback progress in seconds per lesson.
     - `learnora_saved_lesson_ids`: Deduplicated `List<String>` of bookmarked video IDs.
     - `learnora_user_profile`: JSON-encoded `UserProfile` (`fullName`, `bio`, `email`, `dailyGoalVideos`, `avatarUrl`, `avatarFilePath`).
     - `learnora_streak_state`: JSON-encoded `StreakState` (`currentStreakDays`, `lastWatchedDate`, `todayGoalCompleted`, `videosWatchedToday`, `activityDate`, `weeklyActiveDays`).
     - `learnora_is_logged_in`: `bool` tracking whether the user currently has an active local session.

2. **`LearningProvider` & `LearningScope` (`lib/data/providers/`)**
   - `LearningProvider` (`ChangeNotifier`) loads persisted state on startup (`loadProgress()`), derives live metrics (`completedLessonsCount`, `completionProgress`, `totalWatchSeconds`, `activeTopicsCount`, `pendingLessons`, `savedLessons`), auto-completes videos at `>= 90%` progress, evaluates consecutive-day streak logic against `DateTime.now()`, and persists every mutation back through `ProgressService` before notifying listeners.
   - `LearningScope` (`InheritedNotifier<LearningProvider>`) sits above `MaterialApp` in `lib/main.dart`, preserving state across all four bottom navigation tabs (`MainShell`) and pushed detail/profile/notification routes.

---

## Running Static Analysis & Tests

Run Flutter's static analyzer to check for lint warnings or compile errors:

```bash
flutter analyze
```

Run the widget test suite (`test/widget_test.dart`):

```bash
flutter test
```

The test suite verifies:
- `HomeScreen` layout and endless circular carousel swiping across `360x800` and `412x915` viewports without overflow.
- Inline expandable search with simulated keyboard `viewInsets`.
- `NotificationsScreen` filtering (`All` / `Unread`), single-frame toggle stability, swipe-to-dismiss, and mark-all-read.
- `ExploreScreen` category, search, and difficulty filtering.
- `LessonDetailScreen` playback controls, speed toggle, bookmarking, watch completion, streak extension (`12d` → `13d`), and live synchronization with `MyLearningScreen` and `ProgressScreen`.
- `DailyStreakDialog` and `EditProfileScreen` photo preset selection, name/daily-goal updates, and `SplashScreen` → `LoginScreen` → `Sign Out` navigation.

---

## Screenshots

> _Placeholder section — replace the placeholders below with actual device/emulator captures before final submission._

| Screen | Preview Placeholder |
| --- | --- |
| **Splash & Login** | `![Splash & Login Placeholder](docs/screenshots/splash_login.png)` |
| **Home Dashboard** | `![Home Dashboard Placeholder](docs/screenshots/home_dashboard.png)` |
| **Video Player & Playlist** | `![Video Player Placeholder](docs/screenshots/video_player.png)` |
| **Explore & My Learning** | `![Explore & My Learning Placeholder](docs/screenshots/explore_my_learning.png)` |
| **Progress & Daily Streak** | `![Progress & Daily Streak Placeholder](docs/screenshots/progress_streak.png)` |
| **Notifications & Edit Profile** | `![Notifications & Edit Profile Placeholder](docs/screenshots/notifications_edit_profile.png)` |
