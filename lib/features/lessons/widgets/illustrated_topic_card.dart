import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/mock/lesson_data.dart';
import '../../../widgets/learnora_thumbnail.dart';
import 'bouncy_tap.dart';

/// Expressive topic card displaying a realistic `92px`-tall 16:9 course cover
/// photo with a floating favorite heart button, track title, video count &
/// duration, watched ratio, arrow cue, and bottom progress bar.
class IllustratedTopicCard extends StatefulWidget {
  /// Creates an [IllustratedTopicCard].
  const IllustratedTopicCard({
    super.key,
    required this.category,
    required this.lessonCount,
    required this.totalMinutes,
    required this.completedCount,
    required this.onTap,
    this.isHighlighted = false,
  });

  /// Official category name (e.g., `UI/UX Design`).
  final String category;

  /// Actual number of videos in this category.
  final int lessonCount;

  /// Actual sum of video durations in minutes for this category.
  final int totalMinutes;

  /// Actual number of watched videos in this category.
  final int completedCount;

  /// Whether this card matches the active pill selection.
  final bool isHighlighted;

  /// Invoked when the learner taps the topic card.
  final VoidCallback onTap;

  @override
  State<IllustratedTopicCard> createState() => _IllustratedTopicCardState();
}

class _IllustratedTopicCardState extends State<IllustratedTopicCard>
    with SingleTickerProviderStateMixin {
  bool _isBookmarked = false;
  late final AnimationController _heartController;
  late final Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _heartScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.32)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.32, end: 0.92)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.92, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 25,
      ),
    ]).animate(_heartController);
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _toggleBookmark() {
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
    _heartController.forward(from: 0.0);
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) {
      return '${minutes}m';
    }
    final int hours = minutes ~/ 60;
    final int rem = minutes % 60;
    return rem == 0 ? '${hours}h' : '${hours}h ${rem}m';
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String videoLabel = widget.lessonCount == 1
        ? '1 video'
        : '${widget.lessonCount} videos';
    final String durationLabel = _formatDuration(widget.totalMinutes);
    final String coverUrl =
        LessonData.topicCoverUrlForCategory(widget.category);

    return BouncyTap(
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: widget.isHighlighted ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: AppConstants.animationFast,
          curve: Curves.easeOutCubic,
          width: 172,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // 16:9 Course Cover Photo + Floating 28x28 Favorite Heart
              SizedBox(
                height: 92,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      LearnoraThumbnail(
                        imageUrl: coverUrl,
                        alignment: Alignment.topCenter,
                        borderRadius: 14,
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: BouncyTap(
                          onTap: _toggleBookmark,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.95),
                              shape: BoxShape.circle,
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: AppColors.cardShadow,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ScaleTransition(
                              scale: _heartScale,
                              child: Icon(
                                _isBookmarked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 15,
                                color: _isBookmarked
                                    ? AppColors.coralAccent
                                    : AppColors.slate700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  color: AppColors.midnightNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$videoLabel • $durationLabel',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.metadataTextStyle.copyWith(
                  fontSize: 11.5,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      '${widget.completedCount}/${widget.lessonCount} watched',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.metadataTextStyle.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: widget.completedCount > 0
                            ? AppColors.onSuccessBackground
                            : AppColors.royalBlue,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: AppColors.midnightNavy,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  end: widget.lessonCount == 0
                      ? 0.0
                      : (widget.completedCount / widget.lessonCount)
                          .clamp(0.0, 1.0),
                ),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double value, Widget? _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 4,
                    color: widget.completedCount >= widget.lessonCount &&
                            widget.lessonCount > 0
                        ? AppColors.success
                        : AppColors.royalBlue,
                    backgroundColor: AppColors.subtleSurface,
                    borderRadius: BorderRadius.circular(100),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
