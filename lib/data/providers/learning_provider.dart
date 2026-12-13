import 'package:flutter/foundation.dart';

import '../mock/lesson_data.dart';
import '../models/lesson_model.dart';
import '../models/streak_state.dart';
import '../models/user_profile.dart';
import '../services/progress_service.dart';

/// Coordinates Learnora's video lesson catalog, watched status, playback
/// timestamps, saved bookmarks, daily learning streak, and [UserProfile] via
/// [ProgressService].
class LearningProvider extends ChangeNotifier {
  /// Creates a [LearningProvider].
  LearningProvider({
    ProgressService? progressService,
    DateTime Function()? clock,
  }) : _progressService = progressService ?? const ProgressService(),
       _now = clock ?? DateTime.now {
    _streakState = StreakState.seededDefault(now: _now());
  }

  final ProgressService _progressService;
  final DateTime Function() _now;
  final Set<String> _completedLessonIds = <String>{};
  final Map<String, int> _watchedSecondsByLesson = <String, int>{};
  final Set<String> _savedLessonIds = <String>{};

  UserProfile _userProfile = UserProfile.defaultProfile;
  late StreakState _streakState;
  int? _pendingStreakCelebrationDays;
  bool _isLoggedIn = false;
  bool _isGuestMode = false;

  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  // ---------------------------------------------------------------------------
  // State Getters
  // ---------------------------------------------------------------------------

  /// All available video lessons from [LessonData].
  List<Lesson> get lessons => LessonData.lessons;

  /// Ordered learning track categories from [LessonData].
  List<String> get categories => LessonData.categories;

  /// Unmodifiable view of watched video IDs.
  Set<String> get completedLessonIds =>
      Set<String>.unmodifiable(_completedLessonIds);

  /// Unmodifiable view of saved/bookmarked video IDs.
  Set<String> get savedLessonIds => Set<String>.unmodifiable(_savedLessonIds);

  /// Whether progress is currently being loaded from storage.
  bool get isLoading => _isLoading;

  /// User-facing error message from the most recent failed operation, if any.
  String? get errorMessage => _errorMessage;

  /// Whether an error message is currently present.
  bool get hasError => _errorMessage != null;

  /// Current learner profile displayed in the Top Bar and Edit Profile screen.
  UserProfile get userProfile => _userProfile;

  /// Current daily learning streak state.
  StreakState get streakState => _streakState;

  /// Number of consecutive active learning days.
  int get currentStreakDays => _streakState.currentStreakDays;

  /// Whether today's daily video goal has been completed.
  bool get todayGoalCompleted => _streakState.todayGoalCompleted;

  /// Number of videos completed today toward the daily goal.
  int get videosWatchedToday => _streakState.videosWatchedToday;

  /// Learner's configured daily video target (`1` to `3`).
  int get dailyGoalVideos => _userProfile.dailyGoalVideos;

  /// Remaining videos needed to complete today's goal.
  int get remainingTodayVideos =>
      (_userProfile.dailyGoalVideos - _streakState.videosWatchedToday).clamp(
        0,
        _userProfile.dailyGoalVideos,
      );

  /// Seven boolean flags ordered Monday through Sunday for the active week.
  List<bool> get weeklyActiveDays => _streakState.weeklyActiveDays;

  /// Whether the learner has an active signed-in session.
  bool get isLoggedIn => _isLoggedIn;

  /// Whether the active session is running in Guest Demo Mode.
  bool get isGuestMode => _isGuestMode;

  /// Returns and clears the newly extended streak day count if a streak
  /// milestone just triggered, or `null` otherwise.
  int? consumeStreakCelebrationDays() {
    final int? days = _pendingStreakCelebrationDays;
    _pendingStreakCelebrationDays = null;
    return days;
  }

  // ---------------------------------------------------------------------------
  // Derived Video Progress Metrics & Lists
  // ---------------------------------------------------------------------------

  /// Total number of video lessons in the curriculum.
  int get totalLessons => LessonData.lessons.length;

  /// Number of unique valid videos marked as watched.
  int get completedLessonsCount => _completedLessonIds.length;

  /// Number of videos not yet watched.
  int get remainingLessonsCount => totalLessons - completedLessonsCount;

  /// Normalized completion ratio from `0.0` to `1.0`.
  double get completionProgress {
    if (totalLessons == 0) {
      return 0.0;
    }
    return completedLessonsCount / totalLessons;
  }

  /// Completion percentage from `0.0` to `100.0`.
  double get completionPercentage => completionProgress * 100.0;

  /// List of videos the learner has watched, preserving catalog order.
  List<Lesson> get completedLessons {
    return LessonData.lessons
        .where((Lesson lesson) => _completedLessonIds.contains(lesson.id))
        .toList();
  }

  /// List of unwatched videos, prioritizing partially watched videos first.
  List<Lesson> get pendingLessons {
    final List<Lesson> unwatched = LessonData.lessons
        .where((Lesson lesson) => !_completedLessonIds.contains(lesson.id))
        .toList();
    unwatched.sort((Lesson a, Lesson b) {
      final int aWatched = _watchedSecondsByLesson[a.id] ?? 0;
      final int bWatched = _watchedSecondsByLesson[b.id] ?? 0;
      final bool aStarted = aWatched > 0;
      final bool bStarted = bWatched > 0;
      if (aStarted != bStarted) {
        return aStarted ? -1 : 1;
      }
      return 0;
    });
    return unwatched;
  }

  /// Videos currently in progress or queued to watch (same as [pendingLessons]).
  List<Lesson> get watchingLessons => pendingLessons;

  /// Videos bookmarked/saved by the learner, preserving catalog order.
  List<Lesson> get savedLessons {
    return LessonData.lessons
        .where((Lesson lesson) => _savedLessonIds.contains(lesson.id))
        .toList();
  }

  /// Returns whether the video identified by [lessonId] has been watched.
  bool isLessonCompleted(String lessonId) {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return false;
    }
    return _completedLessonIds.contains(normalizedId);
  }

  /// Semantic video alias for [isLessonCompleted].
  bool isVideoWatched(String lessonId) => isLessonCompleted(lessonId);

  /// Returns whether [lessonId] is saved/bookmarked.
  bool isLessonSaved(String lessonId) {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return false;
    }
    return _savedLessonIds.contains(normalizedId);
  }

  /// Returns the current watched playback position in seconds for [lessonId].
  int watchedSecondsFor(String lessonId) {
    final String normalizedId = lessonId.trim();
    final Lesson? lesson = LessonData.findById(normalizedId);
    if (lesson == null) {
      return 0;
    }
    final int? storedSeconds = _watchedSecondsByLesson[normalizedId];
    if (storedSeconds != null) {
      return storedSeconds.clamp(0, lesson.videoDurationSeconds);
    }
    if (_completedLessonIds.contains(normalizedId)) {
      return lesson.videoDurationSeconds;
    }
    return 0;
  }

  /// Normalized watch progress (`0.0` to `1.0`) for [lesson].
  double watchProgressFor(Lesson lesson) {
    if (lesson.videoDurationSeconds <= 0) {
      return _completedLessonIds.contains(lesson.id) ? 1.0 : 0.0;
    }
    final int watched = watchedSecondsFor(lesson.id);
    return (watched / lesson.videoDurationSeconds).clamp(0.0, 1.0);
  }

  /// Remaining time formatted for video cards (e.g., `"06:18 left"` if started,
  /// or `"10:24"` if not started yet).
  String timeBadgeFor(Lesson lesson) {
    final int watched = watchedSecondsFor(lesson.id);
    if (!_completedLessonIds.contains(lesson.id) && watched > 0) {
      final int remaining = (lesson.videoDurationSeconds - watched).clamp(
        1,
        lesson.videoDurationSeconds,
      );
      return '${Lesson.formatSeconds(remaining)} left';
    }
    return lesson.formattedDuration;
  }

  /// Total seconds watched across all videos (completed + partial).
  int get totalWatchSeconds {
    int total = 0;
    for (final Lesson lesson in LessonData.lessons) {
      total += watchedSecondsFor(lesson.id);
    }
    return total;
  }

  /// Formatted total watch time (e.g. `"0m"`, `"42m"`, `"1h 42m"`).
  String get formattedTotalWatchTime {
    final int totalMinutes = totalWatchSeconds ~/ 60;
    if (totalMinutes < 60) {
      return '${totalMinutes}m';
    }
    final int hours = totalMinutes ~/ 60;
    final int mins = totalMinutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}m';
  }

  /// Number of categories where at least one video has watch activity.
  int get activeTopicsCount {
    int count = 0;
    for (final String category in categories) {
      final bool hasActivity = LessonData.getByCategory(category).any(
        (Lesson lesson) =>
            _completedLessonIds.contains(lesson.id) ||
            (_watchedSecondsByLesson[lesson.id] ?? 0) > 0,
      );
      if (hasActivity) {
        count++;
      }
    }
    return count;
  }

  /// Number of watched videos belonging to [category].
  int watchedCountForCategory(String category) {
    return LessonData.getByCategory(category)
        .where((Lesson lesson) => _completedLessonIds.contains(lesson.id))
        .length;
  }

  // ---------------------------------------------------------------------------
  // Asynchronous Persistence Operations
  // ---------------------------------------------------------------------------

  /// Loads watched video IDs, playback timestamps, and bookmarks from storage.
  Future<bool> loadProgress() async {
    _isLoading = true;
    _errorMessage = null;
    _notifySafely();

    try {
      final bool savedLoggedIn = await _progressService.getIsLoggedIn();
      final bool savedGuestMode = await _progressService.getIsGuestMode();
      final bool activeGuest = savedLoggedIn && savedGuestMode;

      if (activeGuest) {
        await _progressService.seedGuestDemoDataIfNeeded(now: _now());
      }

      await _loadStateFromStorage(isGuest: activeGuest);
      _isLoggedIn = savedLoggedIn;
      _isGuestMode = activeGuest;

      return true;
    } catch (_) {
      _errorMessage = 'Unable to load your saved learning progress.';
      return false;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  Future<void> _loadStateFromStorage({required bool isGuest}) async {
    final List<String> savedCompleted = await _progressService
        .getCompletedLessonIds(isGuest: isGuest);
    final Map<String, int> savedSeconds = await _progressService
        .getWatchedSecondsMap(isGuest: isGuest);
    final List<String> savedBookmarks = await _progressService
        .getSavedLessonIds(isGuest: isGuest);
    final UserProfile savedProfile = await _progressService.getUserProfile(
      isGuest: isGuest,
    );
    final StreakState savedStreak = await _progressService.getStreakState(
      dailyGoalVideos: savedProfile.dailyGoalVideos,
      now: _now(),
      isGuest: isGuest,
    );

    _userProfile = savedProfile;
    _streakState = savedStreak;
    _pendingStreakCelebrationDays = null;

    _completedLessonIds
      ..clear()
      ..addAll(
        savedCompleted
            .map((String id) => id.trim())
            .where((String id) => LessonData.findById(id) != null),
      );

    _watchedSecondsByLesson.clear();
    savedSeconds.forEach((String id, int seconds) {
      final Lesson? lesson = LessonData.findById(id);
      if (lesson != null && seconds > 0) {
        _watchedSecondsByLesson[id] = seconds.clamp(
          0,
          lesson.videoDurationSeconds,
        );
      }
    });

    _savedLessonIds
      ..clear()
      ..addAll(
        savedBookmarks
            .map((String id) => id.trim())
            .where((String id) => LessonData.findById(id) != null),
      );
  }

  /// Marks [lessonId] as watched and persists the change via [ProgressService].
  Future<bool> markLessonCompleted(
    String lessonId, {
    int? watchedSeconds,
  }) async {
    final String normalizedId = lessonId.trim();
    final Lesson? lesson = LessonData.findById(normalizedId);
    if (normalizedId.isEmpty || lesson == null) {
      return false;
    }

    final int targetSeconds =
        (watchedSeconds ?? lesson.videoDurationSeconds)
            .clamp(0, lesson.videoDurationSeconds);

    if (_completedLessonIds.contains(normalizedId)) {
      final int existing =
          _watchedSecondsByLesson[normalizedId] ?? lesson.videoDurationSeconds;
      if (targetSeconds > existing) {
        _watchedSecondsByLesson[normalizedId] = targetSeconds;
        _notifySafely();
        await _progressService.saveWatchedSeconds(
          normalizedId,
          targetSeconds,
          isGuest: _isGuestMode,
        );
      } else if (_errorMessage != null) {
        _errorMessage = null;
        _notifySafely();
      }
      return true;
    }

    _errorMessage = null;
    _completedLessonIds.add(normalizedId);
    _watchedSecondsByLesson[normalizedId] = targetSeconds;
    _notifySafely();

    try {
      await _progressService.markLessonCompleted(
        normalizedId,
        isGuest: _isGuestMode,
      );
      await _progressService.saveWatchedSeconds(
        normalizedId,
        targetSeconds,
        isGuest: _isGuestMode,
      );
      await _applyStreakProgress(incrementVideosWatchedToday: 1);
      _notifySafely();
      return true;
    } catch (_) {
      _completedLessonIds.remove(normalizedId);
      _errorMessage = 'Could not save watched status. Please try again.';
      _notifySafely();
      return false;
    }
  }

  /// Removes watched status for [lessonId] and resets watch timestamp.
  Future<bool> removeLessonCompletion(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty || LessonData.findById(normalizedId) == null) {
      return false;
    }

    if (!_completedLessonIds.contains(normalizedId) &&
        (_watchedSecondsByLesson[normalizedId] ?? 0) == 0) {
      if (_errorMessage != null) {
        _errorMessage = null;
        _notifySafely();
      }
      return true;
    }

    _errorMessage = null;

    try {
      await _progressService.removeLessonCompletion(
        normalizedId,
        isGuest: _isGuestMode,
      );
      await _progressService.saveWatchedSeconds(
        normalizedId,
        0,
        isGuest: _isGuestMode,
      );
      _completedLessonIds.remove(normalizedId);
      _watchedSecondsByLesson.remove(normalizedId);
      _notifySafely();
      return true;
    } catch (_) {
      _errorMessage = 'Could not update video status. Please try again.';
      _notifySafely();
      return false;
    }
  }

  /// Updates watched playback position in seconds for [lessonId].
  ///
  /// Automatically marks the video watched when progress reaches `>= 90%`.
  Future<bool> updateWatchProgress(
    String lessonId,
    int seconds, {
    bool markWatchedIfComplete = true,
  }) async {
    final String normalizedId = lessonId.trim();
    final Lesson? lesson = LessonData.findById(normalizedId);
    if (normalizedId.isEmpty || lesson == null) {
      return false;
    }

    final int clamped = seconds.clamp(0, lesson.videoDurationSeconds);
    final double ratio = lesson.videoDurationSeconds > 0
        ? clamped / lesson.videoDurationSeconds
        : 0.0;
    final bool reachedThreshold = markWatchedIfComplete &&
        lesson.videoDurationSeconds > 0 &&
        ratio >= 0.90;

    if (reachedThreshold && !_completedLessonIds.contains(normalizedId)) {
      return markLessonCompleted(normalizedId, watchedSeconds: clamped);
    }

    if (_completedLessonIds.contains(normalizedId)) {
      final int currentSaved =
          _watchedSecondsByLesson[normalizedId] ?? lesson.videoDurationSeconds;
      if (clamped <= currentSaved) {
        return true;
      }
    }

    if (_watchedSecondsByLesson[normalizedId] == clamped) {
      return true;
    }

    if (clamped == 0) {
      _watchedSecondsByLesson.remove(normalizedId);
    } else {
      _watchedSecondsByLesson[normalizedId] = clamped;
    }
    _notifySafely();

    try {
      await _progressService.saveWatchedSeconds(
        normalizedId,
        clamped,
        isGuest: _isGuestMode,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Toggles saved/bookmark status for [lessonId] and persists to storage.
  Future<bool> toggleLessonSaved(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty || LessonData.findById(normalizedId) == null) {
      return false;
    }

    final bool currentlySaved = _savedLessonIds.contains(normalizedId);
    try {
      if (currentlySaved) {
        await _progressService.removeLessonBookmark(
          normalizedId,
          isGuest: _isGuestMode,
        );
        _savedLessonIds.remove(normalizedId);
      } else {
        await _progressService.saveLessonBookmark(
          normalizedId,
          isGuest: _isGuestMode,
        );
        _savedLessonIds.add(normalizedId);
      }
      _notifySafely();
      return true;
    } catch (_) {
      _errorMessage = 'Could not update saved video.';
      _notifySafely();
      return false;
    }
  }

  /// Toggles watched status for [lessonId].
  Future<bool> toggleLessonCompletion(String lessonId) {
    if (isLessonCompleted(lessonId)) {
      return removeLessonCompletion(lessonId);
    }
    return markLessonCompleted(lessonId);
  }

  /// Signs in the learner, optionally updating [fullName] and [email] on
  /// [userProfile], and persists the active session flag.
  ///
  /// Explicitly switches out of Guest Demo Mode and reloads registered-user
  /// storage so guest data never leaks into or overwrites account progress.
  Future<bool> signIn({
    String? fullName,
    String? email,
    bool useDefaultDemoProfile = false,
  }) async {
    _errorMessage = null;
    try {
      await _progressService.setIsGuestMode(false);
      _isGuestMode = false;
      await _loadStateFromStorage(isGuest: false);

      final UserProfile nextProfile = useDefaultDemoProfile
          ? UserProfile.defaultProfile
          : _userProfile.copyWith(
              fullName: (fullName != null && fullName.trim().isNotEmpty)
                  ? fullName.trim()
                  : null,
              email: (email != null && email.trim().isNotEmpty)
                  ? email.trim()
                  : null,
            );
      if (nextProfile != _userProfile || useDefaultDemoProfile) {
        await _progressService.saveUserProfile(nextProfile, isGuest: false);
        _userProfile = nextProfile;
      }
      await _progressService.setIsLoggedIn(true);
      _isLoggedIn = true;
      _notifySafely();
      return true;
    } catch (_) {
      _errorMessage = 'Could not complete sign in. Please try again.';
      _notifySafely();
      return false;
    }
  }

  /// Enters Guest Demo Mode with seeded sample learning activity persisted
  /// in guest-scoped local storage, completely isolated from registered users.
  Future<bool> signInAsGuest() async {
    _errorMessage = null;
    try {
      await _progressService.seedGuestDemoDataIfNeeded(now: _now());
      await _progressService.setIsGuestMode(true);
      await _progressService.setIsLoggedIn(true);
      _isGuestMode = true;
      _isLoggedIn = true;
      await _loadStateFromStorage(isGuest: true);
      _notifySafely();
      return true;
    } catch (_) {
      _isGuestMode = false;
      _isLoggedIn = false;
      _errorMessage = 'Could not launch Guest Demo Mode. Please try again.';
      _notifySafely();
      return false;
    }
  }

  /// Signs out the learner (or exits Guest Demo Mode) while keeping persisted
  /// account and guest progress stored separately.
  Future<void> signOut() async {
    try {
      await _progressService.setIsLoggedIn(false);
      await _progressService.setIsGuestMode(false);
    } finally {
      _pendingStreakCelebrationDays = null;
      _isLoggedIn = false;
      _isGuestMode = false;
      _notifySafely();
    }
  }

  /// Updates and persists the learner's [UserProfile], synchronizing the daily
  /// goal tracker immediately across the app.
  Future<bool> updateUserProfile(UserProfile updatedProfile) async {
    _errorMessage = null;
    try {
      await _progressService.saveUserProfile(
        updatedProfile,
        isGuest: _isGuestMode,
      );
      _userProfile = updatedProfile;
      await _applyStreakProgress(incrementVideosWatchedToday: 0);
      _notifySafely();
      return true;
    } catch (_) {
      _errorMessage = 'Could not save your profile changes.';
      _notifySafely();
      return false;
    }
  }

  Future<void> _applyStreakProgress({
    required int incrementVideosWatchedToday,
  }) async {
    final DateTime today = StreakState.dateOnly(_now());
    final String todayIso = StreakState.isoDateFor(today);
    final String yesterdayIso = StreakState.isoDateFor(
      today.subtract(const Duration(days: 1)),
    );

    final StreakState base = _streakState.normalizedForToday(
      dailyGoalVideos: _userProfile.dailyGoalVideos,
      now: today,
    );

    final int updatedCount =
        (base.videosWatchedToday + incrementVideosWatchedToday).clamp(0, 999);
    final bool goalNowMet =
        updatedCount >= _userProfile.dailyGoalVideos.clamp(1, 3);

    int nextStreakDays = base.currentStreakDays;
    String nextLastWatchedDate = base.lastWatchedDate;
    final List<bool> updatedWeek = List<bool>.from(base.weeklyActiveDays);
    final int todayIdx = (today.weekday - 1).clamp(0, 6);

    if (goalNowMet) {
      updatedWeek[todayIdx] = true;
      if (base.lastWatchedDate == todayIso) {
        // Daily goal already credited today; keep streak steady.
        nextStreakDays = base.currentStreakDays;
      } else if (base.lastWatchedDate == yesterdayIso) {
        nextStreakDays = base.currentStreakDays + 1;
        nextLastWatchedDate = todayIso;
        _pendingStreakCelebrationDays = nextStreakDays;
      } else {
        nextStreakDays = 1;
        nextLastWatchedDate = todayIso;
        _pendingStreakCelebrationDays = 1;
      }
    } else {
      updatedWeek[todayIdx] = false;
    }

    _streakState = StreakState(
      currentStreakDays: nextStreakDays,
      lastWatchedDate: nextLastWatchedDate,
      todayGoalCompleted: goalNowMet,
      videosWatchedToday: updatedCount,
      activityDate: todayIso,
      weeklyActiveDays: List<bool>.unmodifiable(updatedWeek),
    );

    await _progressService.saveStreakState(
      _streakState,
      isGuest: _isGuestMode,
    );
  }

  /// Clears all saved watch progress from storage and memory.
  Future<bool> clearProgress() async {
    _errorMessage = null;

    try {
      await _progressService.clearCompletedLessons(isGuest: _isGuestMode);
      _completedLessonIds.clear();
      _watchedSecondsByLesson.clear();
      _notifySafely();
      return true;
    } catch (_) {
      _errorMessage = 'Could not clear learning progress. Please try again.';
      _notifySafely();
      return false;
    }
  }

  /// Clears any active [errorMessage] and notifies listeners.
  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    _notifySafely();
  }

  void _notifySafely() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
