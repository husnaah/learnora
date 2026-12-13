import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/lesson_model.dart';
import '../../../widgets/learnora_thumbnail.dart';

/// Illustrated video thumbnail cover combining realistic course photography
/// with smooth fade-in loading, a subtle studio gradient fallback, optional
/// Hero transition, play button overlay, timestamp pill, and bottom watch bar.
class VideoThumbnailCover extends StatelessWidget {
  /// Creates a [VideoThumbnailCover].
  const VideoThumbnailCover({
    super.key,
    required this.lesson,
    this.heroTag,
    this.borderRadius = 12,
    this.watchProgress = 0.0,
    this.isWatched = false,
    this.showPlayButton = true,
    this.solidWhitePlayButton = false,
    this.playButtonSize = 32,
    this.timestampBadge,
    this.timestampFontWeight = FontWeight.w600,
    this.timestampBottom = 8,
    this.timestampRight = 8,
    this.borderColor,
    this.progressBarColor = const Color(0xFFFF0033),
    this.progressTrackColor = Colors.black45,
    this.alwaysShowProgressBar = true,
    this.showWatchedBadge = true,
  });

  /// Video lesson whose photography and fallback palette are rendered.
  final Lesson lesson;

  /// Optional Hero tag so tapping smoothly transitions into the video player.
  final String? heroTag;

  /// Corner radius for clipping the thumbnail.
  final double borderRadius;

  /// Normalized watch progress (`0.0` to `1.0`).
  final double watchProgress;

  /// Whether the video is completely watched.
  final bool isWatched;

  /// Whether to show the centered play button overlay.
  final bool showPlayButton;

  /// Uses a crisp solid white circular play button with a dark-blue triangle
  /// (`#1E3A8A`) when `true` (used on the Hero banner).
  final bool solidWhitePlayButton;

  /// Diameter of the centered play button circle.
  final double playButtonSize;

  /// Optional timestamp pill text (e.g. `"11:10"` or `"02:08 left"`).
  final String? timestampBadge;

  /// Font weight for [timestampBadge].
  final FontWeight timestampFontWeight;

  /// Bottom inset for [timestampBadge].
  final double timestampBottom;

  /// Right inset for [timestampBadge].
  final double timestampRight;

  /// Optional subtle border color drawn around the clipped thumbnail.
  final Color? borderColor;

  /// Fill color of the bottom watch-progress bar.
  final Color progressBarColor;

  /// Background track color of the bottom watch-progress bar.
  final Color progressTrackColor;

  /// Whether to render the bottom watch-progress track even when progress is 0.
  final bool alwaysShowProgressBar;

  /// Whether to display the `"Watched"` pill badge when `>= 90%` watched.
  final bool showWatchedBadge;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final bool effectiveWatched = isWatched || watchProgress >= 0.90;
    final double effectiveProgress = effectiveWatched && watchProgress <= 0.0
        ? 1.0
        : watchProgress.clamp(0.0, 1.0);
    final bool showProgressBar =
        alwaysShowProgressBar || effectiveProgress > 0.0;

    final Widget cover = ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          LearnoraThumbnail(
            imageUrl: lesson.thumbnailUrl,
            alignment: Alignment.topCenter,
            borderRadius: borderRadius,
          ),
          // Subtle bottom vignette for crisp badge contrast
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.30),
                ],
              ),
            ),
          ),
          if (showPlayButton)
            Center(
              child: Container(
                width: playButtonSize,
                height: playButtonSize,
                decoration: BoxDecoration(
                  color: solidWhitePlayButton
                      ? Colors.white
                      : Colors.black.withValues(alpha: 0.56),
                  shape: BoxShape.circle,
                  boxShadow: solidWhitePlayButton
                      ? <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: solidWhitePlayButton
                      ? const Color(0xFF1E3A8A)
                      : Colors.white,
                  size: playButtonSize * 0.62,
                ),
              ),
            ),
          if (timestampBadge != null && timestampBadge!.isNotEmpty)
            Positioned(
              left: 6,
              right: timestampRight,
              bottom: timestampBottom,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.74),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    timestampBadge!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: timestampFontWeight,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          if (showWatchedBadge && effectiveWatched)
            Positioned(
              top: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2.5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.check_rounded, color: Colors.white, size: 11),
                    SizedBox(width: 2.5),
                    Text(
                      'Watched',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (showProgressBar)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 3.5,
                child: LinearProgressIndicator(
                  value: effectiveProgress,
                  minHeight: 3.5,
                  color: effectiveWatched
                      ? AppColors.success
                      : progressBarColor,
                  backgroundColor: progressTrackColor,
                ),
              ),
            ),
          if (borderColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: borderColor!, width: 1),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (heroTag == null) {
      return cover;
    }

    return Hero(
      tag: heroTag!,
      child: Material(type: MaterialType.transparency, child: cover),
    );
  }
}
