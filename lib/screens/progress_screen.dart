import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/mock/lesson_data.dart';
import '../data/providers/connectivity_scope.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../features/lessons/widgets/daily_streak_dialog.dart';
import '../widgets/no_internet_view.dart';

/// Video Learning Progress Dashboard featuring a 2x2 Bento metrics grid,
/// interactive 7-day watch-minutes bar chart, and per-topic video mastery bars.
class ProgressScreen extends StatefulWidget {
  /// Creates the [ProgressScreen].
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const List<String> _weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  late int _selectedDayIndex;

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
  }

  List<int> _weeklyMinutes(LearningProvider provider) {
    final int todayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
    final int actualWatchMinutes = provider.totalWatchSeconds ~/ 60;
    final List<int> base = <int>[14, 22, 18, 28, 16, 24, 12];
    base[todayIndex] = actualWatchMinutes;
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final LearningProvider learningProvider = LearningScope.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<int> weeklyMinutes = _weeklyMinutes(learningProvider);
    final int maxDayMinutes = weeklyMinutes.reduce(
      (int a, int b) => a > b ? a : b,
    );
    final int safeMax = maxDayMinutes < 10 ? 10 : maxDayMinutes;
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
                          'Progress',
                          style: textTheme.headlineMedium?.copyWith(
                            color: AppColors.midnightNavy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your video watch activity and course track mastery.',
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
                'Progress',
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.midnightNavy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your video watch activity and course track mastery.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.space16),

              // 1. 2x2 Bento Stats Grid
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: _BentoStatCard(
                        icon: Icons.play_circle_filled_rounded,
                        iconColor: AppColors.royalBlue,
                        iconBg: const Color(0xFFEFF6FF),
                        label: 'Videos Watched',
                        value:
                            '${learningProvider.completedLessonsCount}/${learningProvider.totalLessons}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BentoStatCard(
                        icon: Icons.schedule_rounded,
                        iconColor: AppColors.primaryIndigo,
                        iconBg: AppColors.accentLavender,
                        label: 'Watch Time',
                        value: learningProvider.formattedTotalWatchTime,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: BouncyTap(
                        onTap: () => showDailyStreakDialog(
                          context,
                          learningProvider,
                        ),
                        child: _BentoStatCard(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFF59E0B),
                          iconBg: const Color(0xFFFEF3C7),
                          label: 'Daily Streak',
                          value:
                              '${learningProvider.currentStreakDays} ${learningProvider.currentStreakDays == 1 ? 'Day' : 'Days'}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BentoStatCard(
                        icon: Icons.grid_view_rounded,
                        iconColor: AppColors.onSuccessBackground,
                        iconBg: AppColors.successBackground,
                        label: 'Topics Active',
                        value:
                            '${learningProvider.activeTopicsCount}/${learningProvider.categories.length}',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.space20),

              // 2. Interactive 7-Day Watch Minutes Chart
              Container(
                width: double.infinity,
                padding: AppConstants.cardContentPadding,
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Weekly Watch Time',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.midnightNavy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            '${_weekdays[_selectedDayIndex]} • ${weeklyMinutes[_selectedDayIndex]}m',
                            style: AppTheme.metadataTextStyle.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.royalBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 128,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          for (int i = 0; i < _weekdays.length; i++)
                            Expanded(
                              child: _DayBarItem(
                                label: _weekdays[i],
                                minutes: weeklyMinutes[i],
                                ratio: (weeklyMinutes[i] / safeMax)
                                    .clamp(0.08, 1.0),
                                isSelected: i == _selectedDayIndex,
                                onTap: () {
                                  setState(() {
                                    _selectedDayIndex = i;
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.space20),

              // 3. Per-Topic Video Completion Bars
              Text(
                'Course Track Progress',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  color: AppColors.midnightNavy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: AppConstants.cardContentPadding,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.slateBorder, width: 1),
                  boxShadow: AppConstants.cardShadow,
                ),
                child: Column(
                  children: <Widget>[
                    for (int i = 0;
                        i < learningProvider.categories.length;
                        i++) ...<Widget>[
                      _TopicCompletionRow(
                        category: learningProvider.categories[i],
                        watchedCount: learningProvider.watchedCountForCategory(
                          learningProvider.categories[i],
                        ),
                        totalCount: LessonData.getByCategory(
                          learningProvider.categories[i],
                        ).length,
                      ),
                      if (i < learningProvider.categories.length - 1)
                        const SizedBox(height: 14),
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
}

class _BentoStatCard extends StatelessWidget {
  const _BentoStatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slateBorder, width: 1),
        boxShadow: AppConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.midnightNavy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.metadataTextStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _DayBarItem extends StatelessWidget {
  const _DayBarItem({
    required this.label,
    required this.minutes,
    required this.ratio,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int minutes;
  final double ratio;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyTap(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: ratio),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double animatedRatio, Widget? _) {
                  return Container(
                    width: 20,
                    height: 92 * animatedRatio,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.royalBlue
                          : const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTheme.metadataTextStyle.copyWith(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color:
                  isSelected ? AppColors.midnightNavy : AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicCompletionRow extends StatelessWidget {
  const _TopicCompletionRow({
    required this.category,
    required this.watchedCount,
    required this.totalCount,
  });

  final String category;
  final int watchedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double ratio = totalCount == 0 ? 0.0 : watchedCount / totalCount;
    final bool isComplete = totalCount > 0 && watchedCount >= totalCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.midnightNavy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$watchedCount/$totalCount watched',
              style: AppTheme.metadataTextStyle.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isComplete
                    ? AppColors.onSuccessBackground
                    : AppColors.secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: ratio.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double animatedValue, Widget? _) {
            return LinearProgressIndicator(
              value: animatedValue,
              minHeight: 7,
              color: isComplete ? AppColors.success : AppColors.royalBlue,
              backgroundColor: AppColors.subtleSurface,
              borderRadius: BorderRadius.circular(100),
            );
          },
        ),
      ],
    );
  }
}
