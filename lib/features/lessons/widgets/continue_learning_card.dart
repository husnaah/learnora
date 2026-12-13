import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/lesson_model.dart';
import 'lesson_icon.dart';

/// Featured hero card for the Home dashboard's "Continue Learning" section.
///
/// Renders a rich indigo-to-violet gradient card featuring the next pending
/// [Lesson], a tasteful abstract graphic, an animated circular progress ring
/// backed by actual curriculum progress, and a "Resume Lesson" action.
class ContinueLearningCard extends StatelessWidget {
  /// Creates a [ContinueLearningCard].
  const ContinueLearningCard({
    super.key,
    required this.nextLesson,
    required this.totalLessons,
    required this.completedLessons,
    required this.completionProgress,
    required this.onContinue,
  });

  /// First unfinished lesson, or `null` when all lessons are completed or none exist.
  final Lesson? nextLesson;

  /// Total number of lessons in the curriculum.
  final int totalLessons;

  /// Actual number of completed lessons.
  final int completedLessons;

  /// Normalized actual curriculum progress between `0.0` and `1.0`.
  final double completionProgress;

  /// Called with the selected [Lesson] when the user taps "Resume Lesson".
  final ValueChanged<Lesson> onContinue;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppConstants.animationNormal,
      switchInCurve: AppConstants.curveStandard,
      switchOutCurve: AppConstants.curveStandard,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (totalLessons == 0) {
      return Container(
        key: const ValueKey<String>('empty_catalog'),
        width: double.infinity,
        padding: AppConstants.heroCardContentPadding,
        decoration: AppTheme.heroCardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.subtleSurface,
                borderRadius: AppConstants.chipBorderRadius,
              ),
              child: const Icon(
                Icons.menu_book_outlined,
                color: AppColors.secondaryText,
                size: AppConstants.iconSizeMedium,
              ),
            ),
            const SizedBox(height: AppConstants.space16),
            Text('No lessons available', style: textTheme.titleLarge),
            const SizedBox(height: AppConstants.space8),
            Text(
              'Lessons will appear here as soon as your curriculum is loaded.',
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    final Lesson? lesson = nextLesson;
    if (lesson == null) {
      return Container(
        key: const ValueKey<String>('all_completed'),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: AppConstants.heroBorderRadius,
          boxShadow: AppConstants.heroShadow,
        ),
        child: ClipRRect(
          borderRadius: AppConstants.heroBorderRadius,
          child: Stack(
            children: <Widget>[
              const Positioned.fill(
                child: CustomPaint(
                  painter: _AbstractLearningGraphicPainter(),
                ),
              ),
              Padding(
                padding: AppConstants.heroCardContentPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: AppConstants.chipBorderRadius,
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: AppColors.onPrimary,
                            size: AppConstants.iconSizeLarge,
                          ),
                        ),
                        _HeroCircularProgress(
                          progress: 1.0,
                          label: '100%',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.space16),
                    Text(
                      'All caught up!',
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.space8),
                    Text(
                      'You have completed all $totalLessons lessons in your Learnora workbook. '
                      'Revisit any topic from Explore whenever you want a refresher.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: ValueKey<String>(lesson.id),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: AppConstants.heroBorderRadius,
        boxShadow: AppConstants.heroShadow,
      ),
      child: ClipRRect(
        borderRadius: AppConstants.heroBorderRadius,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(
              child: CustomPaint(
                painter: _AbstractLearningGraphicPainter(),
              ),
            ),
            Padding(
              padding: AppConstants.heroCardContentPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _FrostedHeroPill(
                              icon: resolveLessonIcon(lesson.iconCodePoint),
                              label: lesson.category,
                            ),
                            const SizedBox(height: AppConstants.space12),
                            Text(
                              lesson.title,
                              style: textTheme.headlineSmall?.copyWith(
                                color: AppColors.onPrimary,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppConstants.space12),
                      _HeroCircularProgress(
                        progress: completionProgress,
                        label: '${(completionProgress * 100).round()}%',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.space8),
                  Text(
                    lesson.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                    ),
                  ),
                  const SizedBox(height: AppConstants.space16),
                  Wrap(
                    spacing: AppConstants.space16,
                    runSpacing: AppConstants.space8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _HeroMetaItem(
                        icon: Icons.schedule_rounded,
                        label: '${lesson.durationMinutes} min',
                      ),
                      _HeroMetaItem(
                        icon: Icons.signal_cellular_alt_rounded,
                        label: lesson.difficulty,
                      ),
                      _HeroMetaItem(
                        icon: Icons.check_circle_outline_rounded,
                        label: '$completedLessons/$totalLessons done',
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.space20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => onContinue(lesson),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.primaryIndigo,
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Resume Lesson'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCircularProgress extends StatelessWidget {
  const _HeroCircularProgress({
    required this.progress,
    required this.label,
  });

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
      duration: AppConstants.progressAnimationDuration,
      curve: AppConstants.curveStandard,
      builder: (BuildContext context, double animatedValue, Widget? _) {
        final int percent = (animatedValue * 100).round();
        return SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  value: animatedValue,
                  strokeWidth: 5,
                  color: AppColors.onPrimary,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text(
                progress == 1.0 ? label : '$percent%',
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FrostedHeroPill extends StatelessWidget {
  const _FrostedHeroPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: AppConstants.pillBorderRadius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: AppConstants.borderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.space12,
          vertical: AppConstants.space4 + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 14, color: AppColors.onPrimary),
            const SizedBox(width: AppConstants.space4 + 2),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.metadataTextStyle.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMetaItem extends StatelessWidget {
  const _HeroMetaItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: 15,
          color: Colors.white.withValues(alpha: 0.85),
        ),
        const SizedBox(width: AppConstants.space4 + 1),
        Text(
          label,
          style: AppTheme.metadataTextStyle.copyWith(
            color: Colors.white.withValues(alpha: 0.92),
          ),
        ),
      ],
    );
  }
}

/// Draws subtle translucent geometric arcs and orbs behind the hero card
/// without competing with foreground typography.
class _AbstractLearningGraphicPainter extends CustomPainter {
  const _AbstractLearningGraphicPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint softOrbPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final Paint ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final Offset topRightCenter = Offset(size.width * 0.92, size.height * 0.14);
    canvas.drawCircle(topRightCenter, 72, softOrbPaint);
    canvas.drawCircle(topRightCenter, 102, ringPaint);

    final Offset bottomRightCenter =
        Offset(size.width * 0.78, size.height * 0.95);
    canvas.drawCircle(bottomRightCenter, 54, softOrbPaint);

    final Paint dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.70, size.height * 0.22),
      3.5,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.54),
      2.5,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
