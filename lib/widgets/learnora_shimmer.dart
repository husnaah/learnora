import 'package:flutter/material.dart';

/// Lightweight, zero-dependency diagonal shimmer placeholder matching Learnora's
/// `#F7F8FC` / `#EEF2FF` surface palette.
///
/// Supports both rounded rectangles (`borderRadius`) for video/topic thumbnails
/// and circles (`isCircle: true`) for profile and instructor avatars.
class LearnoraShimmer extends StatefulWidget {
  /// Creates a [LearnoraShimmer].
  const LearnoraShimmer({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.isCircle = false,
  });

  /// Optional explicit width matching the final image slot.
  final double? width;

  /// Optional explicit height matching the final image slot.
  final double? height;

  /// Corner radius used when [isCircle] is `false`.
  final double borderRadius;

  /// Whether to render a circular shimmer instead of a rounded rectangle.
  final bool isCircle;

  @override
  State<LearnoraShimmer> createState() => _LearnoraShimmerState();
}

class _LearnoraShimmerState extends State<LearnoraShimmer>
    with SingleTickerProviderStateMixin {
  static const Color _baseColor = Color(0xFFE8ECF4);
  static const Color _highlightColor = Color(0xFFF8FAFC);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? _) {
        final double t = Curves.easeInOut.transform(_controller.value);
        final double center = -0.35 + (1.70 * t);

        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.isCircle
                ? null
                : BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: const Alignment(-1.2, -0.3),
              end: const Alignment(1.2, 0.3),
              colors: const <Color>[
                _baseColor,
                _highlightColor,
                _baseColor,
              ],
              stops: <double>[
                (center - 0.32).clamp(0.0, 1.0),
                center.clamp(0.0, 1.0),
                (center + 0.32).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}
