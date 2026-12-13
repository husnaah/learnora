import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/mock/lesson_data.dart';
import '../../../data/models/lesson_model.dart';
import 'bouncy_tap.dart';
import 'video_thumbnail_cover.dart';

/// Data bundle for a single card in the [ContinueLearningHero] carousel.
class ContinueWatchingItem {
  /// Creates a [ContinueWatchingItem].
  const ContinueWatchingItem({
    required this.lesson,
    required this.episodeNumber,
    required this.watchProgress,
    required this.timeBadge,
  });

  /// Video lesson featured on this card.
  final Lesson lesson;

  /// 1-based episode index within [lesson.category].
  final int episodeNumber;

  /// Normalized watch progress (`0.0` to `1.0`) for [lesson].
  final double watchProgress;

  /// Timestamp badge shown on the thumbnail (e.g. `"09:25 left"` or `"10:24"`).
  final String timeBadge;
}

/// Interactive multi-card swipeable "Continue Watching" carousel (`PageView`)
/// featuring multi-stop directional gradients, subtle glass light blooms,
/// a 1px specular border, and animated pagination dots.
class ContinueLearningHero extends StatefulWidget {
  /// Creates a [ContinueLearningHero].
  const ContinueLearningHero({
    super.key,
    required this.items,
    required this.totalLessons,
    required this.watchedCount,
    required this.overallProgress,
    required this.onResume,
  });

  /// Up to three distinct course videos featured in the carousel.
  final List<ContinueWatchingItem> items;

  /// Total number of video lessons in the catalog.
  final int totalLessons;

  /// Actual number of watched videos.
  final int watchedCount;

  /// Normalized overall watched progress (`0.0` to `1.0`).
  final double overallProgress;

  /// Callback invoked when a carousel card is tapped.
  final ValueChanged<Lesson> onResume;

  @override
  State<ContinueLearningHero> createState() => _ContinueLearningHeroState();
}

class _ContinueLearningHeroState extends State<ContinueLearningHero> {
  static const int _kVirtualCenter = 3000;

  late final PageController _pageController;
  int _currentVirtualPage = _kVirtualCenter;
  int _currentRealIndex = 0;

  Timer? _autoOrbitTimer;
  Timer? _resumeOrbitTimer;
  bool _isUserTouching = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _kVirtualCenter,
      viewportFraction: 0.90,
    );
    _startAutoOrbit();
  }

  @override
  void didUpdateWidget(covariant ContinueLearningHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.isNotEmpty) {
      _currentRealIndex =
          ((_currentVirtualPage % widget.items.length) + widget.items.length) %
              widget.items.length;
    } else {
      _currentRealIndex = 0;
    }

    if (widget.items.length > 1 &&
        !_isUserTouching &&
        _autoOrbitTimer == null &&
        _resumeOrbitTimer == null) {
      _startAutoOrbit();
    } else if (widget.items.length <= 1) {
      _stopAutoOrbit();
    }
  }

  void _startAutoOrbit() {
    _autoOrbitTimer?.cancel();
    if (widget.items.length <= 1 || _isUserTouching) {
      _autoOrbitTimer = null;
      return;
    }
    _autoOrbitTimer = Timer.periodic(
      const Duration(seconds: 5),
      (Timer _) {
        if (!mounted ||
            _isUserTouching ||
            widget.items.length <= 1 ||
            !_pageController.hasClients) {
          return;
        }
        _pageController.nextPage(
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeInOutCubic,
        );
      },
    );
  }

  void _stopAutoOrbit() {
    _autoOrbitTimer?.cancel();
    _autoOrbitTimer = null;
    _resumeOrbitTimer?.cancel();
    _resumeOrbitTimer = null;
  }

  void _pauseAutoOrbitOnTouch() {
    _isUserTouching = true;
    _stopAutoOrbit();
  }

  void _scheduleAutoOrbitResume() {
    _isUserTouching = false;
    _resumeOrbitTimer?.cancel();
    if (widget.items.length <= 1) return;
    _resumeOrbitTimer = Timer(const Duration(seconds: 3), () {
      _resumeOrbitTimer = null;
      if (!mounted || _isUserTouching) return;
      _startAutoOrbit();
    });
  }

  void _animateToRealIndex(int targetRealIndex) {
    final int count = widget.items.length;
    if (!_pageController.hasClients || count <= 1) return;
    final int currentReal =
        ((_currentVirtualPage % count) + count) % count;
    int delta = targetRealIndex - currentReal;
    if (delta > count / 2) {
      delta -= count;
    } else if (delta < -count / 2) {
      delta += count;
    }
    _pageController.animateToPage(
      _currentVirtualPage + delta,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _stopAutoOrbit();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    const BorderRadius cardRadius = BorderRadius.all(Radius.circular(22));

    if (widget.totalLessons == 0) {
      return Padding(
        padding: AppConstants.screenPadding,
        child: Container(
          key: const ValueKey<String>('empty_video_catalog'),
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: cardRadius,
            border: Border.all(color: AppColors.slateBorder, width: 1),
          ),
          child: Text(
            'No video lessons available yet.',
            style: textTheme.titleSmall,
          ),
        ),
      );
    }

    if (widget.items.isEmpty) {
      return Padding(
        padding: AppConstants.screenPadding,
        child: _AllCaughtUpHeroCard(
          totalLessons: widget.totalLessons,
        ),
      );
    }

    final int itemCount = widget.items.length;
    if (itemCount == 1) {
      final ContinueWatchingItem singleItem = widget.items.first;
      return Padding(
        padding: AppConstants.screenPadding,
        child: _ContinueWatchingCard(
          virtualIndex: 0,
          enableHero: true,
          item: singleItem,
          palette: _HeroCardPalette.forLesson(singleItem.lesson, 0),
          totalLessons: widget.totalLessons,
          watchedCount: widget.watchedCount,
          overallProgress: widget.overallProgress,
          onTap: () => widget.onResume(singleItem.lesson),
        ),
      );
    }

    final int activeRealIndex =
        ((_currentRealIndex % itemCount) + itemCount) % itemCount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Listener(
          onPointerDown: (PointerDownEvent _) => _pauseAutoOrbitOnTouch(),
          onPointerUp: (PointerUpEvent _) => _scheduleAutoOrbitResume(),
          onPointerCancel: (PointerCancelEvent _) =>
              _scheduleAutoOrbitResume(),
          child: SizedBox(
            height: 142,
            child: PageView.builder(
              controller: _pageController,
              clipBehavior: Clip.none,
              onPageChanged: (int virtualIndex) {
                setState(() {
                  _currentVirtualPage = virtualIndex;
                  _currentRealIndex =
                      ((virtualIndex % itemCount) + itemCount) % itemCount;
                });
              },
              itemBuilder: (BuildContext context, int virtualIndex) {
                final int realIndex =
                    ((virtualIndex % itemCount) + itemCount) % itemCount;
                final ContinueWatchingItem item = widget.items[realIndex];
                final _HeroCardPalette palette =
                    _HeroCardPalette.forLesson(item.lesson, realIndex);

                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (BuildContext context, Widget? child) {
                    double scale = 1.0;
                    if (_pageController.hasClients &&
                        _pageController.position.haveDimensions) {
                      final double page = _pageController.page ??
                          _currentVirtualPage.toDouble();
                      final double delta =
                          (page - virtualIndex).abs().clamp(0.0, 1.0);
                      scale = 1.0 - (delta * 0.04);
                    } else {
                      scale = virtualIndex == _currentVirtualPage ? 1.0 : 0.96;
                    }

                    return Transform.scale(
                      scale: scale,
                      alignment: Alignment.center,
                      child: child,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _ContinueWatchingCard(
                      virtualIndex: virtualIndex,
                      enableHero: virtualIndex == _currentVirtualPage,
                      item: item,
                      palette: palette,
                      totalLessons: widget.totalLessons,
                      watchedCount: widget.watchedCount,
                      overallProgress: widget.overallProgress,
                      onTap: () => widget.onResume(item.lesson),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(itemCount, (int i) {
            final bool isActive = i == activeRealIndex;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _animateToRealIndex(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                margin: EdgeInsets.only(right: i == itemCount - 1 ? 0 : 6),
                width: isActive ? 20 : 5,
                height: 5,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ContinueWatchingCard extends StatelessWidget {
  const _ContinueWatchingCard({
    required this.virtualIndex,
    required this.enableHero,
    required this.item,
    required this.palette,
    required this.totalLessons,
    required this.watchedCount,
    required this.overallProgress,
    required this.onTap,
  });

  final int virtualIndex;
  final bool enableHero;
  final ContinueWatchingItem item;
  final _HeroCardPalette palette;
  final int totalLessons;
  final int watchedCount;
  final double overallProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String epLabel = item.episodeNumber.toString().padLeft(2, '0');
    const BorderRadius cardRadius = BorderRadius.all(Radius.circular(22));

    return BouncyTap(
      key: ValueKey<String>('hero_card_${virtualIndex}_${item.lesson.id}'),
      onTap: onTap,
      child: Container(
        height: 142,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: cardRadius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.glowColor,
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: cardRadius,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: palette.gradient),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // Top-right soft radial glass light bloom
                Positioned(
                  top: -36,
                  right: -28,
                  child: IgnorePointer(
                    child: Container(
                      width: 132,
                      height: 132,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            Colors.white.withValues(alpha: 0.14),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom-left soft radial glass light bloom
                Positioned(
                  bottom: -44,
                  left: -24,
                  child: IgnorePointer(
                    child: Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            Colors.white.withValues(alpha: 0.14),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Card Interior
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 114,
                        height: 104,
                        child: VideoThumbnailCover(
                          lesson: item.lesson,
                          heroTag:
                              enableHero ? 'video_hero_${item.lesson.id}' : null,
                          borderRadius: 14,
                          watchProgress: item.watchProgress,
                          solidWhitePlayButton: true,
                          playButtonSize: 36,
                          timestampBadge: item.timeBadge,
                          timestampFontWeight: FontWeight.w700,
                          timestampBottom: 8,
                          timestampRight: 6,
                          borderColor: Colors.white24,
                          progressBarColor: const Color(0xFFFF0033),
                          alwaysShowProgressBar: true,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${item.lesson.category.toUpperCase()} • EP $epLabel',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.metadataTextStyle.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.45,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.lesson.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.22,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'by ${item.lesson.instructorName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.80),
                                  ),
                                ),
                              ],
                            ),
                            _WatchProgressStrip(
                              watchedCount: watchedCount,
                              totalCount: totalLessons,
                              progress: overallProgress,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Crisp 1px top/edge glass specular highlight
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: cardRadius,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllCaughtUpHeroCard extends StatelessWidget {
  const _AllCaughtUpHeroCard({required this.totalLessons});

  final int totalLessons;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    const BorderRadius cardRadius = BorderRadius.all(Radius.circular(22));
    final _HeroCardPalette palette = _HeroCardPalette.uiUx;

    return Container(
      key: const ValueKey<String>('all_watched'),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 142),
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.glowColor,
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: cardRadius,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: palette.gradient,
            borderRadius: cardRadius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF1D4ED8),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'All caught up!',
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'You watched all $totalLessons video lessons.',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _WatchProgressStrip(
                watchedCount: totalLessons,
                totalCount: totalLessons,
                progress: 1.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCardPalette {
  const _HeroCardPalette({
    required this.gradient,
    required this.glowColor,
  });

  final LinearGradient gradient;
  final Color glowColor;

  // Card 1 (UI/UX Design): Deep midnight indigo -> royal-sapphire -> electric iris
  static const _HeroCardPalette uiUx = _HeroCardPalette(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFF1E1B4B),
        Color(0xFF2563EB),
        Color(0xFF4F46E5),
      ],
      stops: <double>[0.0, 0.58, 1.0],
    ),
    glowColor: Color(0x332563EB),
  );

  // Card 2 (Dart Programming): Deep ocean slate -> rich cyan-blue
  static const _HeroCardPalette dart = _HeroCardPalette(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFF0F172A),
        Color(0xFF0284C7),
        Color(0xFF2563EB),
      ],
      stops: <double>[0.0, 0.58, 1.0],
    ),
    glowColor: Color(0x330284C7),
  );

  // Card 3 (Flutter Development): Deep violet-indigo -> luminous amethyst-blue
  static const _HeroCardPalette flutter = _HeroCardPalette(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFF2E1065),
        Color(0xFF4338CA),
        Color(0xFF6366F1),
      ],
      stops: <double>[0.0, 0.58, 1.0],
    ),
    glowColor: Color(0x334338CA),
  );

  static _HeroCardPalette forLesson(Lesson lesson, int index) {
    switch (lesson.category) {
      case LessonData.categoryUiUx:
        return uiUx;
      case LessonData.categoryDart:
        return dart;
      case LessonData.categoryFlutter:
        return flutter;
      default:
        const List<_HeroCardPalette> cycle = <_HeroCardPalette>[
          uiUx,
          dart,
          flutter,
        ];
        return cycle[index % cycle.length];
    }
  }
}

class _WatchProgressStrip extends StatelessWidget {
  const _WatchProgressStrip({
    required this.watchedCount,
    required this.totalCount,
    required this.progress,
  });

  final int watchedCount;
  final int totalCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double animatedValue, Widget? _) {
        final int percent = (animatedValue * 100).round();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '$watchedCount of $totalCount videos watched • $percent%',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.metadataTextStyle.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.90),
              ),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: animatedValue,
              minHeight: 5,
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(100),
            ),
          ],
        );
      },
    );
  }
}
