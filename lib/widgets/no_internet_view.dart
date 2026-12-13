import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../data/providers/connectivity_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../services/connectivity_service.dart';

/// Top animated `"Network offline."` banner (`height: 36`, soft rose-blush
/// `#FEE2E2` fill with `1px` `#FECACA` bottom border) that slides down cleanly
/// under the status bar when `!isOnline`.
class OfflineStatusBanner extends StatelessWidget {
  /// Creates an [OfflineStatusBanner].
  const OfflineStatusBanner({super.key, required this.isOnline});

  /// Whether internet connectivity is currently available.
  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: isOnline
          ? const SizedBox(width: double.infinity, height: 0)
          : Container(
              height: 36,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFFECACA), width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 15,
                    color: Color(0xFF991B1B),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Network offline.',
                    style: AppTheme.metadataTextStyle.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF7F1D1D),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Clean, editorial centered `"No internet connection"` state matching Learnora's
/// `#F7F8FC` canvas, custom-painted disconnected cloud/router vector scene,
/// and outlined royal-blue `"Refresh"` stadium pill button.
class NoInternetView extends StatelessWidget {
  /// Creates a [NoInternetView].
  const NoInternetView({
    super.key,
    this.onRefresh,
  });

  /// Optional custom refresh handler; defaults to `ConnectivityScope.read`.
  final Future<bool> Function()? onRefresh;

  Future<void> _handleRefresh(
    BuildContext context,
    ConnectivityService? connectivity,
  ) async {
    HapticFeedback.lightImpact();
    final bool online;
    if (onRefresh != null) {
      online = await onRefresh!();
    } else if (connectivity != null) {
      online = await connectivity.checkNow();
    } else {
      online = false;
    }

    if (!context.mounted || online) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Still offline — check Wi-Fi or mobile data'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ConnectivityService? connectivity = ConnectivityScope.maybeOf(context);
    final bool isChecking = connectivity?.isChecking ?? false;

    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const SizedBox(
                width: 140,
                height: 120,
                child: CustomPaint(
                  painter: _OfflineCloudRouterPainter(),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No internet connection',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.midnightNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Check your connection, then refresh the page.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 20),
              BouncyTap(
                onTap: isChecking
                    ? null
                    : () => _handleRefresh(context, connectivity),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppColors.royalBlue,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (isChecking) ...<Widget>[
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.royalBlue,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        'Refresh',
                        style: AppTheme.metadataTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.royalBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineCloudRouterPainter extends CustomPainter {
  const _OfflineCloudRouterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Soft ambient backdrop oval
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.54),
        width: w * 0.84,
        height: h * 0.72,
      ),
      Paint()..color = const Color(0xFFE0E7FF).withValues(alpha: 0.55),
    );

    // Subtle disconnected dashed arc between cloud & router
    final Paint dashPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.56),
      Offset(w * 0.50, h * 0.62),
      dashPaint,
    );
    canvas.drawLine(
      Offset(w * 0.50, h * 0.68),
      Offset(w * 0.50, h * 0.73),
      dashPaint,
    );

    // Minimalist geometric cloud body
    final Path cloudPath = Path()
      ..moveTo(w * 0.30, h * 0.52)
      ..cubicTo(w * 0.21, h * 0.52, w * 0.16, h * 0.44, w * 0.19, h * 0.36)
      ..cubicTo(w * 0.21, h * 0.28, w * 0.30, h * 0.25, w * 0.36, h * 0.28)
      ..cubicTo(w * 0.40, h * 0.16, w * 0.56, h * 0.14, w * 0.63, h * 0.25)
      ..cubicTo(w * 0.72, h * 0.24, w * 0.80, h * 0.32, w * 0.78, h * 0.42)
      ..cubicTo(w * 0.80, h * 0.48, w * 0.74, h * 0.52, w * 0.68, h * 0.52)
      ..close();

    canvas.drawPath(
      cloudPath,
      Paint()..color = Colors.white,
    );
    canvas.drawPath(
      cloudPath,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Sleek router bar below cloud
    final RRect routerBody = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.82),
        width: w * 0.46,
        height: h * 0.16,
      ),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      routerBody,
      Paint()..color = const Color(0xFF1E1B4B),
    );
    // Two router indicator dots
    canvas.drawCircle(
      Offset(w * 0.35, h * 0.82),
      2.5,
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawCircle(
      Offset(w * 0.42, h * 0.82),
      2.5,
      Paint()..color = const Color(0xFF2563EB),
    );

    // Crisp royal-blue circular badge with diagonal disconnect slash on cloud
    final Offset badgeCenter = Offset(w * 0.50, h * 0.37);
    canvas.drawCircle(
      badgeCenter,
      14,
      Paint()..color = const Color(0xFFEFF6FF),
    );
    canvas.drawCircle(
      badgeCenter,
      14,
      Paint()
        ..color = const Color(0xFF2563EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    final Paint slashPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(badgeCenter.dx - 5, badgeCenter.dy - 5),
      Offset(badgeCenter.dx + 5, badgeCenter.dy + 5),
      slashPaint,
    );
    canvas.drawLine(
      Offset(badgeCenter.dx + 5, badgeCenter.dy - 5),
      Offset(badgeCenter.dx - 5, badgeCenter.dy + 5),
      slashPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
