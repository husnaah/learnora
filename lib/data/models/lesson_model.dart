import 'package:flutter/foundation.dart';

/// Immutable data model representing a video lesson in Learnora.
///
/// Each lesson belongs to a category, carries video playback metadata
/// (`videoDurationSeconds`, `instructorName`, `instructorRole`, `rating`,
/// `thumbnailGradientColors`), and includes overview notes and takeaways.
@immutable
class Lesson {
  /// Creates an immutable [Lesson] instance.
  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.durationMinutes,
    required this.difficulty,
    required this.iconCodePoint,
    required this.content,
    required this.keyTakeaways,
    int? videoDurationSeconds,
    this.instructorName = 'Sarah Lin',
    this.instructorRole = 'Lead Instructor',
    this.rating = 4.9,
    this.thumbnailGradientColors = const <int>[0xFF4F46E5, 0xFF7C3AED],
    this.thumbnailUrl = '',
  }) : videoDurationSeconds = videoDurationSeconds ?? durationMinutes * 60;

  /// Creates a [Lesson] from a JSON map with safe null and type handling.
  factory Lesson.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTakeaways =
        json['keyTakeaways'] as List<dynamic>? ?? const <dynamic>[];
    final List<dynamic> rawColors =
        json['thumbnailGradientColors'] as List<dynamic>? ?? const <dynamic>[];
    final int minutes = (json['durationMinutes'] as num?)?.toInt() ?? 0;

    return Lesson(
      id: (json['id'] as String? ?? '').trim(),
      title: (json['title'] as String? ?? '').trim(),
      description: (json['description'] as String? ?? '').trim(),
      category: (json['category'] as String? ?? '').trim(),
      durationMinutes: minutes,
      difficulty: (json['difficulty'] as String? ?? 'Beginner').trim(),
      iconCodePoint: (json['iconCodePoint'] as num?)?.toInt() ?? 0xe873,
      content: (json['content'] as String? ?? '').trim(),
      keyTakeaways: List<String>.unmodifiable(
        rawTakeaways
            .where((dynamic item) => item != null)
            .map((dynamic item) => item.toString().trim())
            .where((String item) => item.isNotEmpty),
      ),
      videoDurationSeconds:
          (json['videoDurationSeconds'] as num?)?.toInt() ?? minutes * 60,
      instructorName:
          (json['instructorName'] as String? ?? 'Sarah Lin').trim(),
      instructorRole:
          (json['instructorRole'] as String? ?? 'Lead Instructor').trim(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      thumbnailGradientColors: rawColors.length >= 2
          ? List<int>.unmodifiable(
              rawColors.take(2).map((dynamic c) => (c as num).toInt()),
            )
          : const <int>[0xFF4F46E5, 0xFF7C3AED],
      thumbnailUrl: (json['thumbnailUrl'] as String? ?? '').trim(),
    );
  }

  /// Unique, stable identifier used for navigation and watch tracking.
  final String id;

  /// Concise video lesson title displayed in cards and player headers.
  final String title;

  /// Short summary describing what the learner will learn in this video.
  final String description;

  /// Subject track name (e.g., `UI/UX Design`, `Dart Programming`).
  final String category;

  /// Estimated duration in whole minutes.
  final int durationMinutes;

  /// Exact video length in seconds.
  final int videoDurationSeconds;

  /// Skill level label (`Beginner`, `Intermediate`, `Advanced`).
  final String difficulty;

  /// Material Icons code point representing this topic.
  final int iconCodePoint;

  /// Instructor full name.
  final String instructorName;

  /// Instructor title/role.
  final String instructorRole;

  /// Video course rating out of `5.0`.
  final double rating;

  /// Two ARGB color integers defining the video thumbnail fallback gradient.
  final List<int> thumbnailGradientColors;

  /// Realistic photography thumbnail URL for the video cover.
  final String thumbnailUrl;

  /// Overview notes accompanying the video.
  final String content;

  /// Focused bullet-point takeaways reinforcing the video's core concepts.
  final List<String> keyTakeaways;

  /// Formatted `MM:SS` video duration string (e.g., `10:24`).
  String get formattedDuration => formatSeconds(videoDurationSeconds);

  /// Formats any second count as `MM:SS`.
  static String formatSeconds(int totalSeconds) {
    final int safe = totalSeconds < 0 ? 0 : totalSeconds;
    final int mins = safe ~/ 60;
    final int secs = safe % 60;
    final String minStr = mins.toString().padLeft(2, '0');
    final String secStr = secs.toString().padLeft(2, '0');
    return '$minStr:$secStr';
  }

  /// Converts this [Lesson] into a JSON-serializable map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'durationMinutes': durationMinutes,
      'videoDurationSeconds': videoDurationSeconds,
      'difficulty': difficulty,
      'iconCodePoint': iconCodePoint,
      'instructorName': instructorName,
      'instructorRole': instructorRole,
      'rating': rating,
      'thumbnailGradientColors': List<int>.from(thumbnailGradientColors),
      'thumbnailUrl': thumbnailUrl,
      'content': content,
      'keyTakeaways': List<String>.from(keyTakeaways),
    };
  }

  /// Returns a copy of this [Lesson] with the specified fields updated.
  Lesson copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    int? durationMinutes,
    int? videoDurationSeconds,
    String? difficulty,
    int? iconCodePoint,
    String? instructorName,
    String? instructorRole,
    double? rating,
    List<int>? thumbnailGradientColors,
    String? thumbnailUrl,
    String? content,
    List<String>? keyTakeaways,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      videoDurationSeconds: videoDurationSeconds ?? this.videoDurationSeconds,
      difficulty: difficulty ?? this.difficulty,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      instructorName: instructorName ?? this.instructorName,
      instructorRole: instructorRole ?? this.instructorRole,
      rating: rating ?? this.rating,
      thumbnailGradientColors: thumbnailGradientColors != null
          ? List<int>.unmodifiable(thumbnailGradientColors)
          : this.thumbnailGradientColors,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      content: content ?? this.content,
      keyTakeaways: keyTakeaways != null
          ? List<String>.unmodifiable(keyTakeaways)
          : this.keyTakeaways,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lesson &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.category == category &&
        other.durationMinutes == durationMinutes &&
        other.videoDurationSeconds == videoDurationSeconds &&
        other.difficulty == difficulty &&
        other.iconCodePoint == iconCodePoint &&
        other.instructorName == instructorName &&
        other.instructorRole == instructorRole &&
        other.rating == rating &&
        listEquals(other.thumbnailGradientColors, thumbnailGradientColors) &&
        other.thumbnailUrl == thumbnailUrl &&
        other.content == content &&
        listEquals(other.keyTakeaways, keyTakeaways);
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        category,
        durationMinutes,
        videoDurationSeconds,
        difficulty,
        iconCodePoint,
        instructorName,
        instructorRole,
        rating,
        Object.hashAll(thumbnailGradientColors),
        thumbnailUrl,
        content,
        Object.hashAll(keyTakeaways),
      );

  @override
  String toString() => 'Lesson(id: $id, title: $title, category: $category)';
}
