import 'package:flutter/material.dart';

/// Unified, scalable Learnora brand logo used across the Splash Screen,
/// Login Screen, and launcher icon master artwork.
class LearnoraLogo extends StatelessWidget {
  /// Creates a [LearnoraLogo].
  const LearnoraLogo({
    super.key,
    this.size = 76,
    this.borderRadius = 22,
  });

  /// Square dimensions of the brand badge.
  final double size;

  /// Corner radius of the badge.
  final double borderRadius;

  /// Official multi-stop royal-blue to deep-indigo brand gradient.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFF1E1B4B),
      Color(0xFF2563EB),
      Color(0xFF4F46E5),
    ],
    stops: <double>[0.0, 0.56, 1.0],
  );

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: brandGradient,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0x332563EB),
            blurRadius: size * 0.34,
            offset: Offset(0, size * 0.14),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Center(
        child: SizedBox(
          width: size * 0.54,
          height: size * 0.54,
          child: const CustomPaint(
            painter: LearnoraLogoPainter(),
          ),
        ),
      ),
    );
  }
}

/// Pure-white geometric open-book + play-prism emblem scaled proportionally
/// for both small in-app badges (`46px` / `76px`) and `1024px` launcher icons.
class LearnoraLogoPainter extends CustomPainter {
  /// Creates a [LearnoraLogoPainter].
  const LearnoraLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Stylized open book wings at the base
    final Paint bookPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.095).clamp(1.8, w * 0.12)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path bookPath = Path()
      ..moveTo(w * 0.08, h * 0.62)
      ..quadraticBezierTo(w * 0.28, h * 0.66, w * 0.50, h * 0.84)
      ..quadraticBezierTo(w * 0.72, h * 0.66, w * 0.92, h * 0.62);

    canvas.drawPath(bookPath, bookPaint);

    // Subtle secondary open-page accent underneath
    final Paint pageAccentPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.065).clamp(1.3, w * 0.09)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path innerBookPath = Path()
      ..moveTo(w * 0.16, h * 0.77)
      ..quadraticBezierTo(w * 0.33, h * 0.80, w * 0.50, h * 0.93)
      ..quadraticBezierTo(w * 0.67, h * 0.80, w * 0.84, h * 0.77);

    canvas.drawPath(innerBookPath, pageAccentPaint);

    // 2. Crisp centered rounded play prism floating above the open book
    final RRect prismBack = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.34),
        width: w * 0.52,
        height: h * 0.44,
      ),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(
      prismBack,
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    final Path triangle = Path()
      ..moveTo(w * 0.41, h * 0.20)
      ..lineTo(w * 0.65, h * 0.34)
      ..lineTo(w * 0.41, h * 0.48)
      ..close();

    canvas.drawPath(
      triangle,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
