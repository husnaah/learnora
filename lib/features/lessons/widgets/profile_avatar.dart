import 'package:flutter/material.dart';

import '../../../widgets/learnora_avatar.dart';

/// Backwards-compatible alias delegating to [LearnoraAvatar].
class ProfileAvatar extends StatelessWidget {
  /// Creates a [ProfileAvatar].
  const ProfileAvatar({
    super.key,
    required this.size,
    required this.avatarUrl,
    required this.initials,
    this.avatarFilePath,
    this.borderColor = const Color(0xFFE2E8F0),
    this.borderWidth = 1.5,
  });

  /// Outer diameter in logical pixels.
  final double size;

  /// Bundled asset path for the avatar.
  final String avatarUrl;

  /// Monogram fallback displayed if no file or asset is available.
  final String initials;

  /// Optional local file path selected from device gallery or camera.
  final String? avatarFilePath;

  /// Circular ring border color.
  final Color borderColor;

  /// Circular ring border thickness.
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return LearnoraAvatar(
      size: size,
      initials: initials,
      avatarFilePath: avatarFilePath,
      avatarUrl: avatarUrl,
      borderColor: borderColor,
      borderWidth: borderWidth,
    );
  }
}
