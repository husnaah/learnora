import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/mock/lesson_data.dart';
import '../data/models/lesson_model.dart';
import '../data/models/notification_model.dart';
import '../data/providers/connectivity_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../services/connectivity_service.dart';
import '../widgets/no_internet_view.dart';
import 'lesson_detail_screen.dart';

/// Dedicated, compact Notifications page supporting All/Unread filtering,
/// "Today" and "Earlier" grouping, mark-all-read, swipe-to-dismiss, and
/// direct navigation to linked video lessons.
class NotificationsScreen extends StatefulWidget {
  /// Creates a [NotificationsScreen] backed by [notificationsNotifier].
  const NotificationsScreen({
    super.key,
    required this.notificationsNotifier,
  });

  /// Live notification state shared with [HomeScreen].
  final ValueNotifier<List<NotificationModel>> notificationsNotifier;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  void _markAllRead() {
    final List<NotificationModel> current = widget.notificationsNotifier.value;
    if (!current.any((NotificationModel n) => !n.isRead)) {
      return;
    }
    widget.notificationsNotifier.value = current
        .map((NotificationModel n) => n.copyWith(isRead: true))
        .toList();
  }

  void _handleNotificationTap(NotificationModel item) {
    if (!item.isRead) {
      widget.notificationsNotifier.value = widget.notificationsNotifier.value
          .map(
            (NotificationModel n) =>
                n.id == item.id ? n.copyWith(isRead: true) : n,
          )
          .toList();
    }

    final String? lessonId = item.targetLessonId;
    if (lessonId != null) {
      final Lesson? targetLesson = LessonData.findById(lessonId);
      if (targetLesson != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => LessonDetailScreen(lesson: targetLesson),
          ),
        );
      }
    }
  }

  void _dismissNotification(NotificationModel item) {
    widget.notificationsNotifier.value = widget.notificationsNotifier.value
        .where((NotificationModel n) => n.id != item.id)
        .toList();

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('Notification dismissed')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ConnectivityService? connectivity = ConnectivityScope.maybeOf(context);
    final bool isOnline = connectivity?.isOnline ?? true;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ValueListenableBuilder<List<NotificationModel>>(
          valueListenable: widget.notificationsNotifier,
          builder: (
            BuildContext context,
            List<NotificationModel> allItems,
            Widget? _,
          ) {
            final int unreadCount =
                allItems.where((NotificationModel n) => !n.isRead).length;
            final List<NotificationModel> visibleItems = _unreadOnly
                ? allItems
                    .where((NotificationModel n) => !n.isRead)
                    .toList()
                : allItems;

            final List<NotificationModel> todayItems = visibleItems
                .where((NotificationModel n) => n.isToday)
                .toList();
            final List<NotificationModel> earlierItems = visibleItems
                .where((NotificationModel n) => !n.isToday)
                .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                OfflineStatusBanner(isOnline: isOnline),

                // Compact App Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.screenHorizontalPadding,
                    AppConstants.space12,
                    AppConstants.screenHorizontalPadding,
                    AppConstants.space12,
                  ),
                  child: Row(
                    children: <Widget>[
                      BouncyTap(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.slateBorder,
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.space12),
                      Expanded(
                        child: Text(
                          'Notifications',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: unreadCount > 0 ? _markAllRead : null,
                        child: Text(
                          'Mark all read',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: unreadCount > 0
                                ? AppColors.royalBlue
                                : AppColors.tertiaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Compact Filter Row: All / Unread (N)
                Padding(
                  padding: AppConstants.screenPadding,
                  child: Row(
                    children: <Widget>[
                      _FilterTabPill(
                        label: 'All',
                        isSelected: !_unreadOnly,
                        onTap: () => setState(() => _unreadOnly = false),
                      ),
                      const SizedBox(width: AppConstants.space8),
                      _FilterTabPill(
                        label: 'Unread ($unreadCount)',
                        isSelected: _unreadOnly,
                        onTap: () => setState(() => _unreadOnly = true),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Grouped Notification List or Empty State (or Offline View)
                Expanded(
                  child: !isOnline
                      ? const NoInternetView()
                      : visibleItems.isEmpty
                          ? _buildEmptyState(
                              hasAnyNotifications: allItems.isNotEmpty,
                            )
                          : _buildNotificationList(
                              todayItems: todayItems,
                              earlierItems: earlierItems,
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool hasAnyNotifications}) {
    return Center(
      key: const ValueKey<String>('notifications_empty'),
      child: SingleChildScrollView(
        padding: AppConstants.screenPadding,
        child: _CompactEmptyNotificationsCard(
          unreadOnly: _unreadOnly && hasAnyNotifications,
          onShowAll: () => setState(() => _unreadOnly = false),
        ),
      ),
    );
  }

  Widget _buildNotificationList({
    required List<NotificationModel> todayItems,
    required List<NotificationModel> earlierItems,
  }) {
    return ListView(
      key: ValueKey<String>(
        'notifications_list_${_unreadOnly ? 'unread' : 'all'}',
      ),
      padding: const EdgeInsets.fromLTRB(
        AppConstants.screenHorizontalPadding,
        0,
        AppConstants.screenHorizontalPadding,
        AppConstants.space24,
      ),
      children: <Widget>[
        if (todayItems.isNotEmpty) ...<Widget>[
          const _SectionLabel(label: 'Today'),
          for (final NotificationModel item in todayItems)
            _buildNotificationTile(item),
        ],
        if (earlierItems.isNotEmpty) ...<Widget>[
          const _SectionLabel(label: 'Earlier'),
          for (final NotificationModel item in earlierItems)
            _buildNotificationTile(item),
        ],
      ],
    );
  }

  Widget _buildNotificationTile(NotificationModel item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Dismissible(
          key: ValueKey<String>(item.id),
          direction: DismissDirection.endToStart,
          dismissThresholds: const <DismissDirection, double>{
            DismissDirection.endToStart: 0.35,
          },
          onDismissed: (DismissDirection _) => _dismissNotification(item),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 18),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFECACA), width: 1),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFEF4444),
              size: 20,
            ),
          ),
          child: _NotificationCard(
            item: item,
            onTap: () => _handleNotificationTap(item),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        label,
        style: AppTheme.metadataTextStyle.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF64748B),
        ),
      ),
    );
  }
}

class _FilterTabPill extends StatelessWidget {
  const _FilterTabPill({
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
        height: 32,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.midnightNavy : AppColors.surface,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? AppColors.midnightNavy : AppColors.slateBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.metadataTextStyle.copyWith(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.onPrimary : AppColors.slate700,
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  final NotificationModel item;
  final VoidCallback onTap;

  _BadgeStyle _badgeStyleFor(NotificationType type) {
    switch (type) {
      case NotificationType.streak:
        return const _BadgeStyle(
          icon: Icons.local_fire_department_rounded,
          backgroundColor: Color(0xFFFEF3C7),
          iconColor: Color(0xFFD97706),
        );
      case NotificationType.newVideo:
        return const _BadgeStyle(
          icon: Icons.play_circle_filled_rounded,
          backgroundColor: Color(0xFFDBEAFE),
          iconColor: Color(0xFF2563EB),
        );
      case NotificationType.milestone:
        return const _BadgeStyle(
          icon: Icons.check_circle_rounded,
          backgroundColor: Color(0xFFD1FAE5),
          iconColor: Color(0xFF059669),
        );
      case NotificationType.reminder:
        return const _BadgeStyle(
          icon: Icons.notifications_active_rounded,
          backgroundColor: Color(0xFFFEF3C7),
          iconColor: Color(0xFFD97706),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final _BadgeStyle badge = _badgeStyleFor(item.type);

    return BouncyTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.slateBorder, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: badge.backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(badge.icon, size: 18, color: badge.iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.timeAgo,
                        style: AppTheme.metadataTextStyle.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: AppConstants.curveStandard,
                        child: item.isRead
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF2563EB),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                      height: 1.3,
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

class _CompactEmptyNotificationsCard extends StatelessWidget {
  const _CompactEmptyNotificationsCard({
    required this.unreadOnly,
    required this.onShowAll,
  });

  final bool unreadOnly;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 290),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slateBorder, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.successBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.onSuccessBackground,
                size: 20,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "You're all caught up!",
              textAlign: TextAlign.center,
              style: textTheme.titleSmall?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.midnightNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              unreadOnly
                  ? 'No unread notifications right now.'
                  : 'New videos, streaks, and milestones will appear here.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
                height: 1.35,
              ),
            ),
            if (unreadOnly) ...<Widget>[
              const SizedBox(height: 14),
              BouncyTap(
                onTap: onShowAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: const Color(0xFFBFDBFE),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Show All',
                    style: AppTheme.metadataTextStyle.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BadgeStyle {
  const _BadgeStyle({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
}
