import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/providers/connectivity_scope.dart';
import 'data/providers/learning_provider.dart';
import 'data/providers/learning_scope.dart';
import 'screens/splash_screen.dart';
import 'services/connectivity_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final LearningProvider learningProvider = LearningProvider();
  final ConnectivityService connectivityService = ConnectivityService();
  runApp(
    LearnoraApp(
      learningProvider: learningProvider,
      connectivityService: connectivityService,
    ),
  );
}

/// Root widget for the Learnora learning companion application.
///
/// Provides [LearningProvider] via [LearningScope] and [ConnectivityService] via
/// [ConnectivityScope] above [MaterialApp], opening into [SplashScreen].
class LearnoraApp extends StatefulWidget {
  /// Creates [LearnoraApp] with optional pre-created providers.
  const LearnoraApp({
    super.key,
    this.learningProvider,
    this.connectivityService,
  });

  /// Optional [LearningProvider] instance (created automatically if omitted).
  final LearningProvider? learningProvider;

  /// Optional [ConnectivityService] instance (created automatically if omitted).
  final ConnectivityService? connectivityService;

  @override
  State<LearnoraApp> createState() => _LearnoraAppState();
}

class _LearnoraAppState extends State<LearnoraApp> {
  late final LearningProvider _learningProvider;
  late final bool _ownsLearningProvider;
  late final ConnectivityService _connectivityService;
  late final bool _ownsConnectivityService;

  @override
  void initState() {
    super.initState();
    _ownsLearningProvider = widget.learningProvider == null;
    _learningProvider = widget.learningProvider ?? LearningProvider();

    _ownsConnectivityService = widget.connectivityService == null;
    _connectivityService = widget.connectivityService ?? ConnectivityService();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _connectivityService.initialize();
      }
    });
  }

  @override
  void dispose() {
    if (_ownsLearningProvider) {
      _learningProvider.dispose();
    }
    if (_ownsConnectivityService) {
      _connectivityService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LearningScope(
      provider: _learningProvider,
      child: ConnectivityScope(
        service: _connectivityService,
        child: MaterialApp(
          title: 'Learnora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
