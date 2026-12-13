import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/learnora_logo_mark.dart';
import '../widgets/learnora_logo.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// Sleek, fast animated Splash Screen serving as Learnora's entry route.
///
/// Checks persisted progress and auth status in [SharedPreferences], animates
/// the brand emblem, wordmark, and minimal bottom bar, then fades cleanly into
/// [MainShell] (if signed in) or [LoginScreen].
class SplashScreen extends StatefulWidget {
  /// Creates a [SplashScreen].
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _progressController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  bool _startedRouting = false;
  Timer? _routeTimer;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _logoScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.78, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    // 180ms delay + 450ms entrance -> ~0.26..0.90 of 700ms controller
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.26, 0.90, curve: Curves.easeOutCubic),
      ),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.26, 0.90, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
    _progressController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_startedRouting) {
        _startedRouting = true;
        _prepareAndRoute();
      }
    });
  }

  void _prepareAndRoute() {
    final LearningProvider provider = LearningScope.read(context);
    final Future<bool> loadFuture = provider.loadProgress();

    _routeTimer = Timer(const Duration(milliseconds: 1800), () async {
      await loadFuture;
      if (!mounted) return;

      final Widget target =
          provider.isLoggedIn ? const MainShell() : const LoginScreen();

      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 350),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          pageBuilder: (
            BuildContext _,
            Animation<double> _,
            Animation<double> _,
          ) =>
              target,
          transitionsBuilder: (
            BuildContext _,
            Animation<double> animation,
            Animation<double> _,
            Widget child,
          ) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _routeTimer?.cancel();
    _entranceController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LearnoraAmbientCanvas(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        FadeTransition(
                          opacity: _logoOpacity,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: const LearnoraLogo(
                              size: 76,
                              borderRadius: 22,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        AnimatedBuilder(
                          animation: _entranceController,
                          builder: (BuildContext context, Widget? child) {
                            return Opacity(
                              opacity: _textOpacity.value,
                              child: Transform.translate(
                                offset: _textSlide.value,
                                child: child,
                              ),
                            );
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'Learnora',
                                style: textTheme.headlineLarge?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.midnightNavy,
                                  letterSpacing: -0.6,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Your Personal Video Learning Companion',
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: Container(
                        width: 120,
                        height: 3,
                        color: AppColors.slateBorder,
                        alignment: Alignment.centerLeft,
                        child: AnimatedBuilder(
                          animation: _progressController,
                          builder: (BuildContext _, Widget? _) {
                            final double t = Curves.easeOutCubic
                                .transform(_progressController.value);
                            return FractionallySizedBox(
                              widthFactor: t.clamp(0.0, 1.0),
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppColors.royalBlue,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'LEARNORA STUDIO',
                      style: AppTheme.metadataTextStyle.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 1.1,
                      ),
                    ),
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
