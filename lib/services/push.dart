import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:herhealth/services/api_service.dart';

/// PUSH NOTIFICATIONS (Firebase Cloud Messaging, free).
///
/// Every phone gets a "token" from Firebase. After login the app sends that token to
/// our backend (POST /api/notifications/device-token). When the backend creates a
/// notification for the user (new request, payment, consultation starts soon ...)
/// it also sends it to this token, so it appears in the phone's notification bar
/// even when the app is closed.
///
/// Push is used on phones only. In the browser the app relies on the in-app
/// notification list. If anything here fails, the app keeps working without push.
class Push {
  static String? _token;

  /// Call after a successful login.
  static Future<void> register() async {
    if (kIsWeb) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(); // Android 13+ and iOS show a question
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      _token = await messaging.getToken();
      if (_token == null) return;
      await ApiService.post('notifications/device-token', {'token': _token});

      // Firebase sometimes replaces the token; keep the backend up to date
      messaging.onTokenRefresh.listen((token) async {
        _token = token;
        try {
          await ApiService.post('notifications/device-token', {'token': token});
        } catch (_) {}
      });
    } catch (_) {
      // no Google Play services, no network ...: in-app notifications still work
    }
  }

  /// Call before logout, while the login token is still valid.
  static Future<void> unregister() async {
    if (kIsWeb || _token == null) return;
    try {
      await ApiService.deleteWithBody('notifications/device-token', {'token': _token});
    } catch (_) {}
    _token = null;
  }
}
