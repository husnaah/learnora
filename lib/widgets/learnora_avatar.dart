import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/providers/connectivity_scope.dart';
import 'learnora_shimmer.dart';

/// Circular user and instructor avatar widget prioritizing locally picked
/// files, then disk-cached portrait photography (`CachedNetworkImage`) with a
/// smooth circular [LearnoraShimmer] placeholder and a `#2563EB` -> `#4F46E5`
/// monogram circle fallback on error.
class LearnoraAvatar extends StatelessWidget {
  /// Creates a [LearnoraAvatar].
  const LearnoraAvatar({
    super.key,
    required this.size,
    required this.initials,
    this.avatarFilePath,
    this.avatarUrl,
    this.borderColor = const Color(0xFFE2E8F0),
    this.borderWidth = 1.5,
  });

  /// Outer diameter in logical pixels.
  final double size;

  /// Bold fallback initials (e.g., `"ML"` or `"SL"`).
  final String initials;

  /// Optional user-selected local file path from gallery or camera.
  final String? avatarFilePath;

  /// Realistic portrait URL (or optional `assets/` path).
  final String? avatarUrl;

  /// Circular ring border color.
  final Color borderColor;

  /// Circular ring border thickness.
  final double borderWidth;

  /// Extracts crisp uppercase initials (up to 2 letters) from [fullName].
  static String initialsFromName(String fullName) {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'L';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Widget monogramFallback = Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF2563EB), Color(0xFF4F46E5)],
        ),
      ),
      child: Text(
        initials,
        style: textTheme.titleSmall?.copyWith(
          color: AppColors.onPrimary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );

    Widget buildPortraitOrFallback() {
      final String url = (avatarUrl ?? '').trim();
      if (url.isEmpty) {
        return monogramFallback;
      }

      if (url.startsWith('assets/')) {
        return Image.asset(
          url,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          errorBuilder: (BuildContext _, Object _, StackTrace? _) =>
              monogramFallback,
        );
      }

      final int epoch = ConnectivityScope.maybeOf(context)?.recoveryEpoch ?? 0;

      return CachedNetworkImage(
        key: ValueKey<String>('${url}_$epoch'),
        imageUrl: url,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        fadeInDuration: const Duration(milliseconds: 240),
        fadeOutDuration: const Duration(milliseconds: 120),
        fadeInCurve: Curves.easeOutCubic,
        placeholder: (BuildContext _, String _) => LearnoraShimmer(
          width: size,
          height: size,
          isCircle: true,
        ),
        errorWidget: (BuildContext _, String _, Object _) => monogramFallback,
      );
    }

    final String? localPath = avatarFilePath;
    final bool hasExistingLocalFile = !kIsWeb &&
        localPath != null &&
        localPath.trim().isNotEmpty &&
        File(localPath).existsSync();

    final Widget content = hasExistingLocalFile
        ? Image.file(
            File(localPath),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (
              BuildContext _,
              Object _,
              StackTrace? _,
            ) =>
                buildPortraitOrFallback(),
          )
        : (kIsWeb && localPath != null && localPath.trim().isNotEmpty)
            ? Image.network(
                localPath,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (
                  BuildContext _,
                  Object _,
                  StackTrace? _,
                ) =>
                    buildPortraitOrFallback(),
              )
            : buildPortraitOrFallback();

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(borderWidth > 1.5 ? 2 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipOval(child: content),
    );
  }
}
