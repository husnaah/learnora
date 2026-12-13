import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/mock/lesson_data.dart';
import '../data/models/lesson_model.dart';
import '../data/providers/connectivity_scope.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../features/lessons/widgets/empty_state_card.dart';
import '../features/lessons/widgets/recommended_lesson_tile.dart';
import '../features/lessons/widgets/video_thumbnail_cover.dart';
import '../widgets/no_internet_view.dart';
import 'lesson_detail_screen.dart';

/// Displays the learner's active Watching queue and Saved video bookmarks,
/// synchronized live with [LearningProvider].
class MyLearningScreen extends StatefulWidget {
  /// Creates the [MyLearningScreen].
  const MyLearningScreen({super.key});

  @override
  State<MyLearningScreen> createState() => _MyLearningScreenState();
}

class _MyLearningScreenState extends State<MyLearningScreen> {
  int _activeTabIndex = 0;

  void _openLessonDetail(
    BuildContext context,
    Lesson lesson, {
    String? heroTag,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) =>
            LessonDetailScreen(lesson: lesson, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LearningProvider learningProvider = LearningScope.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    final List<Lesson> watchingLessons = learningProvider.watchingLessons;
    final List<Lesson> savedLessons = learningProvider.savedLessons;

    final bool showingWatching = _activeTabIndex == 0;
    final List<Lesson> activeLessons = showingWatching
        ? watchingLessons
        : savedLessons;

    final Lesson? featuredVideo = watchingLessons.isEmpty
        ? null
        : watchingLessons.first;
    final bool isOnline = ConnectivityScope.maybeOf(context)?.isOnline ?? true;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: !isOnline
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.screenHorizontalPadding,
                      AppConstants.space16,
                      AppConstants.screenHorizontalPadding,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'My Learning',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.midnightNavy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Resume active video tracks or revisit your saved videos.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Expanded(child: NoInternetView()),
                ],
              )
            : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.screenHorizontalPadding,
            AppConstants.space16,
            AppConstants.screenHorizontalPadding,
            AppConstants.space24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'My Learning',
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.midnightNavy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Resume active video tracks or revisit your saved videos.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.space16),

              // Segmented Toggle: Watching (N) / Saved (N)
              _SegmentedSwitch(
                selectedIndex: _activeTabIndex,
                watchingCount: watchingLessons.length,
                savedCount: savedLessons.length,
                onTabSelected: (int index) {
                  if (index == _activeTabIndex) return;
                  setState(() {
                    _activeTabIndex = index;
                  });
                },
              ),

              const SizedBox(height: AppConstants.space16),

              AnimatedSwitcher(
                duration: AppConstants.animationNormal,
                switchInCurve: AppConstants.curveStandard,
                switchOutCurve: AppConstants.curveStandard,
                child: activeLessons.isEmpty
                    ? _buildEmptyState(
                        showingWatching: showingWatching,
                        totalLessons: learningProvider.totalLessons,
                      )
                    : Column(
                        key: ValueKey<bool>(showingWatching),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (showingWatching &&
                              featuredVideo != null) ...<Widget>[
                            _ActiveCourseSpotlightCard(
                              lesson: featuredVideo,
                              provider: learningProvider,
                              onResume: () => _openLessonDetail(
                                context,
                                featuredVideo,
                                heroTag: 'mylearning_spot_${featuredVideo.id}',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Up Next in Queue',
                              style: textTheme.titleMedium?.copyWith(
                                color: AppColors.midnightNavy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          for (
                            int i = 0;
                            i < activeLessons.length;
                            i++
                          ) ...<Widget>[
                            RecommendedLessonTile(
                              lesson: activeLessons[i],
                              heroTagPrefix: showingWatching
                                  ? 'mylearning_watching'
                                  : 'mylearning_saved',
                              watchProgress: learningProvider.watchProgressFor(
                                activeLessons[i],
                              ),
                              isCompleted: learningProvider.isLessonCompleted(
                                activeLessons[i].id,
                              ),
                              isSaved: learningProvider.isLessonSaved(
                                activeLessons[i].id,
                              ),
                              onToggleSaved: () => learningProvider
                                  .toggleLessonSaved(activeLessons[i].id),
                              onTap: () => _openLessonDetail(
                                context,
                                activeLessons[i],
                                heroTag:
                                    '${showingWatching ? 'mylearning_watching' : 'mylearning_saved'}_${activeLessons[i].id}',
                              ),
                            ),
                            if (i < activeLessons.length - 1)
                              const SizedBox(height: 10),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required bool showingWatching,
    required int totalLessons,
  }) {
    if (showingWatching) {
      if (totalLessons == 0) {
        return const EmptyStateCard(
          key: ValueKey<String>('empty_catalog_watching'),
          icon: Icons.ondemand_video_rounded,
          title: 'No videos available',
          message: 'Video courses will appear here once loaded.',
        );
      }
      return EmptyStateCard(
        key: const ValueKey<String>('empty_watching'),
        icon: Icons.verified_rounded,
        iconBackgroundColor: AppColors.successBackground,
        iconColor: AppColors.onSuccessBackground,
        title: 'All videos watched!',
        message:
            'You have watched all $totalLessons video lessons. Use Explore to rewatch any episode.',
      );
    }

    return const EmptyStateCard(
      key: ValueKey<String>('empty_saved'),
      icon: Icons.bookmark_border_rounded,
      title: 'No saved videos yet',
      message: 'Tap the bookmark icon on any video lesson to save it here for quick access.',
    );
  }
}

class _ActiveCourseSpotlightCard extends StatelessWidget {
  const _ActiveCourseSpotlightCard({
    required this.lesson,
    required this.provider,
    required this.onResume,
  });

  final Lesson lesson;
  final LearningProvider provider;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Lesson> track = LessonData.getByCategory(lesson.category);
    final int watchedInTrack = provider.watchedCountForCategory(
      lesson.category,
    );
    final double trackProgress = track.isEmpty
        ? 0.0
        : watchedInTrack / track.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder, width: 1),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 96,
                height: 60,
                child: VideoThumbnailCover(
                  lesson: lesson,
                  heroTag: 'mylearning_spot_${lesson.id}',
                  borderRadius: 12,
                  watchProgress: provider.watchProgressFor(lesson),
                  isWatched: provider.isLessonCompleted(lesson.id),
                  playButtonSize: 28,
                  timestampBadge: provider.timeBadgeFor(lesson),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      lesson.category.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.metadataTextStyle.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryIndigo,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      lesson.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.midnightNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$watchedInTrack of ${track.length} videos watched',
                      style: AppTheme.metadataTextStyle.copyWith(
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: trackProgress.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 6,
                color: AppColors.royalBlue,
                backgroundColor: AppColors.subtleSurface,
                borderRadius: BorderRadius.circular(100),
              );
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: BouncyTap(
              onTap: onResume,
              child: ElevatedButton.icon(
                onPressed: onResume,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Resume Video'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedSwitch extends StatelessWidget {
  const _SegmentedSwitch({
    required this.selectedIndex,
    required this.watchingCount,
    required this.savedCount,
    required this.onTabSelected,
  });

  final int selectedIndex;
  final int watchingCount;
  final int savedCount;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.subtleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorder, width: 1),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SegmentButton(
              label: 'Watching ($watchingCount)',
              isSelected: selectedIndex == 0,
              onTap: () => onTabSelected(0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentButton(
              label: 'Saved ($savedCount)',
              isSelected: selectedIndex == 1,
              onTap: () => onTabSelected(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected ? AppConstants.cardShadow : const <BoxShadow>[],
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.metadataTextStyle.copyWith(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AppColors.midnightNavy
                  : AppColors.secondaryText,
            ),
          ),
        ),
      ),
    );
  }
}
