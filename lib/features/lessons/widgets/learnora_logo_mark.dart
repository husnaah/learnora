import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Shared `#F7F8FC` backdrop with a subtle top-right ambient royal-blue &
/// lavender radial light bloom (~6% opacity).
class LearnoraAmbientCanvas extends StatelessWidget {
  /// Creates a [LearnoraAmbientCanvas] wrapping [child].
  const LearnoraAmbientCanvas({super.key, required this.child});

  /// Foreground content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -110,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      const Color(0xFF2563EB).withValues(alpha: 0.065),
                      const Color(0xFF6366F1).withValues(alpha: 0.03),
                      Colors.transparent,
                    ],
                    stops: const <double>[0.0, 0.52, 1.0],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
