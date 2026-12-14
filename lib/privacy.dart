import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('selayu/privacy');

/// Blocks screenshots and the recent-apps preview while secrets are on screen.
/// Only Android release builds apply it, so debug builds can still be
/// screen-recorded for demos. Build with --dart-define=STORE_SCREENSHOTS=true
/// to capture store screenshots from a signed release build.
const _storeScreenshots = bool.fromEnvironment('STORE_SCREENSHOTS');

Future<void> setSecureScreen(bool secure) async {
  if (!kReleaseMode || _storeScreenshots) return;
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await _channel.invokeMethod<void>('setSecure', secure);
  } on PlatformException catch (error) {
    debugPrint('Could not change screen privacy: $error');
  } on MissingPluginException {
    // Not available in widget tests.
  }
}
