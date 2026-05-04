// Web stub for FcmService — Firebase Messaging web'de bu şekilde çalışmaz.
// dart.library.html koşulunda bu dosya import edilir.

import 'package:flutter/foundation.dart';

/// FcmService web stub — tüm metodlar no-op
class FcmService {
  FcmService._();
  static Future<void> initialize() async {}
  static Future<void> onUserLogin(String uid) async {}
  static Future<void> onUserLogout(String uid) async {}
}

/// Web'de background handler yok
Future<void> firebaseMessagingBackgroundHandler(dynamic message) async {
  debugPrint('Web: background message handler not supported');
}
