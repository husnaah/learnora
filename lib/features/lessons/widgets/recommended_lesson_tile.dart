import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/lesson_model.dart';
import 'bouncy_tap.dart';
import 'video_thumbnail_cover.dart';

/// Sleek horizontal video lesson card (`padding: 10`, `borderRadius: 16`)
/// with a `104x66` realistic 16:9 photo thumbnail, timestamp pill, bold
/// 2-line title, category subtitle, gold star rating, and circular `36x36`
/// outline bookmark button.
class RecommendedLessonTile extends StatelessWidget {
  /// Creates a [RecommendedLessonTile].
  const RecommendedLessonTile({
    super.key,
    required this.lesson,
    required this.onTap,
    this.watchProgress = 0.0,
    this.isCompleted = false,
    this.isSaved = false,
    this.onToggleSaved,
    this.heroTagPrefix = 'recommended_thumb',
  });

  /// Video lesson displayed in this card.
  final Lesson lesson;

  /// Callback invoked when tapped.
  final VoidCallback onTap;

  /// Normalized watch progress (`0.0` to `1.0`).
  final double watchProgress;

  /// Whether this video is marked watched.
  final bool isCompleted;

  /// Whether this video is bookmarked/saved.
  final bool isSaved;

  /// Optional callback for toggling saved status.
  final VoidCallback? onToggleSaved;

  /// Prefix for unique Hero tags across screens.
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BouncyTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slateBorder, width: 1),
          boxShadow: AppConstants.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Left: 104x66 realistic 16:9 video thumbnail + timestamp
            SizedBox(
              width: 104,
              height: 66,
              child: VideoThumbnailCover(
                lesson: lesson,
                heroTag: '${heroTagPrefix}_${lesson.id}',
                borderRadius: 12,
                watchProgress: watchProgress,
                isWatched: isCompleted,
                showPlayButton: false,
                timestampBadge: lesson.formattedDuration,
              ),
            ),
            const SizedBox(width: 12),

            // Middle: Bold 2-line title, category subtitle, gold star rating
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontSize: 14,
                      color: AppColors.midnightNavy,
                      fontWeight: FontWeight.w700,
                      height: 1.24,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lesson.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.metadataTextStyle.copyWith(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        lesson.rating.toStringAsFixed(1),
                        style: AppTheme.metadataTextStyle.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.midnightNavy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Right: Clean circular outline bookmark button (36x36) or watched check
            if (isCompleted)
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.successBackground,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: AppColors.onSuccessBackground,
                ),
              )
            else if (onToggleSaved != null)
              BouncyTap(
                onTap: onToggleSaved,
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.slateBorder, width: 1),
                  ),
                  child: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                    color: isSaved
                        ? AppColors.royalBlue
                        : AppColors.slate700,
                  ),
                ),
              )
            else
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.slateBorder, width: 1),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.slate700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
