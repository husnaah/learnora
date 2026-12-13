/// Fallback reachability probe when neither `dart:io` nor `dart:js_interop`
/// is available.
Future<bool> checkPlatformReachability() async => true;
