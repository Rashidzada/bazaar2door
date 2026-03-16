import 'package:flutter/foundation.dart';

class PlatformHelper {
  static bool get isWindows => defaultTargetPlatform == TargetPlatform.windows;
  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;
  static bool get isMobile => isAndroid || defaultTargetPlatform == TargetPlatform.iOS;
  static bool get isDesktop => isWindows || defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.linux;
}
