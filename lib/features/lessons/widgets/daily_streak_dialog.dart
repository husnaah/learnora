import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/learning_provider.dart';
import 'bouncy_tap.dart';

/// Opens the compact Daily Streak popover/modal card backed by [provider].
Future<void> showDailyStreakDialog(
  BuildContext context,
  LearningProvider provider,
) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (BuildContext dialogContext) {
      return _DailyStreakDialog(provider: provider);
    },
  );
}

class _DailyStreakDialog extends StatelessWidget {
  const _DailyStreakDialog({required this.provider});

  final LearningProvider provider;

  static const List<String> _dayLetters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int streakDays = provider.currentStreakDays;
    final bool goalCompleted = provider.todayGoalCompleted;
    final int goalVideos = provider.dailyGoalVideos;
    final int remainingVideos = provider.remainingTodayVideos;
    final List<bool> weekActive = provider.weeklyActiveDays;
    final int todayIndex = (DateTime.now().weekday - 1).clamp(0, 6);

    final String goalLabel =
        'Watch $goalVideos ${goalVideos == 1 ? 'video' : 'videos'}';
    final String statusText = goalCompleted
        ? 'Completed ✓'
        : '$remainingVideos ${remainingVideos == 1 ? 'video' : 'videos'} left';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.slateBorder, width: 1),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1A0F172A),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header: Flame badge + streak count + close button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFF59E0B),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '$streakDays Day Streak',
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.midnightNavy,
                          ),
                        ),
                        Text(
                          goalCompleted
                              ? "Today's goal completed!"
                              : 'Keep your learning momentum alive.',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  BouncyTap(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.slateBorder,
                          width: 1,
                        ),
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

              const SizedBox(height: 16),

              // Today's Goal status strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.slateBorder, width: 1),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            "Today's Goal",
                            style: AppTheme.metadataTextStyle.copyWith(
                              fontSize: 11,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            goalLabel,
                            style: textTheme.titleSmall?.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.midnightNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: goalCompleted
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        statusText,
                        style: AppTheme.metadataTextStyle.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: goalCompleted
                              ? const Color(0xFF047857)
                              : const Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'THIS WEEK (MON–SUN)',
                style: AppTheme.metadataTextStyle.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),

              // 7-day Mon–Sun check-circle row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List<Widget>.generate(_dayLetters.length, (int i) {
                  final bool isActive =
                      i < weekActive.length ? weekActive[i] : false;
                  final bool isToday = i == todayIndex;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        _dayLetters[i],
                        style: AppTheme.metadataTextStyle.copyWith(
                          fontSize: 11,
                          fontWeight:
                              isToday ? FontWeight.w700 : FontWeight.w600,
                          color: isToday
                              ? AppColors.royalBlue
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? AppColors.success
                              : (isToday
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFF1F5F9)),
                          border: Border.all(
                            color: isActive
                                ? AppColors.success
                                : (isToday
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFFE2E8F0)),
                            width: isToday && !isActive ? 1.5 : 1,
                          ),
                        ),
                        child: isActive
                            ? const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.white,
                              )
                            : (isToday
                                ? const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 14,
                                    color: Color(0xFFF59E0B),
                                  )
                                : const SizedBox.shrink()),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
