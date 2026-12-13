import 'package:flutter/material.dart';

import '../../services/connectivity_service.dart';

/// Exposes a [ConnectivityService] to descendant widgets via Flutter's
/// built-in [InheritedNotifier].
class ConnectivityScope extends InheritedNotifier<ConnectivityService> {
  /// Creates a [ConnectivityScope].
  const ConnectivityScope({
    super.key,
    required ConnectivityService service,
    required super.child,
  }) : super(notifier: service);

  /// Returns the [ConnectivityService] and subscribes [context] to changes.
  static ConnectivityService of(BuildContext context) {
    final ConnectivityScope? scope =
        context.dependOnInheritedWidgetOfExactType<ConnectivityScope>();
    assert(scope != null, 'No ConnectivityScope found in the widget tree.');
    return scope!.notifier!;
  }

  /// Returns the [ConnectivityService] if present, or `null` otherwise.
  static ConnectivityService? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ConnectivityScope>()
        ?.notifier;
  }

  /// Returns the [ConnectivityService] without subscribing to rebuilds.
  static ConnectivityService read(BuildContext context) {
    final ConnectivityScope? scope =
        context.getInheritedWidgetOfExactType<ConnectivityScope>();
    assert(scope != null, 'No ConnectivityScope found in the widget tree.');
    return scope!.notifier!;
  }
}
