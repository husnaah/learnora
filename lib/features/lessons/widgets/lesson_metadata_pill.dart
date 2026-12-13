import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

/// Compact editorial pill used to display lesson metadata such as category,
/// difficulty, duration, or completion status.
class LessonMetadataPill extends StatelessWidget {
  /// Creates a [LessonMetadataPill].
  const LessonMetadataPill({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor = AppColors.subtleSurface,
    this.foregroundColor = AppColors.secondaryText,
  });

  /// Highlighted indigo-on-lavender variant for categories and active tags.
  const LessonMetadataPill.accent({
    super.key,
    required this.label,
    this.icon,
  })  : backgroundColor = AppColors.accentLavender,
        foregroundColor = AppColors.primaryIndigo;

  /// Emerald completion badge variant.
  const LessonMetadataPill.success({
    super.key,
    required this.label,
    this.icon = Icons.check_circle_rounded,
  })  : backgroundColor = AppColors.successBackground,
        foregroundColor = AppColors.onSuccessBackground;

  /// Text label shown inside the pill.
  final String label;

  /// Optional leading icon rendered at `14dp`.
  final IconData? icon;

  /// Pill fill color.
  final Color backgroundColor;

  /// Text and icon color.
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppConstants.pillBorderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.space12,
          vertical: AppConstants.space4 + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 14, color: foregroundColor),
              const SizedBox(width: AppConstants.space4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.metadataTextStyle.copyWith(
                  color: foregroundColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
