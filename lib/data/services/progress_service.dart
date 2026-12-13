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

  /// Optional [SharedPreferences] override (useful for tests).
  final SharedPreferences? preferences;

  Future<SharedPreferences> _getPreferences() async {
    return preferences ?? await SharedPreferences.getInstance();
  }

  // ---------------------------------------------------------------------------
  // Watched Videos
  // ---------------------------------------------------------------------------

  /// Returns the deduplicated list of watched video IDs stored on the device.
  Future<List<String>> getCompletedLessonIds() async {
    final SharedPreferences prefs = await _getPreferences();
    return _readUniqueIdList(prefs, completedLessonsKey);
  }

  /// Marks the video identified by [lessonId] as watched.
  Future<void> markLessonCompleted(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final List<String> completedIds =
        _readUniqueIdList(prefs, completedLessonsKey);
    if (completedIds.contains(normalizedId)) {
      return;
    }

    completedIds.add(normalizedId);
    await prefs.setStringList(completedLessonsKey, completedIds);
  }

  /// Removes the watched status for [lessonId], if present.
  Future<void> removeLessonCompletion(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final List<String> completedIds =
        _readUniqueIdList(prefs, completedLessonsKey);
    final bool removed = completedIds.remove(normalizedId);
    if (!removed) {
      return;
    }

    await prefs.setStringList(completedLessonsKey, completedIds);
  }

  /// Toggles watched status for [lessonId] and returns the updated state.
  Future<bool> toggleLessonCompletion(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return false;
    }

    final bool currentlyCompleted = await isLessonCompleted(normalizedId);
    if (currentlyCompleted) {
      await removeLessonCompletion(normalizedId);
      return false;
    } else {
      await markLessonCompleted(normalizedId);
      return true;
    }
  }

  /// Checks whether [lessonId] is currently marked as watched.
  Future<bool> isLessonCompleted(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return false;
    }

    final List<String> completedIds = await getCompletedLessonIds();
    return completedIds.contains(normalizedId);
  }

  // ---------------------------------------------------------------------------
  // Per-Video Watch Position (Seconds)
  // ---------------------------------------------------------------------------

  /// Returns a map of `lessonId -> watchedSeconds` stored on the device.
  Future<Map<String, int>> getWatchedSecondsMap() async {
    final SharedPreferences prefs = await _getPreferences();
    final String? raw = prefs.getString(watchedSecondsKey);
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
  Future<void> saveWatchedSeconds(String lessonId, int seconds) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final Map<String, int> current = await getWatchedSecondsMap();
    if (seconds <= 0) {
      current.remove(normalizedId);
    } else {
      current[normalizedId] = seconds;
    }
    await prefs.setString(watchedSecondsKey, jsonEncode(current));
  }

  // ---------------------------------------------------------------------------
  // Saved / Bookmarked Videos
  // ---------------------------------------------------------------------------

  /// Returns the list of saved/bookmarked video IDs.
  Future<List<String>> getSavedLessonIds() async {
    final SharedPreferences prefs = await _getPreferences();
    return _readUniqueIdList(prefs, savedLessonsKey);
  }

  /// Adds [lessonId] to saved videos.
  Future<void> saveLessonBookmark(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final List<String> savedIds = _readUniqueIdList(prefs, savedLessonsKey);
    if (savedIds.contains(normalizedId)) {
      return;
    }
    savedIds.add(normalizedId);
    await prefs.setStringList(savedLessonsKey, savedIds);
  }

  /// Removes [lessonId] from saved videos.
  Future<void> removeLessonBookmark(String lessonId) async {
    final String normalizedId = lessonId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final SharedPreferences prefs = await _getPreferences();
    final List<String> savedIds = _readUniqueIdList(prefs, savedLessonsKey);
    final bool removed = savedIds.remove(normalizedId);
    if (!removed) {
      return;
    }
    await prefs.setStringList(savedLessonsKey, savedIds);
  }

  /// Clears all persisted watched videos and playback timestamps.
  Future<void> clearCompletedLessons() async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.remove(completedLessonsKey);
    await prefs.remove(watchedSecondsKey);
  }

  // ---------------------------------------------------------------------------
  // User Profile & Daily Streak
  // ---------------------------------------------------------------------------

  /// Returns the persisted [UserProfile] or [UserProfile.defaultProfile].
  Future<UserProfile> getUserProfile() async {
    final SharedPreferences prefs = await _getPreferences();
    final String? raw = prefs.getString(userProfileKey);
    if (raw == null || raw.isEmpty) {
      return UserProfile.defaultProfile;
    }

    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProfile.fromJson(decoded);
      }
      return UserProfile.defaultProfile;
    } catch (_) {
      return UserProfile.defaultProfile;
    }
  }

  /// Persists [profile] locally via [SharedPreferences].
  Future<void> saveUserProfile(UserProfile profile) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.setString(userProfileKey, jsonEncode(profile.toJson()));
  }

  /// Returns the persisted [StreakState], or seeds a 12-day default anchored to
  /// yesterday so watching a video today extends the streak to 13 days.
  Future<StreakState> getStreakState({
    int dailyGoalVideos = 1,
    DateTime? now,
  }) async {
    final SharedPreferences prefs = await _getPreferences();
    final String? raw = prefs.getString(streakStateKey);
    if (raw == null || raw.isEmpty) {
      return StreakState.seededDefault(now: now).normalizedForToday(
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
        );
      }
    } catch (_) {
      // Fallback to seeded default below.
    }

    return StreakState.seededDefault(now: now).normalizedForToday(
      dailyGoalVideos: dailyGoalVideos,
      now: now,
    );
  }

  /// Persists [streakState] locally via [SharedPreferences].
  Future<void> saveStreakState(StreakState streakState) async {
    final SharedPreferences prefs = await _getPreferences();
    await prefs.setString(streakStateKey, jsonEncode(streakState.toJson()));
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
