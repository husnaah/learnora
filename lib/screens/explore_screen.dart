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
import '../features/lessons/widgets/category_pill_bar.dart';
import '../features/lessons/widgets/empty_state_card.dart';
import '../features/lessons/widgets/video_thumbnail_cover.dart';
import '../widgets/no_internet_view.dart';
import 'lesson_detail_screen.dart';

/// Video course discovery screen with live search, category chips, difficulty
/// filters, and a 2-column grid of illustrated video cards.
class ExploreScreen extends StatefulWidget {
  /// Creates the [ExploreScreen].
  const ExploreScreen({
    super.key,
    this.selectedCategory,
    this.categorySelectionVersion = 0,
  });

  /// Optional category pre-selected from Home navigation.
  final String? selectedCategory;

  /// Incremented by [MainShell] when Home selects a topic.
  final int categorySelectionVersion;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const String _allFilter = 'All';

  late final TextEditingController _searchController;
  late String _selectedCategory;
  String _selectedDifficulty = _allFilter;
  String _searchQuery = '';

  static const List<String> _difficultyOptions = <String>[
    _allFilter,
    LessonData.difficultyBeginner,
    LessonData.difficultyIntermediate,
    LessonData.difficultyAdvanced,
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _selectedCategory = widget.selectedCategory ?? _allFilter;
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.categorySelectionVersion != oldWidget.categorySelectionVersion) {
      _selectedCategory = widget.selectedCategory ?? _allFilter;
      _selectedDifficulty = _allFilter;
      _searchQuery = '';
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters {
    return _searchQuery.trim().isNotEmpty ||
        _selectedCategory != _allFilter ||
        _selectedDifficulty != _allFilter;
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = _allFilter;
      _selectedDifficulty = _allFilter;
    });
  }

  void _openLessonDetail(BuildContext context, Lesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => LessonDetailScreen(
          lesson: lesson,
          heroTag:
              'explore_thumb_${_selectedCategory}_${_selectedDifficulty}_${lesson.id}',
        ),
      ),
    );
  }

  List<Lesson> _filterLessons(List<Lesson> lessons) {
    final String normalizedQuery = _searchQuery.trim().toLowerCase();

    return lessons.where((Lesson lesson) {
      final bool matchesCategory = _selectedCategory == _allFilter ||
          lesson.category == _selectedCategory;
      if (!matchesCategory) {
        return false;
      }

      final bool matchesDifficulty = _selectedDifficulty == _allFilter ||
          lesson.difficulty == _selectedDifficulty;
      if (!matchesDifficulty) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      return lesson.title.toLowerCase().contains(normalizedQuery) ||
          lesson.description.toLowerCase().contains(normalizedQuery) ||
          lesson.instructorName.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final LearningProvider learningProvider = LearningScope.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    final List<String> categoryOptions = <String>[
      _allFilter,
      ...learningProvider.categories,
    ];
    final List<Lesson> filteredLessons =
        _filterLessons(learningProvider.lessons);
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
                          'Explore Lessons',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.midnightNavy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Discover bite-sized video lessons across every track.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Expanded(child: NoInternetView()),
                ],
              )
            : SingleChildScrollView(
          padding: const EdgeInsets.only(
            top: AppConstants.space16,
            bottom: AppConstants.space24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // 1. Header & Search Bar
              Padding(
                padding: AppConstants.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Explore Lessons',
                      style: textTheme.headlineMedium?.copyWith(
                        color: AppColors.midnightNavy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Discover bite-sized video lessons across every track.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppConstants.space16),
                    TextField(
                      controller: _searchController,
                      onChanged: (String value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search videos, topics, or instructors...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: _clearSearch,
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.space16),

              // 2. Category Chips
              CategoryPillBar(
                categories: categoryOptions,
                selectedCategory: _selectedCategory,
                onSelected: (String value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),

              const SizedBox(height: 10),

              // 3. Difficulty Chips
              CategoryPillBar(
                categories: _difficultyOptions,
                selectedCategory: _selectedDifficulty,
                onSelected: (String value) {
                  setState(() {
                    _selectedDifficulty = value;
                  });
                },
              ),

              const SizedBox(height: AppConstants.space16),

              // 4. Count + 2-Column Video Grid
              Padding(
                padding: AppConstants.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            filteredLessons.length == 1
                                ? '1 lesson'
                                : '${filteredLessons.length} lessons',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                        if (_hasActiveFilters)
                          TextButton(
                            onPressed: _clearAllFilters,
                            child: const Text('Reset filters'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AnimatedSwitcher(
                      duration: AppConstants.animationNormal,
                      switchInCurve: AppConstants.curveStandard,
                      switchOutCurve: AppConstants.curveStandard,
                      child: filteredLessons.isEmpty
                          ? EmptyStateCard(
                              key: const ValueKey<String>('explore_empty'),
                              icon: Icons.search_off_rounded,
                              iconBackgroundColor: AppColors.subtleSurface,
                              iconColor: AppColors.primaryIndigo,
                              title: 'No matching lessons',
                              message:
                                  'No video lessons match your current search or filters.',
                              actionLabel:
                                  _hasActiveFilters ? 'Clear Filters' : null,
                              onAction:
                                  _hasActiveFilters ? _clearAllFilters : null,
                            )
                          : _buildTwoColumnVideoGrid(
                              lessons: filteredLessons,
                              provider: learningProvider,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTwoColumnVideoGrid({
    required List<Lesson> lessons,
    required LearningProvider provider,
  }) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < lessons.length; i += 2) {
      final Lesson first = lessons[i];
      final Lesson? second = i + 1 < lessons.length ? lessons[i + 1] : null;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _ExploreVideoGridCard(
                  lesson: first,
                  heroTag:
                      'explore_thumb_${_selectedCategory}_${_selectedDifficulty}_${first.id}',
                  isWatched: provider.isLessonCompleted(first.id),
                  watchProgress: provider.watchProgressFor(first),
                  isSaved: provider.isLessonSaved(first.id),
                  onToggleSaved: () => provider.toggleLessonSaved(first.id),
                  onTap: () => _openLessonDetail(context, first),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: second != null
                    ? _ExploreVideoGridCard(
                        lesson: second,
                        heroTag:
                            'explore_thumb_${_selectedCategory}_${_selectedDifficulty}_${second.id}',
                        isWatched: provider.isLessonCompleted(second.id),
                        watchProgress: provider.watchProgressFor(second),
                        isSaved: provider.isLessonSaved(second.id),
                        onToggleSaved: () =>
                            provider.toggleLessonSaved(second.id),
                        onTap: () => _openLessonDetail(context, second),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < lessons.length) {
        rows.add(const SizedBox(height: 12));
      }
    }

    return Column(
      key: ValueKey<String>(
        'grid_${_selectedCategory}_$_selectedDifficulty',
      ),
      children: rows,
    );
  }
}

class _ExploreVideoGridCard extends StatelessWidget {
  const _ExploreVideoGridCard({
    required this.lesson,
    required this.heroTag,
    required this.isWatched,
    required this.watchProgress,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onTap,
  });

  final Lesson lesson;
  final String heroTag;
  final bool isWatched;
  final double watchProgress;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isInProgress = !isWatched && watchProgress > 0.0;

    return BouncyTap(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.slateBorder, width: 1),
          boxShadow: AppConstants.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // 16:9 Illustrated Video Thumbnail
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    VideoThumbnailCover(
                      lesson: lesson,
                      heroTag: heroTag,
                      borderRadius: 0,
                      watchProgress: watchProgress,
                      isWatched: isWatched,
                      playButtonSize: 32,
                      timestampBadge: lesson.formattedDuration,
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: BouncyTap(
                        onTap: onToggleSaved,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 14,
                            color: isSaved
                                ? AppColors.primaryIndigo
                                : AppColors.slate700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            lesson.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.midnightNavy,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lesson.instructorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.metadataTextStyle.copyWith(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isWatched
                                    ? AppColors.successBackground
                                    : isInProgress
                                        ? AppColors.accentLavender
                                        : AppColors.subtleSurface,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                isWatched
                                    ? 'Watched'
                                    : isInProgress
                                        ? 'In Progress'
                                        : '${lesson.durationMinutes}m',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.metadataTextStyle.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: isWatched
                                      ? AppColors.onSuccessBackground
                                      : isInProgress
                                          ? AppColors.primaryIndigo
                                          : AppColors.slate700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                lesson.rating.toStringAsFixed(1),
                                style: AppTheme.metadataTextStyle.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.midnightNavy,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
