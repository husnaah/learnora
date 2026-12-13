import 'dart:async';
import 'dart:io';

/// Native mobile/desktop reachability check via DNS lookup (`example.com`).
Future<bool> checkPlatformReachability() async {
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
