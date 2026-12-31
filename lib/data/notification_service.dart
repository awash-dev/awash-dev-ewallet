import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Local expiry notifications. No server is used.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const _reminderId = 1001;
  static const _dailyId = 1002;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
        ),
      );
      _initialized = true;
    } catch (_) {
      // Notifications are optional; the app still works without them.
    }
  }

  static NotificationDetails _details() => const NotificationDetails(
    android: AndroidNotificationDetails(
      'expiry_reminders',
      'Expiry reminders',
      channelDescription: 'Alerts for documents that expire soon',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Requests notification permission. On the web this must be triggered by a
  /// user action (for example, tapping the notifications switch).
  static Future<bool> requestPermission() async {
    try {
      await init();
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        if (web == null) return false;
        if (web.permissionStatus == WebNotificationPermission.granted) {
          return true;
        }
        final granted = await web.requestNotificationsPermission();
        return granted == true ||
            web.permissionStatus == WebNotificationPermission.granted;
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
      return true;
    } catch (_) {
      return !kIsWeb;
    }
  }

  /// Shows one expiry reminder notification immediately. Does nothing on the
  /// web when the browser permission has not been granted yet.
  static Future<void> showExpiryReminder({
    required String title,
    required String body,
  }) async {
    try {
      await init();
      if (kIsWeb) {
        final web = _plugin
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        if (web == null ||
            web.permissionStatus != WebNotificationPermission.granted) {
          return;
        }
      }
      await _plugin.show(
        id: _reminderId,
        title: title,
        body: body,
        notificationDetails: _details(),
      );
    } catch (_) {
      // Ignore failures (for example on unsupported platforms).
    }
  }

  /// Schedules a repeating daily reminder on Android/iOS. Browsers do not
  /// support scheduled notifications, so this is a no-op on the web.
  static Future<void> scheduleDailyReminder({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    try {
      await init();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await android?.requestNotificationsPermission();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        await ios?.requestPermissions(alert: true, badge: true, sound: true);
      }
      await _plugin.periodicallyShow(
        id: _dailyId,
        title: title,
        body: body,
        repeatInterval: RepeatInterval.daily,
        notificationDetails: _details(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Scheduling is best-effort; the in-app reminders list always works.
    }
  }

  /// Cancels the repeating daily reminder.
  static Future<void> cancelDailyReminder() async {
    if (kIsWeb) return;
    try {
      await init();
      await _plugin.cancel(id: _dailyId);
    } catch (_) {
      // Nothing scheduled or platform not available.
    }
  }
}
