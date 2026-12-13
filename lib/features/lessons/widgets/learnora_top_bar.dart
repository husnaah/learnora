import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/mock/lesson_data.dart';
import '../../../widgets/learnora_avatar.dart';
import 'bouncy_tap.dart';

/// Compact single-row top bar for the Learnora Home Dashboard.
///
/// Displays the user's `40x40` portrait avatar, greeting, and streak pill on
/// the left, alongside Search and Notifications buttons on the right. Tapping
/// Search smoothly expands an inline pill search bar right-to-left over the
/// profile and greeting area.
class LearnoraTopBar extends StatefulWidget {
  /// Creates a [LearnoraTopBar].
  const LearnoraTopBar({
    super.key,
    this.userGreeting = 'Welcome back, Maya',
    this.streakLabel = '🔥 12d',
    this.avatarUrl = LessonData.userAvatarUrl,
    this.avatarFilePath,
    this.avatarInitials = 'M',
    this.hasUnreadNotifications = true,
    this.onProfileTap,
    this.onStreakTap,
    this.onSearchChanged,
    this.onSearchModeChanged,
    this.onNotificationTap,
  });

  /// Bold primary greeting.
  final String userGreeting;

  /// Streak pill label placed cleanly under the greeting.
  final String streakLabel;

  /// Portrait photo URL for the circular user avatar.
  final String avatarUrl;

  /// Optional local file path selected from gallery/camera.
  final String? avatarFilePath;

  /// Fallback monogram if the portrait image fails to load offline.
  final String avatarInitials;

  /// Whether to render the pulsing coral unread dot on the bell button.
  final bool hasUnreadNotifications;

  /// Called when the user taps their circular profile avatar.
  final VoidCallback? onProfileTap;

  /// Called when the user taps the `"🔥 12d"` streak pill.
  final VoidCallback? onStreakTap;

  /// Called whenever the search query changes or is cleared.
  final ValueChanged<String>? onSearchChanged;

  /// Called when inline search opens or collapses.
  final ValueChanged<bool>? onSearchModeChanged;

  /// Callback when the Notification bell button is tapped.
  final VoidCallback? onNotificationTap;

  @override
  State<LearnoraTopBar> createState() => LearnoraTopBarState();
}

/// Public state exposing [clearSearchText] and [collapseSearch] for parent
/// empty-state actions.
class LearnoraTopBarState extends State<LearnoraTopBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.hasUnreadNotifications) {
      _pulseController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant LearnoraTopBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasUnreadNotifications && !_pulseController.isAnimating) {
      _pulseController.repeat();
    } else if (!widget.hasUnreadNotifications && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openSearch() {
    if (_isSearching) return;
    setState(() {
      _isSearching = true;
    });
    widget.onSearchModeChanged?.call(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        FocusScope.of(context).requestFocus(_searchFocusNode);
      }
    });
  }

  /// Clears the active query text while keeping the search bar open.
  void clearSearchText() {
    _searchController.clear();
    setState(() {});
    widget.onSearchChanged?.call('');
    FocusScope.of(context).requestFocus(_searchFocusNode);
  }

  /// Clears any query text and collapses back to the profile header.
  void collapseSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
    });
    widget.onSearchChanged?.call('');
    widget.onSearchModeChanged?.call(false);
  }

  void _handleCloseOrClear() {
    if (_searchController.text.isNotEmpty) {
      clearSearchText();
    } else {
      collapseSearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeOutCubic,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  axis: Axis.horizontal,
                  alignment: Alignment.centerRight,
                  child: child,
                ),
              );
            },
            child: _isSearching
                ? _ExpandedPillSearchField(
                    key: const ValueKey<String>('expanded_search_bar'),
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (String value) {
                      setState(() {});
                      widget.onSearchChanged?.call(value);
                    },
                    onCloseOrClear: _handleCloseOrClear,
                  )
                : _ProfileGreetingRow(
                    key: const ValueKey<String>('profile_greeting'),
                    avatarUrl: widget.avatarUrl,
                    avatarFilePath: widget.avatarFilePath,
                    avatarInitials: widget.avatarInitials,
                    userGreeting: widget.userGreeting,
                    streakLabel: widget.streakLabel,
                    textTheme: textTheme,
                    onProfileTap: widget.onProfileTap,
                    onStreakTap: widget.onStreakTap,
                    onSearchTap: _openSearch,
                  ),
          ),
        ),
        const SizedBox(width: AppConstants.space8),
        _CircularIconAction(
          tooltip: 'Notifications',
          onTap: widget.onNotificationTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              const Icon(
                Icons.notifications_none_rounded,
                size: 21,
                color: AppColors.midnightNavy,
              ),
              if (widget.hasUnreadNotifications)
                Positioned(
                  top: -1,
                  right: -1,
                  child: SizedBox(
                    width: 11,
                    height: 11,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (BuildContext context, Widget? _) {
                            final double t = Curves.easeOut
                                .transform(_pulseController.value);
                            return Transform.scale(
                              scale: 0.7 + (t * 1.1),
                              child: Opacity(
                                opacity: (1.0 - t) * 0.55,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: const BoxDecoration(
                                    color: AppColors.coralAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: AppColors.coralAccent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileGreetingRow extends StatelessWidget {
  const _ProfileGreetingRow({
    super.key,
    required this.avatarUrl,
    this.avatarFilePath,
    required this.avatarInitials,
    required this.userGreeting,
    required this.streakLabel,
    required this.textTheme,
    this.onProfileTap,
    this.onStreakTap,
    required this.onSearchTap,
  });

  final String avatarUrl;
  final String? avatarFilePath;
  final String avatarInitials;
  final String userGreeting;
  final String streakLabel;
  final TextTheme textTheme;
  final VoidCallback? onProfileTap;
  final VoidCallback? onStreakTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        BouncyTap(
          onTap: onProfileTap,
          child: LearnoraAvatar(
            size: 42,
            avatarUrl: avatarUrl,
            avatarFilePath: avatarFilePath,
            initials: avatarInitials,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                userGreeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.midnightNavy,
                  letterSpacing: -0.3,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              BouncyTap(
                onTap: onStreakTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    streakLabel,
                    style: AppTheme.metadataTextStyle.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB45309),
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppConstants.space8),
        _CircularIconAction(
          tooltip: 'Search videos',
          onTap: onSearchTap,
          child: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.midnightNavy,
          ),
        ),
      ],
    );
  }
}

class _ExpandedPillSearchField extends StatelessWidget {
  const _ExpandedPillSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onCloseOrClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onCloseOrClear;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      height: 44,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: const Color(0xFF2563EB),
          width: 1.5,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.search_rounded,
            size: 20,
            color: Color(0xFF2563EB),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.midnightNavy,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                hintText: 'Search videos, topics, instructors...',
                hintStyle: textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: const Color(0xFF94A3B8),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          BouncyTap(
            onTap: onCloseOrClear,
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.subtleSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.slate700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularIconAction extends StatelessWidget {
  const _CircularIconAction({
    required this.tooltip,
    required this.child,
    this.onTap,
  });

  final String tooltip;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: BouncyTap(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.slateBorder, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
