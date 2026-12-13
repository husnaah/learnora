import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/mock/lesson_data.dart';
import '../data/models/lesson_model.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../features/lessons/widgets/video_thumbnail_cover.dart';
import '../widgets/learnora_avatar.dart';

/// Interactive Video Course Player & Playlist screen for a [Lesson].
///
/// Features a pinned 16:9 video stage with simulated timer playback, scrubbable
/// seekbar, playback speed selector (`1.0x`, `1.25x`, `1.5x`), ±10s skip controls,
/// automatic watch completion, and a tabbed Course Playlist / Overview section.
class LessonDetailScreen extends StatefulWidget {
  /// Creates a [LessonDetailScreen] starting at [lesson].
  const LessonDetailScreen({super.key, required this.lesson, this.heroTag});

  /// Initial video lesson to play.
  final Lesson lesson;

  /// Optional Hero tag matching the tapped thumbnail.
  final String? heroTag;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  static const List<double> _speedOptions = <double>[1.0, 1.25, 1.5];

  late Lesson _activeLesson;
  int _currentSeconds = 0;
  bool _isPlaying = false;
  int _speedIndex = 0;
  int _activeTabIndex = 0; // 0 = Course Playlist, 1 = Overview & Resources
  bool _initializedFromProvider = false;
  Timer? _playbackTimer;
  Timer? _upNextTimer;
  Lesson? _upNextEpisode;
  int _upNextSecondsLeft = 0;
  LearningProvider? _providerRef;

  double get _playbackSpeed => _speedOptions[_speedIndex];

  @override
  void initState() {
    super.initState();
    _activeLesson = widget.lesson;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _providerRef = LearningScope.read(context);
    if (!_initializedFromProvider) {
      _initializedFromProvider = true;
      final int savedSeconds = _providerRef!.watchedSecondsFor(
        _activeLesson.id,
      );
      // Resume from saved position if partially watched; replay from 00:00 if finished.
      _currentSeconds = savedSeconds >= _activeLesson.videoDurationSeconds
          ? 0
          : savedSeconds;
    }
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _upNextTimer?.cancel();
    // Persist exact watch position safely on exit.
    final LearningProvider? provider = _providerRef;
    if (provider != null && _currentSeconds > 0) {
      provider.updateWatchProgress(_activeLesson.id, _currentSeconds);
    }
    super.dispose();
  }

  void _startTimer() {
    _playbackTimer?.cancel();
    final int intervalMs = (1000 / _playbackSpeed).round();
    _playbackTimer = Timer.periodic(
      Duration(milliseconds: intervalMs),
      (Timer _) => _onPlaybackTick(),
    );
  }

  Lesson? _nextEpisodeInPlaylist() {
    final List<Lesson> playlist = LessonData.getByCategory(
      _activeLesson.category,
    );
    final int currentIndex = playlist.indexWhere(
      (Lesson l) => l.id == _activeLesson.id,
    );
    if (currentIndex < 0 || currentIndex + 1 >= playlist.length) {
      return null;
    }
    return playlist[currentIndex + 1];
  }

  void _cancelUpNext() {
    _upNextTimer?.cancel();
    _upNextTimer = null;
    if (_upNextEpisode != null || _upNextSecondsLeft > 0) {
      setState(() {
        _upNextEpisode = null;
        _upNextSecondsLeft = 0;
      });
    }
  }

  void _startUpNextCountdown() {
    final Lesson? nextEpisode = _nextEpisodeInPlaylist();
    if (nextEpisode == null) return;

    _upNextTimer?.cancel();
    setState(() {
      _upNextEpisode = nextEpisode;
      _upNextSecondsLeft = 3;
    });

    _upNextTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_upNextSecondsLeft <= 1) {
        timer.cancel();
        final Lesson target = nextEpisode;
        _upNextTimer = null;
        _upNextEpisode = null;
        _upNextSecondsLeft = 0;
        _selectEpisode(target);
      } else {
        setState(() {
          _upNextSecondsLeft -= 1;
        });
      }
    });
  }

  void _onPlaybackTick() {
    if (!mounted || !_isPlaying) return;

    final int nextSecond = _currentSeconds + 1;
    if (nextSecond >= _activeLesson.videoDurationSeconds) {
      _playbackTimer?.cancel();
      setState(() {
        _currentSeconds = _activeLesson.videoDurationSeconds;
        _isPlaying = false;
      });
      HapticFeedback.mediumImpact();
      _syncWatchProgress(_activeLesson.videoDurationSeconds);
      _startUpNextCountdown();
      return;
    }

    setState(() {
      _currentSeconds = nextSecond;
    });
    _syncWatchProgress(nextSecond);
  }

  Future<void> _syncWatchProgress(int seconds) async {
    final LearningProvider provider = LearningScope.read(context);
    await provider.updateWatchProgress(_activeLesson.id, seconds);
    if (!mounted) return;
    final int? streakDays = provider.consumeStreakCelebrationDays();
    if (streakDays != null) {
      _showStreakCelebrationToast(streakDays);
    }
  }

  void _showStreakCelebrationToast(int streakDays) {
    final String unit = streakDays == 1 ? 'day' : 'days';
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.midnightNavy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          '🔥 Streak extended to $streakDays $unit!',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _togglePlayPause() {
    HapticFeedback.lightImpact();
    _cancelUpNext();
    if (_isPlaying) {
      _playbackTimer?.cancel();
      setState(() {
        _isPlaying = false;
      });
      _syncWatchProgress(_currentSeconds);
    } else {
      setState(() {
        if (_currentSeconds >= _activeLesson.videoDurationSeconds) {
          _currentSeconds = 0;
        }
        _isPlaying = true;
      });
      _startTimer();
    }
  }

  void _seekBy(int deltaSeconds) {
    HapticFeedback.selectionClick();
    _cancelUpNext();
    final int target = (_currentSeconds + deltaSeconds).clamp(
      0,
      _activeLesson.videoDurationSeconds,
    );
    final bool reachedEnd = target >= _activeLesson.videoDurationSeconds;
    setState(() {
      _currentSeconds = target;
      if (reachedEnd) {
        _isPlaying = false;
        _playbackTimer?.cancel();
      }
    });
    _syncWatchProgress(target);
    if (reachedEnd) {
      _startUpNextCountdown();
    }
  }

  void _cycleSpeed() {
    HapticFeedback.selectionClick();
    setState(() {
      _speedIndex = (_speedIndex + 1) % _speedOptions.length;
    });
    if (_isPlaying) {
      _startTimer();
    }
  }

  void _selectEpisode(Lesson episode) {
    if (episode.id == _activeLesson.id) {
      return;
    }
    _playbackTimer?.cancel();
    _upNextTimer?.cancel();
    final LearningProvider provider = LearningScope.read(context);
    if (_currentSeconds > 0) {
      provider.updateWatchProgress(_activeLesson.id, _currentSeconds);
    }

    final int nextSaved = provider.watchedSecondsFor(episode.id);
    final int resumeSecond = nextSaved >= episode.videoDurationSeconds
        ? 0
        : nextSaved;

    setState(() {
      _activeLesson = episode;
      _currentSeconds = resumeSecond;
      _isPlaying = true;
      _upNextEpisode = null;
      _upNextSecondsLeft = 0;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final LearningProvider learningProvider = LearningScope.of(context);
    final bool isSaved = learningProvider.isLessonSaved(_activeLesson.id);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Lesson> playlist = LessonData.getByCategory(
      _activeLesson.category,
    );

    final int maxDuration = _activeLesson.videoDurationSeconds > 0
        ? _activeLesson.videoDurationSeconds
        : 1;
    final double sliderValue = _currentSeconds.clamp(0, maxDuration).toDouble();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            // 1. Pinned 16:9 Interactive Video Player
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: const Color(0xFF0F172A),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    VideoThumbnailCover(
                      lesson: _activeLesson,
                      heroTag: _activeLesson.id == widget.lesson.id
                          ? widget.heroTag
                          : null,
                      borderRadius: 0,
                      showPlayButton: false,
                      alwaysShowProgressBar: false,
                      showWatchedBadge: false,
                    ),
                    // Subtle dark scrim for crisp white video controls
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.45),
                            Colors.black.withValues(alpha: 0.25),
                            Colors.black.withValues(alpha: 0.72),
                          ],
                        ),
                      ),
                    ),

                    // Top overlay controls: Back, Speed Pill, Bookmark
                    Positioned(
                      top: 10,
                      left: 12,
                      right: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          _PlayerIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Back',
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              BouncyTap(
                                onTap: _cycleSpeed,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.28,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    '${_playbackSpeed}x',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _PlayerIconButton(
                                icon: isSaved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                tooltip: isSaved ? 'Saved' : 'Save video',
                                onTap: () => learningProvider.toggleLessonSaved(
                                  _activeLesson.id,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Center transport controls: -10s, Play/Pause, +10s
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _PlayerIconButton(
                            icon: Icons.replay_10_rounded,
                            tooltip: 'Rewind 10 seconds',
                            size: 40,
                            iconSize: 22,
                            onTap: () => _seekBy(-10),
                          ),
                          const SizedBox(width: 20),
                          BouncyTap(
                            onTap: _togglePlayPause,
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.94),
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 32,
                                color: AppColors.midnightNavy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          _PlayerIconButton(
                            icon: Icons.forward_10_rounded,
                            tooltip: 'Forward 10 seconds',
                            size: 40,
                            iconSize: 22,
                            onTap: () => _seekBy(10),
                          ),
                        ],
                      ),
                    ),

                    // Bottom scrubbable seekbar + timestamps
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                '${Lesson.formatSeconds(_currentSeconds)} / ${_activeLesson.formattedDuration}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_isPlaying)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.coralAccent,
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: const Text(
                                    'PLAYING',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3.5,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 6,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 12,
                              ),
                              activeTrackColor: AppColors.coralAccent,
                              inactiveTrackColor: Colors.white.withValues(
                                alpha: 0.30,
                              ),
                              thumbColor: Colors.white,
                            ),
                            child: Slider(
                              min: 0,
                              max: maxDuration.toDouble(),
                              value: sliderValue,
                              onChanged: (double value) {
                                _cancelUpNext();
                                setState(() {
                                  _currentSeconds = value.round();
                                });
                              },
                              onChangeEnd: (double value) {
                                final int target = value.round();
                                _syncWatchProgress(target);
                                if (target >=
                                    _activeLesson.videoDurationSeconds) {
                                  _playbackTimer?.cancel();
                                  setState(() => _isPlaying = false);
                                  _startUpNextCountdown();
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_upNextEpisode != null)
                      Positioned.fill(
                        child: _UpNextCountdownOverlay(
                          nextEpisode: _upNextEpisode!,
                          secondsLeft: _upNextSecondsLeft,
                          onCancel: _cancelUpNext,
                          onPlayNow: () {
                            final Lesson target = _upNextEpisode!;
                            _cancelUpNext();
                            _selectEpisode(target);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 2. Scrollable Details, Tabs, Playlist & Resources
            Expanded(
              child: SingleChildScrollView(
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
                      _activeLesson.title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.midnightNavy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Instructor + rating row
                    Row(
                      children: <Widget>[
                        LearnoraAvatar(
                          size: 36,
                          avatarUrl: LessonData.instructorAvatarUrlFor(
                            _activeLesson.instructorName,
                          ),
                          initials: LearnoraAvatar.initialsFromName(
                            _activeLesson.instructorName,
                          ),
                          borderColor: AppColors.accentLavender,
                          borderWidth: 1.5,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _activeLesson.instructorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontSize: 13.5,
                                  color: AppColors.midnightNavy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      _activeLesson.instructorRole,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.metadataTextStyle
                                          .copyWith(fontSize: 11.5),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: Color(0xFFF59E0B),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    _activeLesson.rating.toStringAsFixed(1),
                                    style: AppTheme.metadataTextStyle.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.midnightNavy,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Segmented Tab: Course Playlist vs Overview & Resources
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.subtleSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.slateBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _PlayerTabButton(
                              label: 'Course Playlist (${playlist.length})',
                              isSelected: _activeTabIndex == 0,
                              onTap: () => setState(() => _activeTabIndex = 0),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _PlayerTabButton(
                              label: 'Overview & Resources',
                              isSelected: _activeTabIndex == 1,
                              onTap: () => setState(() => _activeTabIndex = 1),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    AnimatedSwitcher(
                      duration: AppConstants.animationNormal,
                      switchInCurve: AppConstants.curveStandard,
                      switchOutCurve: AppConstants.curveStandard,
                      child: _activeTabIndex == 0
                          ? _buildPlaylistTab(
                              playlist: playlist,
                              provider: learningProvider,
                              textTheme: textTheme,
                            )
                          : _buildOverviewTab(textTheme: textTheme),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistTab({
    required List<Lesson> playlist,
    required LearningProvider provider,
    required TextTheme textTheme,
  }) {
    return Column(
      key: const ValueKey<String>('playlist_tab'),
      children: <Widget>[
        for (int i = 0; i < playlist.length; i++) ...<Widget>[
          _EpisodeRow(
            episodeNumber: i + 1,
            lesson: playlist[i],
            isActive: playlist[i].id == _activeLesson.id,
            isPlaying: playlist[i].id == _activeLesson.id && _isPlaying,
            isWatched: provider.isLessonCompleted(playlist[i].id),
            watchProgress: provider.watchProgressFor(playlist[i]),
            onTap: () => _selectEpisode(playlist[i]),
          ),
          if (i < playlist.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildOverviewTab({required TextTheme textTheme}) {
    final List<String> paragraphs = _activeLesson.content
        .split(RegExp(r'\n\s*\n'))
        .map((String p) => p.trim())
        .where((String p) => p.isNotEmpty)
        .toList();

    return Column(
      key: const ValueKey<String>('overview_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: AppConstants.cardContentPadding,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slateBorder, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _activeLesson.description,
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.midnightNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < paragraphs.length; i++) ...<Widget>[
                Text(paragraphs[i], style: textTheme.bodyMedium),
                if (i < paragraphs.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        if (_activeLesson.keyTakeaways.isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          Text('Key Takeaways', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: AppConstants.cardContentPadding,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (
                  int i = 0;
                  i < _activeLesson.keyTakeaways.length;
                  i++
                ) ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: AppColors.accentLavender,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: AppColors.primaryIndigo,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _activeLesson.keyTakeaways[i],
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.midnightNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (i < _activeLesson.keyTakeaways.length - 1)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PlayerIconButton extends StatelessWidget {
  const _PlayerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.size = 36,
    this.iconSize = 20,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: BouncyTap(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.48),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: iconSize),
        ),
      ),
    );
  }
}

class _PlayerTabButton extends StatelessWidget {
  const _PlayerTabButton({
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected ? AppConstants.cardShadow : const <BoxShadow>[],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTheme.metadataTextStyle.copyWith(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.midnightNavy
                    : AppColors.secondaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({
    required this.episodeNumber,
    required this.lesson,
    required this.isActive,
    required this.isPlaying,
    required this.isWatched,
    required this.watchProgress,
    required this.onTap,
  });

  final int episodeNumber;
  final Lesson lesson;
  final bool isActive;
  final bool isPlaying;
  final bool isWatched;
  final double watchProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String epStr = episodeNumber.toString().padLeft(2, '0');
    final bool effectiveWatched = isWatched || watchProgress >= 0.90;
    final double clampedProgress = effectiveWatched && watchProgress <= 0.0
        ? 1.0
        : watchProgress.clamp(0.0, 1.0);
    final int percent = (clampedProgress * 100).round();

    return BouncyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFEEF2FF) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.primaryIndigo : AppColors.slateBorder,
            width: isActive ? 1.4 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primaryIndigo
                            : AppColors.subtleSurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.play_arrow_rounded,
                        size: 18,
                        color: isActive ? Colors.white : AppColors.midnightNavy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '$epStr. ${lesson.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? AppColors.primaryIndigo
                                  : AppColors.midnightNavy,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${lesson.formattedDuration} • ${lesson.difficulty}',
                            style: AppTheme.metadataTextStyle.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeOutCubic,
                      child: effectiveWatched
                          ? const Icon(
                              Icons.check_circle_rounded,
                              key: ValueKey<String>('episode_watched'),
                              color: AppColors.success,
                              size: 20,
                            )
                          : (percent > 0
                                ? Text(
                                    '$percent%',
                                    key: ValueKey<String>(
                                      'episode_pct_$percent',
                                    ),
                                    style: AppTheme.metadataTextStyle.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.royalBlue,
                                    ),
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey<String>('episode_idle'),
                                  )),
                    ),
                  ],
                ),
              ),
              if (clampedProgress > 0.0 || effectiveWatched)
                SizedBox(
                  height: 3,
                  child: LinearProgressIndicator(
                    value: clampedProgress,
                    minHeight: 3,
                    color: effectiveWatched
                        ? AppColors.success
                        : const Color(0xFFFF0033),
                    backgroundColor: AppColors.slateBorder.withValues(
                      alpha: 0.7,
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

class _UpNextCountdownOverlay extends StatelessWidget {
  const _UpNextCountdownOverlay({
    required this.nextEpisode,
    required this.secondsLeft,
    required this.onCancel,
    required this.onPlayNow,
  });

  final Lesson nextEpisode;
  final int secondsLeft;
  final VoidCallback onCancel;
  final VoidCallback onPlayNow;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      color: Colors.black.withValues(alpha: 0.76),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'UP NEXT • Playing next episode in ${secondsLeft}s...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.metadataTextStyle.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF60A5FA),
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                nextEpisode.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  BouncyTap(
                    onTap: onCancel,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BouncyTap(
                    onTap: onPlayNow,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.royalBlue,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: const Text(
                        'Play Now',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
