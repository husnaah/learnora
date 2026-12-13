import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/lesson_model.dart';
import 'lesson_icon.dart';
import 'lesson_metadata_pill.dart';

/// Reusable tactile editorial card representing a single [Lesson].
///
/// Displays the lesson icon, title, category, duration, and completion
/// status while keeping layout safe on narrow mobile screens.
class LessonCard extends StatefulWidget {
  /// Creates a [LessonCard].
  const LessonCard({
    super.key,
    required this.lesson,
    required this.onTap,
    this.isCompleted = false,
  });

  /// Lesson data displayed by this card.
  final Lesson lesson;

  /// Callback invoked when the user taps the card.
  final VoidCallback onTap;

  /// Whether this lesson is currently marked completed.
  final bool isCompleted;

  @override
  State<LessonCard> createState() => _LessonCardState();
}

class _LessonCardState extends State<LessonCard> {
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
    final Lesson lesson = widget.lesson;

    return AnimatedScale(
      scale: _isPressed ? AppConstants.cardPressScale : 1.0,
      duration: AppConstants.animationFast,
      curve: AppConstants.curveStandard,
      child: DecoratedBox(
        decoration: AppTheme.standardCardDecoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapCancel: () => _setPressed(false),
            onTapUp: (_) => _setPressed(false),
            borderRadius: AppConstants.cardBorderRadius,
            child: Padding(
              padding: AppConstants.cardContentPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: widget.isCompleted
                          ? AppColors.successBackground
                          : AppColors.pastelIndigo,
                      borderRadius: AppConstants.chipBorderRadius,
                    ),
                    child: Icon(
                      resolveLessonIcon(lesson.iconCodePoint),
                      color: widget.isCompleted
                          ? AppColors.onSuccessBackground
                          : AppColors.primaryIndigo,
                      size: AppConstants.iconSizeMedium,
                    ),
                  ),
                  const SizedBox(width: AppConstants.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          lesson.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppConstants.space8),
                        Wrap(
                          spacing: AppConstants.space8,
                          runSpacing: AppConstants.space4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            LessonMetadataPill.accent(label: lesson.category),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 14,
                                  color: AppColors.tertiaryText,
                                ),
                                const SizedBox(width: AppConstants.space4),
                                Text(
                                  '${lesson.durationMinutes} min',
                                  style: AppTheme.metadataTextStyle,
                                ),
                              ],
                            ),
                            if (widget.isCompleted)
                              const LessonMetadataPill.success(
                                label: 'Completed',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.space8),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: widget.isCompleted
                          ? AppColors.successBackground
                          : AppColors.subtleSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isCompleted
                          ? Icons.check_rounded
                          : Icons.chevron_right_rounded,
                      color: widget.isCompleted
                          ? AppColors.onSuccessBackground
                          : AppColors.secondaryText,
                      size: AppConstants.iconSizeSmall,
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
