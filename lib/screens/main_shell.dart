import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/providers/connectivity_scope.dart';
import '../services/connectivity_service.dart';
import '../widgets/no_internet_view.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'my_learning_screen.dart';
import 'progress_screen.dart';

/// Top-level navigation shell hosting Learnora's four primary destinations
/// inside a floating pill-style navigation bar.
///
/// Uses an [IndexedStack] so tab state and the inherited [LearningProvider]
/// instance remain preserved across tab switches, while reserving bottom space
/// so scrollable content is never covered by the floating bar.
class MainShell extends StatefulWidget {
  /// Creates the [MainShell] with an optional [initialIndex].
  const MainShell({super.key, this.initialIndex = 0});

  /// Initial active tab index (`0` = Home, `1` = Explore, `2` = My Learning, `3` = Progress).
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;
  String? _selectedExploreCategory;
  int _exploreCategoryVersion = 0;

  static const List<_NavTabItem> _tabs = <_NavTabItem>[
    _NavTabItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _NavTabItem(
      label: 'Explore',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
    ),
    _NavTabItem(
      label: 'My Learning',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    _NavTabItem(
      label: 'Progress',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, _tabs.length - 1);
  }

  void _onDestinationSelected(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openExploreWithCategory(String category) {
    setState(() {
      _selectedExploreCategory = category;
      _exploreCategoryVersion++;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ConnectivityService connectivity = ConnectivityScope.of(context);
    final List<Widget> screens = <Widget>[
      HomeScreen(
        onCategorySelected: _openExploreWithCategory,
        onSearchTap: () => _onDestinationSelected(1),
      ),
      ExploreScreen(
        selectedCategory: _selectedExploreCategory,
        categorySelectionVersion: _exploreCategoryVersion,
      ),
      const MyLearningScreen(),
      const ProgressScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            OfflineStatusBanner(isOnline: connectivity.isOnline),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: screens,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _FloatingPillNavBar(
        tabs: _tabs,
        selectedIndex: _selectedIndex,
        onSelected: _onDestinationSelected,
      ),
    );
  }
}

class _NavTabItem {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _FloatingPillNavBar extends StatelessWidget {
  const _FloatingPillNavBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_NavTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.slateBorder, width: 1),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: AppColors.floatingNavShadow,
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < tabs.length; i++)
                Expanded(
                  child: _FloatingNavButton(
                    item: tabs[i],
                    isSelected: i == selectedIndex,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingNavButton extends StatelessWidget {
  const _FloatingNavButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _NavTabItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const Color activePillColor = Color(0xFFE0E7FF);
    const Color activeContentColor = Color(0xFF2563EB);
    const Color inactiveContentColor = Color(0xFF64748B);

    return Semantics(
      selected: isSelected,
      button: true,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: AppConstants.animationNormal,
            curve: AppConstants.curveStandard,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.space8,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isSelected ? activePillColor : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedSwitcher(
                  duration: AppConstants.animationFast,
                  child: Icon(
                    isSelected ? item.selectedIcon : item.icon,
                    key: ValueKey<bool>(isSelected),
                    size: 22,
                    color: isSelected
                        ? activeContentColor
                        : inactiveContentColor,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: AppTheme.metadataTextStyle.copyWith(
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? activeContentColor
                          : inactiveContentColor,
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
