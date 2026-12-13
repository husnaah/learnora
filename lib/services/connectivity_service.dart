import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Monitors real-time network interface state via `connectivity_plus` paired
/// with an actual DNS reachability lookup (`InternetAddress.lookup('example.com')`)
/// so both disconnected Wi-Fi and captive/no-internet routers are detected.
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
        final bool hasTransport = results.any(
          (ConnectivityResult r) => r != ConnectivityResult.none,
        );
        if (!hasTransport) {
          nextOnline = false;
        } else {
          nextOnline = await (probe ?? _defaultReachabilityProbe)();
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
    final bool hasTransport = results.any(
      (ConnectivityResult r) => r != ConnectivityResult.none,
    );
    if (!hasTransport) {
      setOnline(false);
      return;
    }
    await checkNow();
  }

  Future<bool> _defaultReachabilityProbe() async {
    try {
      final List<InternetAddress> addresses = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(milliseconds: 2500));
      return addresses.isNotEmpty && addresses.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (_) {
      return false;
    }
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
