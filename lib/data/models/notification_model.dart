import 'package:flutter/foundation.dart';

/// Category of an in-app notification item.
enum NotificationType {
  streak,
  newVideo,
  milestone,
  reminder,
}

/// Immutable notification model for Learnora's [NotificationsScreen].
@immutable
class NotificationModel {
  /// Creates a [NotificationModel].
  const NotificationModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.type,
    this.isRead = false,
    this.isToday = true,
    this.targetLessonId,
  });

  /// Unique identifier used for list keys and dismissals.
  final String id;

  /// Concise notification headline.
  final String title;

  /// Supporting context line.
  final String subtitle;

  /// Relative time label (e.g. `"2h ago"`).
  final String timeAgo;

  /// Semantic notification category determining icon badge styling.
  final NotificationType type;

  /// Whether the user has read this notification.
  final bool isRead;

  /// Whether this item belongs in the `"Today"` group (otherwise `"Earlier"`).
  final bool isToday;

  /// Optional [Lesson.id] opened when tapping the notification.
  final String? targetLessonId;

  /// Returns a copy with updated [title], [subtitle], or [isRead].
  NotificationModel copyWith({
    String? title,
    String? subtitle,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      timeAgo: timeAgo,
      type: type,
      isRead: isRead ?? this.isRead,
      isToday: isToday,
      targetLessonId: targetLessonId,
    );
  }
}
