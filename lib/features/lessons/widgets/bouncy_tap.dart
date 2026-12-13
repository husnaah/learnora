import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable tactile press wrapper providing a crisp scale bounce (`0.97` over
/// `110ms` with [Curves.easeOutCubic]) and light haptic feedback.
class BouncyTap extends StatefulWidget {
  /// Creates a [BouncyTap] wrapper around [child].
  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.enableHaptics = true,
  });

  /// Interactive widget to wrap.
  final Widget child;

  /// Tap callback; when `null`, press animation and haptics are disabled.
  final VoidCallback? onTap;

  /// Target scale while pressed (defaults to `0.97`).
  final double pressedScale;

  /// Whether to emit [HapticFeedback.lightImpact] on tap.
  final bool enableHaptics;

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.pressedScale,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  void _handleTap() {
    final VoidCallback? callback = widget.onTap;
    if (callback == null) return;
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
    callback();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap != null ? _handleTap : null,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
