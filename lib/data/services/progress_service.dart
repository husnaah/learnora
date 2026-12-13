import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/streak_state.dart';
import '../models/user_profile.dart';

/// Persists and retrieves watched video IDs, per-video watch timestamps,
/// and saved bookmarks using [SharedPreferences].
class ProgressService {
  /// Creates a [ProgressService].
  const ProgressService({this.preferences});

  /// Single consistent storage key used to persist watched video IDs.
  static const String completedLessonsKey = 'learnora_completed_lesson_ids';

  /// Storage key for per-video watch position in seconds (`Map<String, int>`).
  static const String watchedSecondsKey = 'learnora_watched_seconds_map';

  /// Storage key for saved/bookmarked video IDs.
  static const String savedLessonsKey = 'learnora_saved_lesson_ids';

  /// Storage key for persisted [UserProfile] JSON.
  static const String userProfileKey = 'learnora_user_profile';

  /// Storage key for persisted [StreakState] JSON.
  static const String streakStateKey = 'learnora_streak_state';

  /// Storage key for whether the learner is signed in.
  static const String isLoggedInKey = 'learnora_is_logged_in';

  /// Storage key for whether the current session is running in Guest Demo Mode.
  static const String isGuestModeKey = 'learnora_is_guest_mode';

  /// Storage key tracking whether initial guest sample data has been seeded.
  static const String guestSeededKey = 'learnora_guest_seeded';

  /// Suffix appended to storage keys when running in Guest Demo Mode so
  /// registered-user progress is never overwritten or mixed with guest state.
  static const String guestKeySuffix = '_guest';

  /// Optional [SharedPreferences] override (useful for tests).
  final SharedPreferences? preferences;

  Future<SharedPreferences> _getPreferences() async {
    return preferences ?? await SharedPreferences.getInstance();
  }

  String _scopedKey(String baseKey, {bool isGuest = false}) {
    return isGuest ? '$baseKey$guestKeySuffix' : baseKey;
  }

  // ---------------------------------------------------------------------------
  // Watched Videos
  // ---------------------------------------------------------------------------

  /// Returns the deduplicated list of watched video IDs stored on the device.
  Future<List<String>> getCompletedLessonIds({bool isGuest = false}) async {
    final SharedPreferences prefs = await _getPreferences();
    return _readUniqueIdList(
      prefs,
      _scopedKey(completedLessonsKey, isGuest: isGuest),
    );
  }

  /// Marks the video identified by [lessonId] as watched.
  Future<void> markLessonCompleted(
    String lessonId, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final String key = _scopedKey(completedLessonsKey, isGuest: isGuest);
    final List<String> completedIds = _readUniqueIdList(prefs, key);
    if (completedIds.contains(normalizedId)) {
      return;
    }

    completedIds.add(normalizedId);
    await prefs.setStringList(key, completedIds);
  }

  /// Removes the watched status for [lessonId], if present.
  Future<void> removeLessonCompletion(
    String lessonId, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final String key = _scopedKey(completedLessonsKey, isGuest: isGuest);
    final List<String> completedIds = _readUniqueIdList(prefs, key);
    final bool removed = completedIds.remove(normalizedId);
    if (!removed) {
      return;
    }

    await prefs.setStringList(key, completedIds);
  }

  /// Toggles watched status for [lessonId] and returns the updated state.
  Future<bool> toggleLessonCompletion(
    String lessonId, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return false;
    }

    final bool currentlyCompleted = await isLessonCompleted(
      normalizedId,
      isGuest: isGuest,
    );
    if (currentlyCompleted) {
      await removeLessonCompletion(normalizedId, isGuest: isGuest);
      return false;
    } else {
      await markLessonCompleted(normalizedId, isGuest: isGuest);
      return true;
    }
  }

  /// Checks whether [lessonId] is currently marked as watched.
  Future<bool> isLessonCompleted(
    String lessonId, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return false;
    }

    final List<String> completedIds = await getCompletedLessonIds(
      isGuest: isGuest,
    );
    return completedIds.contains(normalizedId);
  }

  // ---------------------------------------------------------------------------
  // Per-Video Watch Position (Seconds)
  // ---------------------------------------------------------------------------

  /// Returns a map of `lessonId -> watchedSeconds` stored on the device.
  Future<Map<String, int>> getWatchedSecondsMap({bool isGuest = false}) async {
    final SharedPreferences prefs = await _getPreferences();
    final String? raw = prefs.getString(
      _scopedKey(watchedSecondsKey, isGuest: isGuest),
    );
    if (raw == null || raw.isEmpty) {
      return <String, int>{};
    }

    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return <String, int>{};
      }
      final Map<String, int> result = <String, int>{};
      decoded.forEach((String key, dynamic value) {
        final String trimmedKey = key.trim();
        if (trimmedKey.isNotEmpty && value is num && value.toInt() > 0) {
          result[trimmedKey] = value.toInt();
        }
      });
      return result;
    } catch (_) {
      return <String, int>{};
    }
  }

  /// Persists the watched playback position in [seconds] for [lessonId].
  Future<void> saveWatchedSeconds(
    String lessonId,
    int seconds, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final Map<String, int> current = await getWatchedSecondsMap(
      isGuest: isGuest,
    );
    if (seconds <= 0) {
      current.remove(normalizedId);
    } else {
      current[normalizedId] = seconds;
    }
    await prefs.setString(
      _scopedKey(watchedSecondsKey, isGuest: isGuest),
      jsonEncode(current),
    );
  }

  // ---------------------------------------------------------------------------
  // Saved / Bookmarked Videos
  // ---------------------------------------------------------------------------

  /// Returns the list of saved/bookmarked video IDs.
  Future<List<String>> getSavedLessonIds({bool isGuest = false}) async {
    final SharedPreferences prefs = await _getPreferences();
    return _readUniqueIdList(
      prefs,
      _scopedKey(savedLessonsKey, isGuest: isGuest),
    );
  }

  /// Adds [lessonId] to saved videos.
  Future<void> saveLessonBookmark(
    String lessonId, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final String key = _scopedKey(savedLessonsKey, isGuest: isGuest);
    final List<String> savedIds = _readUniqueIdList(prefs, key);
    if (savedIds.contains(normalizedId)) {
      return;
    }
    savedIds.add(normalizedId);
    await prefs.setStringList(key, savedIds);
  }

  /// Removes [lessonId] from saved videos.
  Future<void> removeLessonBookmark(
    String lessonId, {
    bool isGuest = false,
  }) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final String key = _scopedKey(savedLessonsKey, isGuest: isGuest);
    final List<String> savedIds = _readUniqueIdList(prefs, key);
    final bool removed = savedIds.remove(normalizedId);
    if (!removed) {
      return;
    }
    await prefs.setStringList(key, savedIds);
  }

  /// Clears all persisted watched videos and playback timestamps.
  Future<void> clearCompletedLessons({bool isGuest = false}) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.remove(_scopedKey(completedLessonsKey, isGuest: isGuest));
    await prefs.remove(_scopedKey(watchedSecondsKey, isGuest: isGuest));
  }

  // ---------------------------------------------------------------------------
  // User Profile & Daily Streak
  // ---------------------------------------------------------------------------

  /// Returns the persisted [UserProfile], or the appropriate default profile.
  Future<UserProfile> getUserProfile({bool isGuest = false}) async {
    final UserProfile fallback =
        isGuest ? UserProfile.guestProfile : UserProfile.defaultProfile;
    final SharedPreferences prefs = await _getPreferences();
    final String? raw = prefs.getString(
      _scopedKey(userProfileKey, isGuest: isGuest),
    );
    if (raw == null || raw.isEmpty) {
      return fallback;
    }

    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProfile.fromJson(decoded, fallback: fallback);
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  /// Persists [profile] locally via [SharedPreferences].
  Future<void> saveUserProfile(
    UserProfile profile, {
    bool isGuest = false,
  }) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.setString(
      _scopedKey(userProfileKey, isGuest: isGuest),
      jsonEncode(profile.toJson()),
    );
  }

  /// Returns the persisted [StreakState], or seeds a default streak anchored to
  /// yesterday so watching a video today visibly extends the streak.
  Future<StreakState> getStreakState({
    int dailyGoalVideos = 1,
    DateTime? now,
    bool isGuest = false,
  }) async {
    final int defaultDays = isGuest ? 5 : 12;
    final StreakState fallback = StreakState.seededDefault(
      now: now,
      initialStreakDays: defaultDays,
    );
    final SharedPreferences prefs = await _getPreferences();
    final String? raw = prefs.getString(
      _scopedKey(streakStateKey, isGuest: isGuest),
    );
    if (raw == null || raw.isEmpty) {
      return fallback.normalizedForToday(
        dailyGoalVideos: dailyGoalVideos,
        now: now,
      );
    }

    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return StreakState.fromJson(
          decoded,
          dailyGoalVideos: dailyGoalVideos,
          now: now,
          defaultStreakDays: defaultDays,
        );
      }
    } catch (_) {
      // Fallback to seeded default below.
    }

    return fallback.normalizedForToday(
      dailyGoalVideos: dailyGoalVideos,
      now: now,
    );
  }

  /// Persists [streakState] locally via [SharedPreferences].
  Future<void> saveStreakState(
    StreakState streakState, {
    bool isGuest = false,
  }) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.setString(
      _scopedKey(streakStateKey, isGuest: isGuest),
      jsonEncode(streakState.toJson()),
    );
  }

  /// Returns whether the learner is currently signed in.
  Future<bool> getIsLoggedIn() async {
    final SharedPreferences prefs = await _getPreferences();
    return prefs.getBool(isLoggedInKey) ?? false;
  }

  /// Persists the learner's signed-in status in [SharedPreferences].
  Future<void> setIsLoggedIn(bool value) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.setBool(isLoggedInKey, value);
  }

  /// Returns whether the active session is in Guest Demo Mode.
  Future<bool> getIsGuestMode() async {
    final SharedPreferences prefs = await _getPreferences();
    return prefs.getBool(isGuestModeKey) ?? false;
  }

  /// Persists whether the active session is in Guest Demo Mode.
  Future<void> setIsGuestMode(bool value) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.setBool(isGuestModeKey, value);
  }

  /// Initializes realistic sample progress in guest-scoped [SharedPreferences]
  /// keys on first Guest Demo Mode entry so reviewers immediately see active
  /// progress, partially watched videos, bookmarks, and streak activity without
  /// touching registered-user data.
  Future<void> seedGuestDemoDataIfNeeded({DateTime? now}) async {
    final SharedPreferences prefs = await _getPreferences();
    if (prefs.getBool(guestSeededKey) == true) {
      return;
    }

    await prefs.setStringList(
      _scopedKey(completedLessonsKey, isGuest: true),
      <String>['uiux-01', 'uiux-02', 'dart-01'],
    );
    await prefs.setString(
      _scopedKey(watchedSecondsKey, isGuest: true),
      jsonEncode(<String, int>{
        'uiux-01': 435,
        'uiux-02': 560,
        'dart-01': 500,
        'uiux-03': 486,
        'flutter-01': 220,
        'dart-02': 180,
      }),
    );
    await prefs.setStringList(
      _scopedKey(savedLessonsKey, isGuest: true),
      <String>['flutter-03', 'fund-01'],
    );
    await prefs.setString(
      _scopedKey(userProfileKey, isGuest: true),
      jsonEncode(UserProfile.guestProfile.toJson()),
    );
    await prefs.setString(
      _scopedKey(streakStateKey, isGuest: true),
      jsonEncode(StreakState.seededGuestDefault(now: now).toJson()),
    );
    await prefs.setBool(guestSeededKey, true);
  }

  List<String> _readUniqueIdList(SharedPreferences prefs, String key) {
    final List<String>? storedIds = prefs.getStringList(key);
    if (storedIds == null || storedIds.isEmpty) {
      return <String>[];
    }

    final Set<String> uniqueIds = <String>{};
    for (final String id in storedIds) {
      final String normalized = id.trim();
      if (normalized.isNotEmpty) {
        uniqueIds.add(normalized);
      }
    }
    return uniqueIds.toList();
  }
}
