import '../mock/lesson_data.dart';

/// Immutable learner profile used across the Home Top Bar, Daily Goal tracker,
/// and [EditProfileScreen].
class UserProfile {
  /// Creates a [UserProfile].
  const UserProfile({
    required this.fullName,
    required this.bio,
    required this.email,
    required this.dailyGoalVideos,
    required this.avatarUrl,
    this.avatarFilePath,
  });

  /// Curated studio portrait presets for one-tap avatar selection.
  static const List<String> studioAvatarPresets = <String>[
    LessonData.userAvatarUrl,
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=240&q=80',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=240&q=80',
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=240&q=80',
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=240&q=80',
  ];

  /// Default seeded learner profile.
  static const UserProfile defaultProfile = UserProfile(
    fullName: 'Maya Lin',
    bio: 'UI/UX & Flutter Enthusiast',
    email: 'maya.lin@learnora.app',
    dailyGoalVideos: 1,
    avatarUrl: LessonData.userAvatarUrl,
    avatarFilePath: null,
  );

  /// Default seeded profile for Guest Demo Mode sessions.
  static const UserProfile guestProfile = UserProfile(
    fullName: 'Guest Reviewer',
    bio: 'Exploring Learnora Demo',
    email: 'guest@learnora.app',
    dailyGoalVideos: 1,
    avatarUrl: LessonData.userAvatarUrl,
    avatarFilePath: null,
  );

  /// Learner's full name (e.g. `"Maya Lin"`).
  final String fullName;

  /// Learner's headline or role (e.g. `"UI/UX & Flutter Enthusiast"`).
  final String bio;

  /// Contact email address.
  final String email;

  /// Daily learning target in videos (`1`, `2`, or `3`).
  final int dailyGoalVideos;

  /// Optional local filesystem path picked via gallery or camera.
  final String? avatarFilePath;

  /// Remote studio portrait URL used when [avatarFilePath] is unset.
  final String avatarUrl;

  /// Short first name shown in the Home greeting (`"Welcome back, Maya"`).
  String get displayName {
    final String trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return 'Maya';
    }
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// One- or two-letter fallback monogram derived from [fullName].
  String get initials {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'M';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Creates a modified copy of this [UserProfile].
  UserProfile copyWith({
    String? fullName,
    String? bio,
    String? email,
    int? dailyGoalVideos,
    String? avatarFilePath,
    bool clearAvatarFilePath = false,
    String? avatarUrl,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      bio: bio ?? this.bio,
      email: email ?? this.email,
      dailyGoalVideos: (dailyGoalVideos ?? this.dailyGoalVideos).clamp(1, 3),
      avatarFilePath:
          clearAvatarFilePath ? null : (avatarFilePath ?? this.avatarFilePath),
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  /// Serializes this [UserProfile] into a JSON map for persistence.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'fullName': fullName,
      'bio': bio,
      'email': email,
      'dailyGoalVideos': dailyGoalVideos,
      'avatarFilePath': avatarFilePath,
      'avatarUrl': avatarUrl,
    };
  }

  /// Deserializes a [UserProfile] from a stored JSON map, safely falling back
  /// to [fallback] (or [defaultProfile]) for missing or malformed fields.
  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    UserProfile fallback = defaultProfile,
  }) {
    final String? rawName = json['fullName'] as String?;
    final String? rawBio = json['bio'] as String?;
    final String? rawEmail = json['email'] as String?;
    final dynamic rawGoal = json['dailyGoalVideos'];
    final String? rawFilePath = json['avatarFilePath'] as String?;
    final String? rawUrl = json['avatarUrl'] as String?;

    return UserProfile(
      fullName: (rawName != null && rawName.trim().isNotEmpty)
          ? rawName.trim()
          : fallback.fullName,
      bio: (rawBio != null && rawBio.trim().isNotEmpty)
          ? rawBio.trim()
          : fallback.bio,
      email: (rawEmail != null && rawEmail.trim().isNotEmpty)
          ? rawEmail.trim()
          : fallback.email,
      dailyGoalVideos:
          rawGoal is num ? rawGoal.toInt().clamp(1, 3) : fallback.dailyGoalVideos,
      avatarFilePath: (rawFilePath != null && rawFilePath.trim().isNotEmpty)
          ? rawFilePath.trim()
          : null,
      avatarUrl: (rawUrl != null &&
              rawUrl.trim().isNotEmpty &&
              rawUrl.trim().startsWith('http'))
          ? rawUrl.trim()
          : fallback.avatarUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile &&
        other.fullName == fullName &&
        other.bio == bio &&
        other.email == email &&
        other.dailyGoalVideos == dailyGoalVideos &&
        other.avatarFilePath == avatarFilePath &&
        other.avatarUrl == avatarUrl;
  }

  @override
  int get hashCode => Object.hash(
        fullName,
        bio,
        email,
        dailyGoalVideos,
        avatarFilePath,
        avatarUrl,
      );
}
