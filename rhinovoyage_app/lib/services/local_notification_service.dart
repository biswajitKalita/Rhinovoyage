import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Manages mobile home-screen banner & lock-screen notifications.
class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const String _channelId = 'rhinovoyage_alerts';
  static const String _channelName = 'RhinoVoyage Trip Alerts';
  static const String _channelDesc =
      'Booking confirmations, driver updates, and travel alerts on your home & lock screen.';

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _plugin.initialize(settings: initSettings);

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        // Request Android 13+ notification permission
        await androidPlugin.requestNotificationsPermission();

        // Create high-importance channel visible on home screen & lock screen
        const channel = AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );
        await androidPlugin.createNotificationChannel(channel);
      }
      _initialized = true;
    } catch (_) {
      // Safe no-op on unsupported platforms (desktop/web)
    }
  }

  /// Displays a high-priority notification on both the home screen banner and lock screen.
  static Future<void> showNotification({
    required String title,
    required String body,
    int? id,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(''),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.show(
        id: id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  static Future<void> showBookingSent({
    required String summaryTitle,
    String? refCode,
  }) {
    final prefix = (refCode != null && refCode.isNotEmpty) ? '[$refCode] ' : '';
    return showNotification(
      title: 'Booking Request Sent · RhinoVoyage',
      body:
          '$prefix$summaryTitle — Our executive will call you shortly to confirm your fare and driver.',
    );
  }
}
