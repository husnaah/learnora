import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

/// Sleek compact single-row progress strip showing actual completed and total
/// lesson counts, an animated rounded linear bar, and a percentage pill badge.
class OverallProgressCard extends StatelessWidget {
  /// Creates an [OverallProgressCard].
  const OverallProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
    required this.percentage,
  });

  /// Number of lessons completed.
  final int completedCount;

  /// Total number of lessons in the curriculum.
  final int totalCount;

  /// Normalized progress value between `0.0` and `1.0`.
  final double progress;

  /// Completion percentage between `0.0` and `100.0`.
  final double percentage;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isComplete = totalCount > 0 && completedCount >= totalCount;
    final Color barColor =
        isComplete ? AppColors.success : AppColors.royalBlue;
    final Color badgeBg =
        isComplete ? AppColors.successBackground : const Color(0xFFEFF6FF);
    final Color badgeFg =
        isComplete ? AppColors.onSuccessBackground : AppColors.royalBlue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.cardPadding,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder, width: 1),
        boxShadow: AppConstants.cardShadow,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double animatedProgress, Widget? _) {
          final int displayedPercent =
              totalCount == 0 ? 0 : (animatedProgress * 100).round();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '$completedCount of $totalCount lessons completed',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.midnightNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.space8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        '$displayedPercent%',
                        style: AppTheme.metadataTextStyle.copyWith(
                          color: badgeFg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: animatedProgress,
                color: barColor,
                backgroundColor: const Color(0xFFEFF6FF),
                minHeight: 8,
                borderRadius: BorderRadius.circular(100),
              ),
            ],
          );
        },
      ),
    );
  }
}
