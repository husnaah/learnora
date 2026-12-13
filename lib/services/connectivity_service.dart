import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'reachability_probe_stub.dart'
    if (dart.library.io) 'reachability_probe_io.dart'
    if (dart.library.js_interop) 'reachability_probe_web.dart';

/// Monitors real-time network interface state via `connectivity_plus` paired
/// with platform-safe reachability checks (`InternetAddress.lookup` on native,
/// `navigator.onLine` on Flutter Web).
class ConnectivityService extends ChangeNotifier {
  /// Creates a [ConnectivityService].
  ConnectivityService({
    bool initialOnline = true,
    this.enablePlatformPlugin = true,
    this.reachabilityCheck,
  }) : isOnlineNotifier = ValueNotifier<bool>(initialOnline);

  /// Whether to attach `connectivity_plus` platform listeners.
  final bool enablePlatformPlugin;

  /// Optional reachability probe override for tests.
  final Future<bool> Function()? reachabilityCheck;

  /// Reactive notifier reflecting real-time internet reachability.
  final ValueNotifier<bool> isOnlineNotifier;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isChecking = false;
  bool _isDisposed = false;
  bool _initialized = false;
  int _recoveryEpoch = 0;

  /// Whether the device currently has a verified internet connection.
  bool get isOnline => isOnlineNotifier.value;

  /// Whether a connectivity/reachability check is currently running.
  bool get isChecking => _isChecking;

  /// Incremented whenever connectivity recovers (`false -> true`) so images
  /// automatically reload without requiring an app restart.
  int get recoveryEpoch => _recoveryEpoch;

  /// Starts listening to connectivity changes and runs an initial check.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    if (!enablePlatformPlugin) {
      return;
    }

    try {
      _subscription = Connectivity().onConnectivityChanged.listen(
        (List<ConnectivityResult> results) {
          _handleConnectivityResults(results);
        },
      );
      await checkNow();
    } on MissingPluginException {
      // Test environments without platform channels retain initialOnline.
    } on PlatformException {
      // Ignore platform channel unavailability gracefully.
    }
  }

  /// Checks network interface status and internet reachability immediately.
  Future<bool> checkNow() async {
    if (_isChecking) return isOnline;

    _isChecking = true;
    _notifyAll();

    final Future<bool> Function()? probe = reachabilityCheck;
    bool nextOnline = isOnline;

    try {
      if (enablePlatformPlugin) {
        final List<ConnectivityResult> results =
            await Connectivity().checkConnectivity();
        final bool hasTransport = results.isNotEmpty &&
            !results.every((ConnectivityResult r) => r == ConnectivityResult.none);
        if (!hasTransport) {
          nextOnline = false;
        } else if (kIsWeb) {
          nextOnline = await (probe ?? checkPlatformReachability)();
        } else {
          nextOnline = await (probe ?? checkPlatformReachability)();
        }
      } else if (probe != null) {
        nextOnline = await probe();
      }
    } on MissingPluginException {
      if (probe != null) {
        nextOnline = await probe();
      }
    } on PlatformException {
      if (probe != null) {
        nextOnline = await probe();
      }
    } catch (_) {
      // Never mistakenly drop offline on Web if probe encounters an unexpected
      // environment quirk.
      if (kIsWeb) {
        nextOnline = await checkPlatformReachability();
      }
    } finally {
      final bool wasOffline = !isOnline;
      isOnlineNotifier.value = nextOnline;
      if (wasOffline && nextOnline) {
        _recoveryEpoch += 1;
      }
      _isChecking = false;
      _notifyAll();
    }

    return isOnline;
  }

  Future<void> _handleConnectivityResults(
    List<ConnectivityResult> results,
  ) async {
    final bool hasTransport = results.isNotEmpty &&
        !results.every((ConnectivityResult r) => r == ConnectivityResult.none);
    if (!hasTransport) {
      setOnline(false);
      return;
    }
    await checkNow();
  }

  /// Updates online state directly (useful for tests simulating Wi-Fi toggles).
  void setOnline(bool online) {
    if (isOnlineNotifier.value == online) return;
    final bool wasOffline = !isOnlineNotifier.value;
    isOnlineNotifier.value = online;
    if (wasOffline && online) {
      _recoveryEpoch += 1;
    }
    _notifyAll();
  }

  void _notifyAll() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription?.cancel();
    isOnlineNotifier.dispose();
    super.dispose();
  }
}
