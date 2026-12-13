import 'dart:js_interop';

@JS('navigator.onLine')
external bool? get _navigatorOnLine;

/// Flutter Web reachability check using `window.navigator.onLine` without
/// `dart:io` or cross-origin requests that fail under browser CORS rules.
Future<bool> checkPlatformReachability() async {
  return _navigatorOnLine ?? true;
}
