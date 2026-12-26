import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_notification_service.dart';

/// Top-level handler for FCM messages received when the app is in background or terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();
    if (title != null && body != null) {
      await LocalNotificationService.init();
      await LocalNotificationService.showNotification(title: title, body: body);
    }
  } catch (_) {}
}

/// Manages Firebase Cloud Messaging (FCM) push notifications for RhinoVoyage.
/// Gracefully stays inactive until `android/app/google-services.json` is added.
class FirebaseNotificationService {
  static bool _initialized = false;
  static String? _fcmToken;

  static String? get fcmToken => _fcmToken;

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      await Firebase.initializeApp();

      // Background / lock-screen handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;

      // Request notification permissions (Android 13+ & iOS)
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        announcement: true,
      );

      // Show heads-up alerts even when app is in foreground on iOS
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Save FCM token locally so it can be linked to the backend user profile
      _fcmToken = await messaging.getToken();
      if (_fcmToken != null && _fcmToken!.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', _fcmToken!);
        debugPrint('[FCM] Device token saved.');
      }

      // Keep token updated if Firebase rotates it
      messaging.onTokenRefresh.listen((newToken) async {
        _fcmToken = newToken;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', newToken);
      });

      // Forward foreground FCM messages to high-priority local notification banner
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ??
            message.data['title']?.toString() ??
            'RhinoVoyage Update';
        final body = message.notification?.body ??
            message.data['body']?.toString() ??
            '';
        if (body.isNotEmpty) {
          LocalNotificationService.showNotification(title: title, body: body);
        }
      });

      _initialized = true;
    } catch (e) {
      // Safe fallback when google-services.json is not yet placed in android/app/
      debugPrint(
        '[FCM] Firebase not configured yet (add android/app/google-services.json to enable cloud push).',
      );
    }
  }
}
