/// Immutable snapshot of the learner's daily streak and Mon–Sun activity.
class StreakState {
  /// Creates a [StreakState].
  const StreakState({
    required this.currentStreakDays,
    required this.lastWatchedDate,
    required this.todayGoalCompleted,
    required this.videosWatchedToday,
    required this.activityDate,
    required this.weeklyActiveDays,
  });

  /// Consecutive days the learner has met their daily video goal.
  final int currentStreakDays;

  /// ISO-8601 calendar date (`YYYY-MM-DD`) of the most recent completed streak day.
  final String lastWatchedDate;

  /// Whether today's daily video goal has been completed.
  final bool todayGoalCompleted;

  /// Number of videos watched on [activityDate].
  final int videosWatchedToday;

  /// ISO-8601 calendar date (`YYYY-MM-DD`) corresponding to [videosWatchedToday].
  final String activityDate;

  /// Seven boolean flags ordered Monday (`0`) through Sunday (`6`).
  final List<bool> weeklyActiveDays;

  /// Formats [date] as a local `YYYY-MM-DD` ISO date string.
  static String isoDateFor(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Normalizes [date] to local midnight (`00:00:00`).
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Parses an ISO `YYYY-MM-DD` string into a local midnight [DateTime], or
  /// returns `null` if malformed.
  static DateTime? parseIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final List<String> parts = raw.trim().split('-');
    if (parts.length != 3) {
      return null;
    }
    final int? y = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    final int? d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) {
      return null;
    }
    return DateTime(y, m, d);
  }

  /// Creates the initial 12-day streak seeded to yesterday so watching a video
  /// today visibly extends the streak to 13 days.
  factory StreakState.seededDefault({
    DateTime? now,
    int initialStreakDays = 12,
  }) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    final DateTime yesterday = today.subtract(const Duration(days: 1));
    final int todayWeekdayIndex = (today.weekday - 1).clamp(0, 6);

    final List<bool> weekFlags = List<bool>.generate(
      7,
      (int index) => index < todayWeekdayIndex,
      growable: false,
    );

    return StreakState(
      currentStreakDays: initialStreakDays,
      lastWatchedDate: isoDateFor(yesterday),
      todayGoalCompleted: false,
      videosWatchedToday: 0,
      activityDate: isoDateFor(today),
      weeklyActiveDays: weekFlags,
    );
  }

  /// Creates the initial 5-day streak seeded for Guest Demo Mode sessions so
  /// completing a video today extends the guest streak to 6 days.
  factory StreakState.seededGuestDefault({DateTime? now}) {
    return StreakState.seededDefault(now: now, initialStreakDays: 5);
  }

  /// Normalizes persisted state against [now] (resetting daily watch counters
  /// when a new calendar day starts and synchronizing [todayGoalCompleted]).
  StreakState normalizedForToday({
    required int dailyGoalVideos,
    DateTime? now,
  }) {
    final DateTime today = dateOnly(now ?? DateTime.now());
    final String todayIso = isoDateFor(today);
    final bool sameActivityDay = activityDate == todayIso;
    final int safeGoal = dailyGoalVideos.clamp(1, 3);

    final int updatedTodayVideos = sameActivityDay ? videosWatchedToday : 0;
    final bool goalDone = updatedTodayVideos >= safeGoal;

    final List<bool> week = List<bool>.from(
      weeklyActiveDays.length == 7
          ? weeklyActiveDays
          : List<bool>.filled(7, false),
    );
    final int todayIdx = (today.weekday - 1).clamp(0, 6);
    if (sameActivityDay) {
      week[todayIdx] = goalDone;
    } else {
      // Clear today's flag on a fresh day; reset Mon..Sun if we rolled into a new week
      final DateTime? lastActivity = parseIsoDate(activityDate);
      if (lastActivity != null) {
        final int daysDiff = today.difference(lastActivity).inDays;
        final int lastIdx = (lastActivity.weekday - 1).clamp(0, 6);
        if (daysDiff >= 7 || todayIdx < lastIdx) {
          for (int i = 0; i < 7; i++) {
            week[i] = false;
          }
        }
      }
      week[todayIdx] = false;
    }

    return StreakState(
      currentStreakDays: currentStreakDays,
      lastWatchedDate: lastWatchedDate,
      todayGoalCompleted: goalDone,
      videosWatchedToday: updatedTodayVideos,
      activityDate: todayIso,
      weeklyActiveDays: List<bool>.unmodifiable(week),
    );
  }

  /// Creates a copy with updated fields.
  StreakState copyWith({
    int? currentStreakDays,
    String? lastWatchedDate,
    bool? todayGoalCompleted,
    int? videosWatchedToday,
    String? activityDate,
    List<bool>? weeklyActiveDays,
  }) {
    return StreakState(
      currentStreakDays: currentStreakDays ?? this.currentStreakDays,
      lastWatchedDate: lastWatchedDate ?? this.lastWatchedDate,
      todayGoalCompleted: todayGoalCompleted ?? this.todayGoalCompleted,
      videosWatchedToday: videosWatchedToday ?? this.videosWatchedToday,
      activityDate: activityDate ?? this.activityDate,
      weeklyActiveDays: List<bool>.unmodifiable(
        weeklyActiveDays ?? this.weeklyActiveDays,
      ),
    );
  }

  /// Serializes this [StreakState] into a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'currentStreakDays': currentStreakDays,
      'lastWatchedDate': lastWatchedDate,
      'todayGoalCompleted': todayGoalCompleted,
      'videosWatchedToday': videosWatchedToday,
      'activityDate': activityDate,
      'weeklyActiveDays': weeklyActiveDays,
    };
  }

  /// Deserializes a [StreakState] from JSON, normalizing to [now].
  factory StreakState.fromJson(
    Map<String, dynamic> json, {
    int dailyGoalVideos = 1,
    DateTime? now,
    int defaultStreakDays = 12,
  }) {
    final StreakState fallback = StreakState.seededDefault(
      now: now,
      initialStreakDays: defaultStreakDays,
    );
    final dynamic rawDays = json['currentStreakDays'];
    final String? rawLastWatched = json['lastWatchedDate'] as String?;
    final dynamic rawGoalCompleted = json['todayGoalCompleted'];
    final dynamic rawVideosToday = json['videosWatchedToday'];
    final String? rawActivityDate = json['activityDate'] as String?;
    final dynamic rawWeek = json['weeklyActiveDays'];

    List<bool> weekFlags = fallback.weeklyActiveDays;
    if (rawWeek is List<dynamic> && rawWeek.length == 7) {
      weekFlags = rawWeek.map((dynamic item) => item == true).toList();
    }

    final StreakState loaded = StreakState(
      currentStreakDays:
          rawDays is num ? rawDays.toInt().clamp(0, 9999) : defaultStreakDays,
      lastWatchedDate: (rawLastWatched != null && rawLastWatched.isNotEmpty)
          ? rawLastWatched
          : fallback.lastWatchedDate,
      todayGoalCompleted: rawGoalCompleted is bool ? rawGoalCompleted : false,
      videosWatchedToday:
          rawVideosToday is num ? rawVideosToday.toInt().clamp(0, 999) : 0,
      activityDate: (rawActivityDate != null && rawActivityDate.isNotEmpty)
          ? rawActivityDate
          : fallback.activityDate,
      weeklyActiveDays: List<bool>.unmodifiable(weekFlags),
    );

    return loaded.normalizedForToday(
      dailyGoalVideos: dailyGoalVideos,
      now: now,
    );
  }
}
