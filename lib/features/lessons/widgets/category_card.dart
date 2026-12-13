import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

/// Interactive pastel category card displaying a subject track, distinctive icon,
/// subtle decorative accent, and actual lesson count.
class CategoryCard extends StatefulWidget {
  /// Creates a [CategoryCard].
  const CategoryCard({
    super.key,
    required this.category,
    required this.lessonCount,
    required this.icon,
    required this.onTap,
    this.backgroundColor = AppColors.pastelIndigo,
    this.iconColor = AppColors.primaryIndigo,
  });

  /// Display name of the learning category.
  final String category;

  /// Actual number of lessons belonging to [category].
  final int lessonCount;

  /// Representative Material icon for [category].
  final IconData icon;

  /// Callback invoked when the learner taps this category card.
  final VoidCallback onTap;

  /// Soft pastel fill for the category card surface.
  final Color backgroundColor;

  /// Accent color for the category icon.
  final Color iconColor;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String countLabel = widget.lessonCount == 1
        ? '1 lesson'
        : '${widget.lessonCount} lessons';

    return AnimatedScale(
      scale: _isPressed ? AppConstants.cardPressScale : 1.0,
      duration: AppConstants.animationFast,
      curve: AppConstants.curveStandard,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: AppConstants.cardBorderRadius,
          border: Border.all(
            color: widget.iconColor.withValues(alpha: 0.12),
            width: AppConstants.borderWidth,
          ),
          boxShadow: AppConstants.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: AppConstants.cardBorderRadius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => _setPressed(true),
              onTapCancel: () => _setPressed(false),
              onTapUp: (_) => _setPressed(false),
              borderRadius: AppConstants.cardBorderRadius,
              child: Stack(
                children: <Widget>[
                  Positioned(
                    top: -18,
                    right: -18,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.iconColor.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Padding(
                    padding: AppConstants.cardContentPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppConstants.chipBorderRadius,
                                boxShadow: AppConstants.cardShadow,
                              ),
                              child: Icon(
                                widget.icon,
                                color: widget.iconColor,
                                size: AppConstants.iconSizeMedium,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: widget.iconColor.withValues(alpha: 0.72),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.space16),
                        Text(
                          widget.category,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppConstants.space4),
                        Text(
                          countLabel,
                          style: AppTheme.metadataTextStyle.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
