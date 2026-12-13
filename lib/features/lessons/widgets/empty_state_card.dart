import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

/// Reusable tactile editorial empty state card with optional action button.
class EmptyStateCard extends StatelessWidget {
  /// Creates an [EmptyStateCard].
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconBackgroundColor = AppColors.accentLavender,
    this.iconColor = AppColors.primaryIndigo,
    this.actionLabel,
    this.onAction,
  });

  /// Icon displayed in the top rounded badge.
  final IconData icon;

  /// Concise empty state headline.
  final String title;

  /// Supporting explanation text.
  final String message;

  /// Background tint of the icon badge.
  final Color iconBackgroundColor;

  /// Foreground color of [icon].
  final Color iconColor;

  /// Optional button label shown below [message].
  final String? actionLabel;

  /// Callback invoked when the optional action button is pressed.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: AppConstants.heroCardContentPadding,
      decoration: AppTheme.standardCardDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBackgroundColor,
              borderRadius: AppConstants.chipBorderRadius,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: AppConstants.iconSizeLarge,
            ),
          ),
          const SizedBox(height: AppConstants.space16),
          Text(title, style: textTheme.titleLarge),
          const SizedBox(height: AppConstants.space8),
          Text(message, style: textTheme.bodyMedium),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppConstants.space20),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
