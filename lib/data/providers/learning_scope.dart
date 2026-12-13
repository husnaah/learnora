import 'package:flutter/material.dart';

import 'learning_provider.dart';

/// Exposes a [LearningProvider] to descendant widgets using Flutter's built-in
/// [InheritedNotifier], avoiding external state-management dependencies.
class LearningScope extends InheritedNotifier<LearningProvider> {
  /// Creates a [LearningScope] providing [provider] to [child].
  const LearningScope({
    super.key,
    required LearningProvider provider,
    required super.child,
  }) : super(notifier: provider);

  /// Returns the [LearningProvider] and subscribes the calling widget to
  /// rebuild whenever progress state changes.
  static LearningProvider of(BuildContext context) {
    final LearningScope? scope =
        context.dependOnInheritedWidgetOfExactType<LearningScope>();
    assert(scope != null, 'No LearningScope found in the widget tree.');
    return scope!.notifier!;
  }

  /// Returns the [LearningProvider] without subscribing the calling widget to
  /// rebuilds. Ideal inside callbacks such as `onPressed`.
  static LearningProvider read(BuildContext context) {
    final LearningScope? scope =
        context.getInheritedWidgetOfExactType<LearningScope>();
    assert(scope != null, 'No LearningScope found in the widget tree.');
    return scope!.notifier!;
  }
}
