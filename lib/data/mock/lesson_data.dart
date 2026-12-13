import '../models/lesson_model.dart';

/// Organized repository of initial sample video lessons for Learnora.
///
/// All lessons use stable string identifiers so watch progress and bookmarks
/// persisted via `ProgressService` remain valid across app updates.
abstract final class LessonData {
  // ---------------------------------------------------------------------------
  // Official Categories
  // ---------------------------------------------------------------------------

  static const String categoryUiUx = 'UI/UX Design';
  static const String categoryDart = 'Dart Programming';
  static const String categoryFlutter = 'Flutter Development';
  static const String categoryFundamentals = 'Software Fundamentals';

  /// Ordered list of available learning tracks.
  static const List<String> categories = <String>[
    categoryUiUx,
    categoryDart,
    categoryFlutter,
    categoryFundamentals,
  ];

  // ---------------------------------------------------------------------------
  // Curated Real Photography Assets (Unsplash)
  // ---------------------------------------------------------------------------

  /// Learner profile portrait URL for the Home top bar.
  static const String userAvatarUrl =
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=240&q=80';

  /// Returns a wide 16:9 landscape studio/workspace cover photo URL for [category].
  static String topicCoverUrlForCategory(String category) {
    switch (category) {
      case categoryUiUx:
        return 'https://images.unsplash.com/photo-1586717791821-3f44a563fa4c?auto=format&fit=crop&w=960&h=540&q=80';
      case categoryDart:
        return 'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=960&h=540&q=80';
      case categoryFlutter:
        return 'https://images.unsplash.com/photo-1551650975-87deedd944c3?auto=format&fit=crop&w=960&h=540&q=80';
      case categoryFundamentals:
        return 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=960&h=540&q=80';
      default:
        return 'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=960&h=540&q=80';
    }
  }

  /// Returns a realistic tutor portrait URL for [instructorName].
  static String instructorAvatarUrlFor(String instructorName) {
    switch (instructorName.trim()) {
      case 'Sarah Lin':
        return 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=240&q=80';
      case 'Alex Rivera':
        return 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=240&q=80';
      case 'Elena Rostova':
        return 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=240&q=80';
      case 'David Kim':
        return 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=240&q=80';
      default:
        return 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=240&q=80';
    }
  }

  // ---------------------------------------------------------------------------
  // Difficulty Labels
  // ---------------------------------------------------------------------------

  static const String difficultyBeginner = 'Beginner';
  static const String difficultyIntermediate = 'Intermediate';
  static const String difficultyAdvanced = 'Advanced';

  // ---------------------------------------------------------------------------
  // Sample Video Curriculum (15 Video Lessons)
  // ---------------------------------------------------------------------------

  /// Complete list of 15 curated video lessons across all four categories.
  static const List<Lesson> lessons = <Lesson>[
    // -------------------------------------------------------------------------
    // UI/UX Design (4 videos) — Sarah Lin
    // -------------------------------------------------------------------------
    Lesson(
      id: 'uiux-01',
      title: 'Visual Hierarchy & Scannable Layouts',
      description:
          'Guide attention naturally using scale, whitespace, and spatial grouping.',
      category: categoryUiUx,
      durationMinutes: 7,
      videoDurationSeconds: 435, // 07:15
      difficulty: difficultyBeginner,
      iconCodePoint: 0xf49a, // Icons.view_quilt_outlined
      instructorName: 'Sarah Lin',
      instructorRole: 'Principal Product Designer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFFFF8A65, 0xFFFFB74D],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Users rarely read every word on a screen before deciding what matters. Instead, they scan for anchors—headings, primary actions, and clear visual groupings—to orient themselves in milliseconds.

Strong visual hierarchy relies on intentional contrast across three levers: size, weight, and spacing. When two elements carry different levels of importance, their typography and surrounding breathing room should reflect that difference clearly rather than subtly.

Whitespace is not empty wasted area; it is structural glue. Generous margins between sections tell the eye where one thought ends and another begins, reducing cognitive load without adding extra lines or heavy borders.''',
      keyTakeaways: <String>[
        'Establish clear distinction between primary headings, body text, and metadata.',
        'Use generous section spacing to group related elements without visual clutter.',
        'Limit each screen to one unmistakable primary focal point.',
      ],
    ),
    Lesson(
      id: 'uiux-02',
      title: 'Color Systems & Contrast Accessibility',
      description:
          'Build restrained semantic palettes that remain legible and calm across screens.',
      category: categoryUiUx,
      durationMinutes: 9,
      videoDurationSeconds: 560, // 09:20
      difficulty: difficultyBeginner,
      iconCodePoint: 0xf24f, // Icons.palette_outlined
      instructorName: 'Sarah Lin',
      instructorRole: 'Principal Product Designer',
      rating: 4.8,
      thumbnailGradientColors: <int>[0xFFFF7043, 0xFFFFCA28],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1586717791821-3f44a563fa4c?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
A disciplined color palette assigns every color a specific job. Rather than picking shades ad hoc for each widget, design systems separate neutral surfaces, ink colors for text, and a restrained brand accent reserved for interactive focus.

Contrast directly determines readability. Body copy and metadata should maintain comfortable contrast against their card or canvas background so learners can read comfortably in bright daylight or dim rooms.

Semantic tokens—such as success green for completed states or subtle tinted surfaces for active badges—communicate status immediately without forcing users to decode long labels.''',
      keyTakeaways: <String>[
        'Reserve primary brand accents for key actions, active states, and progress cues.',
        'Pair neutral surfaces with high-contrast text inks to keep reading effortless.',
        'Name colors by semantic role rather than raw appearance for long-term consistency.',
      ],
    ),
    Lesson(
      id: 'uiux-03',
      title: 'Editorial Typography & Reading Rhythm',
      description:
          'Pair expressive display headings with crisp body fonts for sustained reading comfort.',
      category: categoryUiUx,
      durationMinutes: 10,
      videoDurationSeconds: 624, // 10:24
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xf021e, // Icons.text_fields_rounded
      instructorName: 'Sarah Lin',
      instructorRole: 'Principal Product Designer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFFFB7185, 0xFFF59E0B],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1531403009284-440f080d1e12?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
In a learning companion app, typography carries the product experience. Pairing a geometric display family for headings with a highly legible sans-serif for long-form copy creates an editorial feel that respects the reader.

Line height and letter spacing matter just as much as font size. Tighter tracking gives large headings structure and polish, while a relaxed line height around 1.45 to 1.5 prevents lines of body text from blurring together on mobile screens.

Keep line lengths comfortable and break dense explanations into short, purposeful paragraphs so progress through an article feels rewarding rather than tiring.''',
      keyTakeaways: <String>[
        'Pair a distinct heading typeface with a neutral, high-legibility body font.',
        'Use relaxed line height (1.45–1.5) for multi-line educational content.',
        'Differentiate metadata using medium weight and muted ink instead of tiny fonts.',
      ],
    ),
    Lesson(
      id: 'uiux-04',
      title: 'Micro-Interactions & Tactile Feedback',
      description:
          'Use subtle motion and responsive surfaces to make digital interfaces feel grounded.',
      category: categoryUiUx,
      durationMinutes: 12,
      videoDurationSeconds: 745, // 12:25
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xf453, // Icons.touch_app_outlined
      instructorName: 'Sarah Lin',
      instructorRole: 'Principal Product Designer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFFF43F5E, 0xFFFB923C],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Great interfaces feel responsive without drawing attention to their animations. Subtle transitions—like a gentle scale press on a card or a smooth animated progress fill—confirm user intent and clarify how views relate spatially.

Motion should stay fast and purposeful. Durations between 180ms and 300ms paired with smooth deceleration curves such as easeOutCubic feel natural and never block a learner who wants to move quickly.

Avoid decorative loops or bouncing widgets in study tools. Calm, predictable motion supports focus and reinforces a sense of craftsmanship.''',
      keyTakeaways: <String>[
        'Keep interactive transitions brisk (180–300ms) with smooth deceleration curves.',
        'Use motion to communicate state changes, such as lesson completion or navigation.',
        'Prioritize calm, tactile responsiveness over flashy decorative animations.',
      ],
    ),

    // -------------------------------------------------------------------------
    // Dart Programming (4 videos) — Marcus Vance
    // -------------------------------------------------------------------------
    Lesson(
      id: 'dart-01',
      title: 'Sound Null Safety in Practice',
      description:
          'Eliminate null-reference crashes at compile time using nullable types and safe defaults.',
      category: categoryDart,
      durationMinutes: 8,
      videoDurationSeconds: 500, // 08:20
      difficulty: difficultyBeginner,
      iconCodePoint: 0xf653, // Icons.code_rounded
      instructorName: 'Marcus Vance',
      instructorRole: 'Staff Dart Engineer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF06B6D4, 0xFF2563EB],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Dart's sound null safety distinguishes values that can never be null from values that might be absent. A variable typed as String is guaranteed to hold a String, whereas String? explicitly signals that null is possible.

When reading external data such as JSON maps or local storage entries, values can be missing or unexpectedly typed. Combining safe casts (`as String?`) with null-coalescing defaults (`?? ''`) keeps parsing resilient without clutter.

Avoid overusing the bang operator (`!`) unless you have an airtight invariant. Expressing fallback behavior explicitly makes bugs easier to spot and code far safer to refactor.''',
      keyTakeaways: <String>[
        'Use non-nullable types by default and mark optional values explicitly with `?`.',
        'Handle nullable external inputs cleanly with `??` fallback values.',
        'Treat the `!` operator as a last resort rather than a shortcut.',
      ],
    ),
    Lesson(
      id: 'dart-02',
      title: 'Immutability, Final Fields & Const Constructors',
      description:
          'Design predictable data models that prevent accidental mutation and improve performance.',
      category: categoryDart,
      durationMinutes: 10,
      videoDurationSeconds: 615, // 10:15
      difficulty: difficultyBeginner,
      iconCodePoint: 0xf02ff, // Icons.data_object_rounded
      instructorName: 'Marcus Vance',
      instructorRole: 'Staff Dart Engineer',
      rating: 4.8,
      thumbnailGradientColors: <int>[0xFF0EA5E9, 0xFF1D4ED8],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Immutable objects cannot change after they are created. In Dart, marking every field on a model class as `final` guarantees that data passed into a screen or service stays consistent for its entire lifetime.

When a class only holds `final` fields, you can give it a `const` constructor. Compile-time constants can be canonicalized by the Dart VM and reused across Flutter rebuilds with minimal allocation overhead.

To update an immutable model, return a fresh instance via a `copyWith` helper instead of mutating properties in place. This pattern makes state changes easy to trace and test.''',
      keyTakeaways: <String>[
        'Mark model properties `final` and annotate immutable classes with `@immutable`.',
        'Use `const` constructors whenever object data is known at compile time.',
        'Wrap collections with `List.unmodifiable` when exposing immutable lists from parsers.',
      ],
    ),
    Lesson(
      id: 'dart-03',
      title: 'Async/Await, Futures & Error Handling',
      description:
          'Coordinate disk reads and network calls cleanly without blocking the UI thread.',
      category: categoryDart,
      durationMinutes: 14,
      videoDurationSeconds: 850, // 14:10
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xf5ca, // Icons.bolt_rounded
      instructorName: 'Marcus Vance',
      instructorRole: 'Staff Dart Engineer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF0284C7, 0xFF4338CA],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Operations like reading SharedPreferences, querying a database, or fetching remote APIs take time. In Dart, these operations return a `Future<T>`, representing a value or error that will become available later.

Marking a function `async` lets you `await` Futures sequentially in a readable, top-to-bottom style without nesting callbacks. While waiting, Flutter keeps the UI thread free to animate smoothly and respond to taps.

Always consider failure paths in asynchronous code. Wrapping external I/O in `try/catch` blocks or returning safe fallbacks ensures temporary glitches never leave the user stuck on an unresponsive screen.''',
      keyTakeaways: <String>[
        'A `Future<T>` represents an asynchronous result that resolves in the future.',
        'Use `async` and `await` to write asynchronous logic cleanly without blocking frames.',
        'Handle null results and exceptions gracefully at service boundaries.',
      ],
    ),
    Lesson(
      id: 'dart-04',
      title: 'Pattern Matching & Sealed Classes in Dart 3',
      description:
          'Model finite states exhaustively so the compiler verifies every branch for you.',
      category: categoryDart,
      durationMinutes: 16,
      videoDurationSeconds: 975, // 16:15
      difficulty: difficultyAdvanced,
      iconCodePoint: 0xee36, // Icons.account_tree_outlined
      instructorName: 'Marcus Vance',
      instructorRole: 'Staff Dart Engineer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF0891B2, 0xFF312E81],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Dart 3 introduced sealed classes and switch expressions, making state modeling concise and type-safe. A sealed class restricts which subclasses can extend it to the same library, allowing the compiler to know every possible subtype.

When you switch over a sealed hierarchy, Dart checks exhaustiveness automatically. If you add a new state later—such as an offline or empty state—the analyzer flags every switch expression that needs updating.

Combined with object destructuring and records, pattern matching reduces boilerplate conditionals and expresses intent directly in the type system.''',
      keyTakeaways: <String>[
        'Use `sealed` classes to represent closed sets of states like loading, data, and error.',
        'Switch expressions enforce exhaustive handling at compile time.',
        'Destructure fields directly inside patterns to keep branching logic concise.',
      ],
    ),

    // -------------------------------------------------------------------------
    // Flutter Development (4 videos) — Elena Rostova
    // -------------------------------------------------------------------------
    Lesson(
      id: 'flutter-01',
      title: 'Composition Over Inheritance in Widget Trees',
      description:
          'Build flexible, readable UI components by combining small single-purpose widgets.',
      category: categoryFlutter,
      durationMinutes: 9,
      videoDurationSeconds: 555, // 09:15
      difficulty: difficultyBeginner,
      iconCodePoint: 0xf4c7, // Icons.widgets_outlined
      instructorName: 'Elena Rostova',
      instructorRole: 'Lead Flutter Architect',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF4F46E5, 0xFF7C3AED],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1551650975-87deedd944c3?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Everything in Flutter's UI layer is built by composing small widgets together. Rather than creating deep inheritance hierarchies of custom base views, you assemble focused widgets like Padding, DecoratedBox, Column, and Text.

Extracting reusable sections into dedicated `StatelessWidget` classes keeps `build` methods shallow and readable. Unlike helper methods returning `Widget`, separate widget classes integrate cleanly with Flutter's element tree and `const` optimizations.

Aim for widgets that each own one clear responsibility—displaying a badge, framing a card, or rendering a lesson row—and compose them into rich screens.''',
      keyTakeaways: <String>[
        'Prefer small, focused widget classes over giant monolithic `build` methods.',
        'Extract `StatelessWidget` components instead of helper functions for better rebuild scoping.',
        'Leverage `const` widget instances wherever constructor arguments do not change.',
      ],
    ),
    Lesson(
      id: 'flutter-02',
      title: 'Constraints Go Down, Sizes Go Up',
      description:
          'Master Flutter’s core layout rule to prevent overflow and unbounded box errors.',
      category: categoryFlutter,
      durationMinutes: 13,
      videoDurationSeconds: 785, // 13:05
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xf157, // Icons.layers_outlined
      instructorName: 'Elena Rostova',
      instructorRole: 'Lead Flutter Architect',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF4338CA, 0xFF8B5CF6],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Flutter lays out widgets in a single pass governed by one rule: constraints go down, sizes go up, and parents set positions. A parent passes minimum and maximum width/height bounds down to its child, and the child chooses a size within those limits.

Most layout errors—like `RenderFlex overflowed` or `unbounded height` inside a `Column`—happen when a scrollable or flexible child receives infinite constraints along the main axis. Wrapping a `ListView` or inner flex child in `Expanded` gives it bounded space.

Understanding box constraints turns layout debugging from trial-and-error into quick, predictable reasoning.''',
      keyTakeaways: <String>[
        'Parents pass `BoxConstraints` down; children decide their own size within those bounds.',
        'Use `Expanded` or `Flexible` to give children bounded space inside a `Row` or `Column`.',
        'Avoid setting infinite widths on buttons placed inside horizontal flex containers.',
      ],
    ),
    Lesson(
      id: 'flutter-03',
      title: 'Implicit Animations & Fluid Motion',
      description:
          'Animate property changes effortlessly with AnimatedContainer, AnimatedSwitcher, and tweens.',
      category: categoryFlutter,
      durationMinutes: 11,
      videoDurationSeconds: 680, // 11:20
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xf564, // Icons.animation_rounded
      instructorName: 'Elena Rostova',
      instructorRole: 'Lead Flutter Architect',
      rating: 4.8,
      thumbnailGradientColors: <int>[0xFF6366F1, 0xFFA855F7],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1515378791036-0648a3ef77b2?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
You do not always need an explicit `AnimationController` to bring an interface to life. Flutter's implicit animation widgets—such as `AnimatedContainer`, `AnimatedOpacity`, and `AnimatedSwitcher`—automatically interpolate whenever their target values change.

For progress indicators and numeric readouts, `TweenAnimationBuilder` provides smooth transitions from the previous value to the new one with just a duration and curve. Pairing these widgets with `Curves.easeOutCubic` creates refined, understated movement.

Remember to supply distinct `Key` values when swapping widgets inside an `AnimatedSwitcher` so Flutter knows two children represent different states.''',
      keyTakeaways: <String>[
        'Use implicit animations (`AnimatedSwitcher`, `TweenAnimationBuilder`) for clean state transitions.',
        'Provide unique `Key`s on swapped children so `AnimatedSwitcher` animates properly.',
        'Centralize animation durations and curves to keep motion consistent across screens.',
      ],
    ),
    Lesson(
      id: 'flutter-04',
      title: 'Rendering Performance & Avoiding Rebuilds',
      description:
          'Keep frame times under 16ms by scoping state updates and using lazy list builders.',
      category: categoryFlutter,
      durationMinutes: 18,
      videoDurationSeconds: 1085, // 18:05
      difficulty: difficultyAdvanced,
      iconCodePoint: 0xf01b5, // Icons.speed_rounded
      instructorName: 'Elena Rostova',
      instructorRole: 'Lead Flutter Architect',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF3730A3, 0xFF6D28D9],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1484417894907-623942c8ee29?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Flutter targets smooth 60fps or 120fps rendering, which leaves only a few milliseconds per frame to build, lay out, and paint. Calling `setState` near the top of a large screen forces unrelated subtrees to re-run their `build` methods unnecessarily.

Push mutable state as far down the widget tree as practical, mark static branches `const`, and use `ListView.builder` or `SliverList` for long collections so only visible items are constructed.

When profiling performance, always measure in profile or release mode on a real device—debug mode includes assertions and JIT overhead that do not reflect production frame pacing.''',
      keyTakeaways: <String>[
        'Scope `setState` to the smallest stateful widget that actually depends on the change.',
        'Use `ListView.builder` for dynamic lists to build only items near the viewport.',
        'Profile frame timings in profile mode rather than drawing conclusions from debug builds.',
      ],
    ),

    // -------------------------------------------------------------------------
    // Software Fundamentals (3 videos) — David Kim
    // -------------------------------------------------------------------------
    Lesson(
      id: 'fund-01',
      title: 'Separation of Concerns & Clean Architecture',
      description:
          'Keep models, persistence services, and UI decoupled so each layer evolves independently.',
      category: categoryFundamentals,
      durationMinutes: 11,
      videoDurationSeconds: 670, // 11:10
      difficulty: difficultyBeginner,
      iconCodePoint: 0xee81, // Icons.architecture_outlined
      instructorName: 'David Kim',
      instructorRole: 'Principal Systems Engineer',
      rating: 4.8,
      thumbnailGradientColors: <int>[0xFF10B981, 0xFF0D9488],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Mixing UI layout code, business rules, and storage calls inside a single file makes an app brittle as soon as it grows. Separation of concerns divides code into focused layers with clear boundaries.

Data models define what your domain objects look like. Services encapsulate how data is fetched or stored—such as reading from SharedPreferences or a REST API. Screens focus purely on presenting state and forwarding user actions.

Because each piece has one job, you can swap local mock data for a live backend later without rewriting your widgets or theme system.''',
      keyTakeaways: <String>[
        'Keep UI widgets focused on rendering state rather than directly calling storage APIs.',
        'Isolate data models, mock datasets, and persistence services into separate directories.',
        'Clear boundaries make code easier to read, test, and extend over time.',
      ],
    ),
    Lesson(
      id: 'fund-02',
      title: 'Persistence, Serialization & Local Caching',
      description:
          'Translate in-memory objects into durable storage formats reliably across app launches.',
      category: categoryFundamentals,
      durationMinutes: 12,
      videoDurationSeconds: 765, // 12:45
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xf0204, // Icons.sync_alt_rounded
      instructorName: 'David Kim',
      instructorRole: 'Principal Systems Engineer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF059669, 0xFF0F766E],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
In-memory variables disappear as soon as the operating system terminates an app. Lightweight local persistence—such as storing completed lesson IDs in SharedPreferences—preserves user progress across restarts instantaneously.

Choosing the right storage mechanism depends on data shape. Key-value stores excel at flags, preferences, and small identifier lists, whereas structured relational or document databases suit large searchable datasets.

Whenever you persist data, standardize storage keys in one place and design parsers that tolerate empty or missing entries cleanly.''',
      keyTakeaways: <String>[
        'Match storage tools to data complexity: key-value stores for simple IDs and preferences.',
        'Centralize storage keys to prevent typos and accidental data fragmentation.',
        'Handle empty or uninitialized storage states gracefully on first launch.',
      ],
    ),
    Lesson(
      id: 'fund-03',
      title: 'Writing Maintainable Tests & Debugging Habits',
      description:
          'Build confidence in refactors through small unit tests and systematic root-cause debugging.',
      category: categoryFundamentals,
      durationMinutes: 15,
      videoDurationSeconds: 910, // 15:10
      difficulty: difficultyIntermediate,
      iconCodePoint: 0xef04, // Icons.bug_report_outlined
      instructorName: 'David Kim',
      instructorRole: 'Principal Systems Engineer',
      rating: 4.9,
      thumbnailGradientColors: <int>[0xFF14B8A6, 0xFF047857],
      thumbnailUrl:
          'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=960&h=540&q=80',
      content: '''
Reliable software comes from tight feedback loops. Writing small unit tests for models and services—verifying JSON round-trips, duplicate prevention, and empty-state behavior—catches regressions before users ever encounter them.

When tracking down a bug, resist guessing. Reproduce the issue reliably, inspect the exact inputs and state transitions, and verify assumptions with logs or breakpoints before editing code.

Clean abstractions pay dividends during testing: a service that accepts an optional storage dependency can be tested deterministically in milliseconds.''',
      keyTakeaways: <String>[
        'Test edge cases explicitly: empty lists, duplicate entries, and null fields.',
        'Reproduce issues and verify assumptions before applying fixes.',
        'Design services cleanly so dependencies can be swapped or mocked in tests.',
      ],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Pure Query Helpers
  // ---------------------------------------------------------------------------

  /// Returns all lessons belonging to [category].
  static List<Lesson> getByCategory(String category) {
    return lessons
        .where((Lesson lesson) => lesson.category == category)
        .toList();
  }

  /// Finds a lesson by its stable [id], returning `null` if not found.
  static Lesson? findById(String id) {
    for (final Lesson lesson in lessons) {
      if (lesson.id == id) {
        return lesson;
      }
    }
    return null;
  }
}
