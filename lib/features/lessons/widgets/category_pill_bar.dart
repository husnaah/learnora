import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import 'bouncy_tap.dart';

/// Horizontal scrollable stadium pill strip for quick category filtering
/// on the Home Dashboard.
class CategoryPillBar extends StatelessWidget {
  /// Creates a [CategoryPillBar].
  const CategoryPillBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  /// Ordered pill labels (e.g., `['All', ...LessonData.categories]`).
  final List<String> categories;

  /// Currently active category label.
  final String selectedCategory;

  /// Callback invoked when a pill is tapped.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppConstants.screenPadding,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < categories.length; i++) ...<Widget>[
            _CategoryStadiumPill(
              label: categories[i],
              isSelected: categories[i] == selectedCategory,
              onTap: () => onSelected(categories[i]),
            ),
            if (i < categories.length - 1)
              const SizedBox(width: AppConstants.space8),
          ],
        ],
      ),
    );
  }
}

class _CategoryStadiumPill extends StatelessWidget {
  const _CategoryStadiumPill({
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
      child: AnimatedScale(
        scale: isSelected ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 34,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.midnightNavy : AppColors.surface,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color:
                  isSelected ? AppColors.midnightNavy : AppColors.slateBorder,
              width: 1,
            ),
            boxShadow: isSelected
                ? const <BoxShadow>[
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: AppTheme.metadataTextStyle.copyWith(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? AppColors.onPrimary : AppColors.slate700,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
