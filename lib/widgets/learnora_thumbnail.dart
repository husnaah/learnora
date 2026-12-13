import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../data/providers/connectivity_scope.dart';
import 'learnora_shimmer.dart';

/// Unified disk-cached photo thumbnail widget for Learnora video cards, topic
/// covers, hero banners, and the video player stage.
///
/// Displays a smooth diagonal [LearnoraShimmer] wave while downloading,
/// caches images to disk via `CachedNetworkImage`, crossfades images in over
/// `240ms`, and renders a clean tinted fallback on error.
class LearnoraThumbnail extends StatelessWidget {
  /// Creates a [LearnoraThumbnail].
  const LearnoraThumbnail({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
    this.borderRadius = 0,
    this.fallbackIcon = Icons.play_circle_outline_rounded,
  });

  /// High-resolution landscape photo URL.
  final String imageUrl;

  /// How the photo should be inscribed into the box.
  final BoxFit fit;

  /// Framing alignment (`Alignment.topCenter` keeps faces & laptops well framed).
  final AlignmentGeometry alignment;

  /// Corner radius forwarded to [LearnoraShimmer] so loading matches final shape.
  final double borderRadius;

  /// Subtle icon shown inside the soft fallback if an image fails to load.
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final String url = imageUrl.trim();
    if (url.isEmpty) {
      return _buildCleanFallback();
    }

    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        alignment: alignment,
        errorBuilder: (BuildContext _, Object _, StackTrace? _) =>
            _buildCleanFallback(),
      );
    }

    final int epoch = ConnectivityScope.maybeOf(context)?.recoveryEpoch ?? 0;

    return CachedNetworkImage(
      key: ValueKey<String>('${url}_$epoch'),
      imageUrl: url,
      fit: fit,
      alignment: alignment is Alignment ? alignment as Alignment : Alignment.topCenter,
      fadeInDuration: const Duration(milliseconds: 240),
      fadeOutDuration: const Duration(milliseconds: 120),
      fadeInCurve: Curves.easeOutCubic,
      placeholder: (BuildContext _, String _) =>
          LearnoraShimmer(borderRadius: borderRadius),
      errorWidget: (BuildContext _, String _, Object _) => _buildCleanFallback(),
    );
  }

  Widget _buildCleanFallback() {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius:
            borderRadius > 0 ? BorderRadius.circular(borderRadius) : null,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          size: 24,
          color: AppColors.royalBlue.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
