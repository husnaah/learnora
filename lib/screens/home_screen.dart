import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/mock/lesson_data.dart';
import '../data/models/lesson_model.dart';
import '../data/models/notification_model.dart';
import '../data/models/user_profile.dart';
import '../data/providers/connectivity_scope.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../features/lessons/widgets/category_pill_bar.dart';
import '../features/lessons/widgets/continue_learning_hero.dart';
import '../features/lessons/widgets/daily_streak_dialog.dart';
import '../features/lessons/widgets/empty_state_card.dart';
import '../features/lessons/widgets/illustrated_topic_card.dart';
import '../features/lessons/widgets/learnora_top_bar.dart';
import '../features/lessons/widgets/recommended_lesson_tile.dart';
import '../services/connectivity_service.dart';
import '../widgets/no_internet_view.dart';
import 'edit_profile_screen.dart';
import 'lesson_detail_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';

/// Compact, consumer-grade Video Learning Home Dashboard for Learnora.
class HomeScreen extends StatefulWidget {
  /// Creates the [HomeScreen].
  const HomeScreen({
    super.key,
    this.onCategorySelected,
    this.onSearchTap,
  });

  /// Called when a topic card or "View track" is tapped to open Explore.
  final ValueChanged<String>? onCategorySelected;

  /// Called when "See all" is tapped to jump to the Explore tab.
  final VoidCallback? onSearchTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final ValueNotifier<List<NotificationModel>> _notificationsNotifier;
  final GlobalKey<LearnoraTopBarState> _topBarKey =
      GlobalKey<LearnoraTopBarState>();

  String _selectedPillCategory = LessonData.categoryUiUx;
  bool _isSearchActive = false;
  String _searchQuery = '';
  bool _syncedInitialNotification = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    )..forward();

    _notificationsNotifier = ValueNotifier<List<NotificationModel>>(
      const <NotificationModel>[
        NotificationModel(
          id: 'notif-1',
          title: 'Keep your 12-day streak going!',
          subtitle: 'Watch 1 video today to stay on track with your goal.',
          timeAgo: '2h ago',
          type: NotificationType.streak,
          isRead: false,
          isToday: true,
          targetLessonId: 'uiux-01',
        ),
        NotificationModel(
          id: 'notif-2',
          title: 'New video: Implicit Animations & Fluid Motion',
          subtitle: 'Elena Rostova added a new Flutter Development episode.',
          timeAgo: '5h ago',
          type: NotificationType.newVideo,
          isRead: false,
          isToday: true,
          targetLessonId: 'flutter-03',
        ),
        NotificationModel(
          id: 'notif-3',
          title: 'Dart Foundations milestone ready',
          subtitle: 'Review Sound Null Safety in Practice whenever you are ready.',
          timeAgo: 'Yesterday',
          type: NotificationType.milestone,
          isRead: true,
          isToday: false,
          targetLessonId: 'dart-01',
        ),
        NotificationModel(
          id: 'notif-4',
          title: 'Evening study reminder',
          subtitle: 'Ten focused minutes keeps architecture concepts sharp.',
          timeAgo: '2d ago',
          type: NotificationType.reminder,
          isRead: true,
          isToday: false,
          targetLessonId: 'fund-01',
        ),
      ],
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_syncedInitialNotification) {
      _syncedInitialNotification = true;
      _syncStreakNotification(LearningScope.read(context));
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _notificationsNotifier.dispose();
    super.dispose();
  }

  void _openLessonDetail(
    BuildContext context,
    Lesson lesson, {
    String? heroTag,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => LessonDetailScreen(
          lesson: lesson,
          heroTag: heroTag,
        ),
      ),
    );
  }

  void _syncStreakNotification(LearningProvider provider) {
    final List<NotificationModel> current = _notificationsNotifier.value;
    final int idx =
        current.indexWhere((NotificationModel n) => n.id == 'notif-1');
    if (idx < 0) return;

    final NotificationModel existing = current[idx];
    final int streakDays = provider.currentStreakDays;
    final bool goalDone = provider.todayGoalCompleted;
    final int remaining = provider.remainingTodayVideos;

    final String nextTitle = goalDone
        ? '🔥 $streakDays-day streak secured!'
        : 'Keep your $streakDays-day streak going!';
    final String nextSubtitle = goalDone
        ? "Today's goal is complete. Keep building your momentum."
        : 'Watch $remaining ${remaining == 1 ? 'video' : 'videos'} today to stay on track with your goal.';

    if (existing.title == nextTitle && existing.subtitle == nextSubtitle) {
      return;
    }

    final List<NotificationModel> updated = List<NotificationModel>.from(current);
    updated[idx] = existing.copyWith(
      title: nextTitle,
      subtitle: nextSubtitle,
    );
    _notificationsNotifier.value = updated;
  }

  void _openNotificationsScreen(
    BuildContext context,
    LearningProvider provider,
  ) {
    _syncStreakNotification(provider);
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (BuildContext _) => NotificationsScreen(
          notificationsNotifier: _notificationsNotifier,
        ),
      ),
    );
  }

  Future<void> _openEditProfileScreen(BuildContext context) async {
    final bool? updated = await Navigator.of(context).push<bool>(
      CupertinoPageRoute<bool>(
        builder: (BuildContext _) => const EditProfileScreen(),
      ),
    );
    if (!context.mounted || updated != true) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Profile updated'),
        ),
      );
  }

  Future<void> _handleExitGuestMode(BuildContext context) async {
    await LearningScope.read(context).signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      LoginScreen.fadeRoute(),
      (Route<dynamic> _) => false,
    );
  }

  Widget _staggeredSection({
    required int index,
    required Widget child,
  }) {
    final double start = (index * 60 / 580).clamp(0.0, 0.45);
    final double end = ((index * 60 + 400) / 580).clamp(0.0, 1.0);
    final Animation<double> animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutQuart),
    );

    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? animatedChild) {
          return Transform.translate(
            offset: Offset(0, 16.0 * (1.0 - animation.value)),
            child: animatedChild,
          );
        },
        child: child,
      ),
    );
  }

  Widget _staggeredTopicItem({
    required int index,
    required Widget child,
  }) {
    final double start = ((120 + index * 50) / 580).clamp(0.0, 0.55);
    final double end = ((320 + index * 50) / 580).clamp(0.0, 1.0);
    final Animation<double> animation = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(start, end, curve: Curves.easeOutQuart),
    );

    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? animatedChild) {
          return Transform.translate(
            offset: Offset(16.0 * (1.0 - animation.value), 0),
            child: animatedChild,
          );
        },
        child: child,
      ),
    );
  }

  List<Lesson> _recommendedForSelection(
    LearningProvider provider,
    Lesson? activeHeroLesson,
  ) {
    final String? excludedId = activeHeroLesson?.id;
    final List<Lesson> pending = provider.pendingLessons
        .where((Lesson l) => l.id != excludedId)
        .toList();

    final List<Lesson> pendingInCategory = pending
        .where((Lesson l) => l.category == _selectedPillCategory)
        .toList();
    if (pendingInCategory.isNotEmpty) {
      return pendingInCategory.take(3).toList();
    }

    if (pending.isNotEmpty) {
      return pending.take(3).toList();
    }

    return provider.lessons
        .where((Lesson l) => l.id != excludedId)
        .take(3)
        .toList();
  }

  int _episodeNumberInCategory(Lesson lesson) {
    final List<Lesson> track = LessonData.getByCategory(lesson.category);
    final int idx = track.indexWhere((Lesson l) => l.id == lesson.id);
    return idx >= 0 ? idx + 1 : 1;
  }

  List<ContinueWatchingItem> _continueWatchingItems(LearningProvider provider) {
    final List<Lesson> pending = provider.pendingLessons;
    if (pending.isEmpty) {
      return const <ContinueWatchingItem>[];
    }

    final List<Lesson> selected = <Lesson>[pending.first];
    final Set<String> usedCategories = <String>{pending.first.category};

    for (final String category in <String>[
      LessonData.categoryUiUx,
      LessonData.categoryDart,
      LessonData.categoryFlutter,
    ]) {
      if (selected.length >= 3) break;
      if (usedCategories.contains(category)) continue;
      final int idx = pending.indexWhere((Lesson l) => l.category == category);
      if (idx >= 0) {
        selected.add(pending[idx]);
        usedCategories.add(category);
      }
    }

    for (final Lesson lesson in pending) {
      if (selected.length >= 3) break;
      if (!selected.any((Lesson s) => s.id == lesson.id)) {
        selected.add(lesson);
      }
    }

    return selected
        .map(
          (Lesson lesson) => ContinueWatchingItem(
            lesson: lesson,
            episodeNumber: _episodeNumberInCategory(lesson),
            watchProgress: provider.watchProgressFor(lesson),
            timeBadge: provider.timeBadgeFor(lesson),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final LearningProvider learningProvider = LearningScope.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final UserProfile profile = learningProvider.userProfile;

    final List<ContinueWatchingItem> continueItems =
        _continueWatchingItems(learningProvider);
    final Lesson? nextLesson =
        continueItems.isEmpty ? null : continueItems.first.lesson;

    final List<Lesson> recommendedLessons =
        _recommendedForSelection(learningProvider, nextLesson);
    final List<String> categories = learningProvider.categories;

    final String trimmedQuery = _searchQuery.trim();
    final bool showLiveSearchResults =
        _isSearchActive && trimmedQuery.isNotEmpty;
    final ConnectivityService? connectivity = ConnectivityScope.maybeOf(context);
    final bool isOnline = connectivity?.isOnline ?? true;

    Widget buildTopBar() {
      return _staggeredSection(
        index: 0,
        child: Padding(
          padding: AppConstants.screenPadding,
          child: ValueListenableBuilder<List<NotificationModel>>(
            valueListenable: _notificationsNotifier,
            builder: (
              BuildContext context,
              List<NotificationModel> notifications,
              Widget? _,
            ) {
              final bool hasUnread = notifications.any(
                (NotificationModel n) => !n.isRead,
              );
              return LearnoraTopBar(
                key: _topBarKey,
                userGreeting: 'Welcome back, ${profile.displayName}',
                streakLabel: '🔥 ${learningProvider.currentStreakDays}d',
                avatarUrl: profile.avatarUrl,
                avatarFilePath: profile.avatarFilePath,
                avatarInitials: profile.initials,
                hasUnreadNotifications: hasUnread,
                onProfileTap: () => _openEditProfileScreen(context),
                onStreakTap: () => showDailyStreakDialog(
                  context,
                  learningProvider,
                ),
                onSearchModeChanged: (bool isSearching) {
                  setState(() {
                    _isSearchActive = isSearching;
                  });
                },
                onSearchChanged: (String query) {
                  setState(() {
                    _searchQuery = query;
                  });
                },
                onNotificationTap: () => _openNotificationsScreen(
                  context,
                  learningProvider,
                ),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: !isOnline
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: AppConstants.space12),
                  buildTopBar(),
                  Expanded(
                    child: NoInternetView(
                      onRefresh: connectivity == null
                          ? null
                          : () async {
                              final bool online = await connectivity.checkNow();
                              if (online) {
                                await learningProvider.loadProgress();
                              }
                              return online;
                            },
                    ),
                  ),
                ],
              )
            : RefreshIndicator(
                color: const Color(0xFF2563EB),
                backgroundColor: AppColors.surface,
                onRefresh: () => learningProvider.loadProgress(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                    top: AppConstants.space12,
                    bottom: AppConstants.space24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // 1. Compact Top Bar with Inline Expandable Search & Live Bell Badge
                      buildTopBar(),

                      const SizedBox(height: 16),

                      // 2. Smooth Crossfade: Live Search Results vs Home Dashboard Body
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeOutCubic,
                        child: showLiveSearchResults
                            ? _buildLiveSearchResults(
                                context: context,
                                query: trimmedQuery,
                                provider: learningProvider,
                                textTheme: textTheme,
                              )
                            : _buildDashboardBody(
                                context: context,
                                learningProvider: learningProvider,
                                textTheme: textTheme,
                                continueItems: continueItems,
                                categories: categories,
                                recommendedLessons: recommendedLessons,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLiveSearchResults({
    required BuildContext context,
    required String query,
    required LearningProvider provider,
    required TextTheme textTheme,
  }) {
    final String lowerQuery = query.toLowerCase();

    final List<Lesson> matchingLessons = provider.lessons.where((Lesson l) {
      return l.title.toLowerCase().contains(lowerQuery) ||
          l.category.toLowerCase().contains(lowerQuery) ||
          l.instructorName.toLowerCase().contains(lowerQuery);
    }).toList();

    final List<String> matchingTopics = provider.categories.where((String cat) {
      if (cat.toLowerCase().contains(lowerQuery)) {
        return true;
      }
      return matchingLessons.any((Lesson l) => l.category == cat);
    }).toList();

    if (matchingTopics.isEmpty && matchingLessons.isEmpty) {
      return Padding(
        key: ValueKey<String>('search_empty_$query'),
        padding: AppConstants.screenPadding,
        child: EmptyStateCard(
          icon: Icons.search_off_rounded,
          iconBackgroundColor: AppColors.subtleSurface,
          iconColor: AppColors.royalBlue,
          title: "No videos found for '$query'",
          message:
              'Try searching by video title, topic name, or instructor.',
          actionLabel: 'Clear search',
          onAction: () => _topBarKey.currentState?.clearSearchText(),
        ),
      );
    }

    return Padding(
      key: ValueKey<String>('search_results_$query'),
      padding: AppConstants.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (matchingTopics.isNotEmpty) ...<Widget>[
            Text(
              'Matching Topics',
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.midnightNavy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String topic in matchingTopics)
                  BouncyTap(
                    onTap: () => widget.onCategorySelected?.call(topic),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: AppColors.slateBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            topic,
                            style: AppTheme.metadataTextStyle.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.midnightNavy,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: AppColors.royalBlue,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          if (matchingLessons.isNotEmpty) ...<Widget>[
            Text(
              'Matching Videos (${matchingLessons.length})',
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.midnightNavy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < matchingLessons.length; i++) ...<Widget>[
              RecommendedLessonTile(
                lesson: matchingLessons[i],
                heroTagPrefix: 'home_search',
                watchProgress: provider.watchProgressFor(matchingLessons[i]),
                isCompleted: provider.isLessonCompleted(matchingLessons[i].id),
                isSaved: provider.isLessonSaved(matchingLessons[i].id),
                onToggleSaved: () =>
                    provider.toggleLessonSaved(matchingLessons[i].id),
                onTap: () => _openLessonDetail(
                  context,
                  matchingLessons[i],
                  heroTag: 'home_search_${matchingLessons[i].id}',
                ),
              ),
              if (i < matchingLessons.length - 1) const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDashboardBody({
    required BuildContext context,
    required LearningProvider learningProvider,
    required TextTheme textTheme,
    required List<ContinueWatchingItem> continueItems,
    required List<String> categories,
    required List<Lesson> recommendedLessons,
  }) {
    return Column(
      key: const ValueKey<String>('home_dashboard_body'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (learningProvider.isGuestMode) ...<Widget>[
          _staggeredSection(
            index: 1,
            child: Padding(
              padding: AppConstants.screenPadding,
              child: _GuestDemoBanner(
                onExitGuest: () => _handleExitGuestMode(context),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 2. Multi-Card Swipeable "Continue Watching" Video Hero Carousel
        _staggeredSection(
          index: 1,
          child: ContinueLearningHero(
            items: continueItems,
            totalLessons: learningProvider.totalLessons,
            watchedCount: learningProvider.completedLessonsCount,
            overallProgress: learningProvider.completionProgress,
            onResume: (Lesson lesson) => _openLessonDetail(
              context,
              lesson,
              heroTag: 'video_hero_${lesson.id}',
            ),
          ),
        ),

        const SizedBox(height: 18),

        // 3. Explore Topics + Inline Pills + Compact Illustrated Cards
        _staggeredSection(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: AppConstants.screenPadding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Explore Topics',
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          color: AppColors.midnightNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (widget.onSearchTap != null)
                      BouncyTap(
                        onTap: widget.onSearchTap,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'See all',
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.royalBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.royalBlue,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              CategoryPillBar(
                categories: categories,
                selectedCategory: _selectedPillCategory,
                onSelected: (String category) {
                  setState(() {
                    _selectedPillCategory = category;
                  });
                },
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: AppConstants.screenPadding,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int i = 0; i < categories.length; i++) ...<Widget>[
                      _staggeredTopicItem(
                        index: i,
                        child: _buildTopicCard(
                          category: categories[i],
                          provider: learningProvider,
                        ),
                      ),
                      if (i < categories.length - 1)
                        const SizedBox(width: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // 4. Recommended Video Lessons
        _staggeredSection(
          index: 3,
          child: Padding(
            padding: AppConstants.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Recommended Lessons',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          color: AppColors.midnightNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      onTap: () => widget.onCategorySelected
                          ?.call(_selectedPillCategory),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'View track',
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.royalBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppColors.royalBlue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: AppConstants.animationNormal,
                  switchInCurve: AppConstants.curveStandard,
                  switchOutCurve: AppConstants.curveStandard,
                  child: recommendedLessons.isEmpty
                      ? Container(
                          key: const ValueKey<String>('recommended_empty'),
                          width: double.infinity,
                          padding: AppConstants.cardContentPadding,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.slateBorder,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            learningProvider.totalLessons == 0
                                ? 'No video lessons available right now.'
                                : 'You have watched every video in the catalog!',
                            style: textTheme.bodyMedium,
                          ),
                        )
                      : Column(
                          key: ValueKey<String>(_selectedPillCategory),
                          children: <Widget>[
                            for (int i = 0;
                                i < recommendedLessons.length;
                                i++) ...<Widget>[
                              TweenAnimationBuilder<double>(
                                key: ValueKey<String>(
                                  'tile_${_selectedPillCategory}_${recommendedLessons[i].id}',
                                ),
                                tween: Tween<double>(begin: 0.0, end: 1.0),
                                duration: Duration(milliseconds: 240 + (i * 75)),
                                curve: Curves.easeOutCubic,
                                builder: (
                                  BuildContext context,
                                  double value,
                                  Widget? child,
                                ) {
                                  return Opacity(
                                    opacity: value,
                                    child: Transform.translate(
                                      offset: Offset(0, 12 * (1 - value)),
                                      child: child,
                                    ),
                                  );
                                },
                                child: RecommendedLessonTile(
                                  lesson: recommendedLessons[i],
                                  heroTagPrefix:
                                      'recommended_$_selectedPillCategory',
                                  watchProgress:
                                      learningProvider.watchProgressFor(
                                    recommendedLessons[i],
                                  ),
                                  isCompleted:
                                      learningProvider.isLessonCompleted(
                                    recommendedLessons[i].id,
                                  ),
                                  isSaved: learningProvider.isLessonSaved(
                                    recommendedLessons[i].id,
                                  ),
                                  onToggleSaved: () =>
                                      learningProvider.toggleLessonSaved(
                                    recommendedLessons[i].id,
                                  ),
                                  onTap: () => _openLessonDetail(
                                    context,
                                    recommendedLessons[i],
                                    heroTag:
                                        'recommended_${_selectedPillCategory}_${recommendedLessons[i].id}',
                                  ),
                                ),
                              ),
                              if (i < recommendedLessons.length - 1)
                                const SizedBox(height: 10),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopicCard({
    required String category,
    required LearningProvider provider,
  }) {
    final List<Lesson> categoryLessons = provider.lessons
        .where((Lesson lesson) => lesson.category == category)
        .toList();
    final int totalMinutes = categoryLessons.fold<int>(
      0,
      (int sum, Lesson lesson) => sum + lesson.durationMinutes,
    );
    final int completedCount = categoryLessons
        .where((Lesson lesson) => provider.isLessonCompleted(lesson.id))
        .length;

    return IllustratedTopicCard(
      category: category,
      lessonCount: categoryLessons.length,
      totalMinutes: totalMinutes,
      completedCount: completedCount,
      isHighlighted: _selectedPillCategory == category,
      onTap: () => widget.onCategorySelected?.call(category),
    );
  }
}

class _GuestDemoBanner extends StatelessWidget {
  const _GuestDemoBanner({required this.onExitGuest});

  final VoidCallback onExitGuest;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC7D2FE), width: 1),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 15,
              color: AppColors.royalBlue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Guest Demo Mode',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.midnightNavy,
                  ),
                ),
                Text(
                  'Sample progress active & saved locally',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.metadataTextStyle.copyWith(
                    fontSize: 11,
                    color: const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BouncyTap(
            onTap: onExitGuest,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.slateBorder, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.logout_rounded,
                    size: 13,
                    color: AppColors.royalBlue,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Exit Guest',
                    style: AppTheme.metadataTextStyle.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.royalBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
