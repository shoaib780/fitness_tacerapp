// lib/data/services/notification_service.dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Cross‑platform NotificationService:
/// - Android: uses flutter_local_notifications (local notifications).
/// - Web: safely no‑ops (does nothing), so app runs without crashes.
///
/// NOTE:
///  • Make sure Android Manifest has POST_NOTIFICATIONS permission (Android 13+).
///  • In android/app/build.gradle enable desugaring and Java 17:
///      compileOptions { sourceCompatibility JavaVersion.VERSION_17
///                       targetCompatibility JavaVersion.VERSION_17
///                       coreLibraryDesugaringEnabled true }
///    and add dependency:
///      coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.5'
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  // Android 8+ notification channel
  static const String _channelId = 'fitness_daily_channel';
  static const String _channelName = 'Daily Fitness';
  static const String _channelDesc = 'Daily reminders and goal alerts';

  /// Initialize notifications.
  /// On Web: returns immediately (no-ops).
  static Future<void> init() async {
    if (kIsWeb) return; // Web: skip

    // Timezone init (required for zonedSchedule)
    tz.initializeTimeZones();

    // Plugin init
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    // Channel create (Android 8+)
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Android 13+ runtime notification permission
    final status = await Permission.notification.status;
    if (status.isDenied || status.isRestricted || status.isLimited) {
      await Permission.notification.request();
    }
  }

  /// Show an immediate notification (Android only).
  static Future<void> showNow({
    required String title,
    required String body,
    int id = 1001,
  }) async {
    if (kIsWeb) return; // Web: skip

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(id, title, body, details);
  }

  /// Schedule a daily reminder at [hour]:[minute] (Android only).
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    int id = 2001,
    String title = 'Time to log your activity',
    String body = 'Don’t forget today’s workout!',
  }) async {
    if (kIsWeb) return; // Web: skip

    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Helper: schedule from "HH:mm" string (e.g., "20:00") (Android only).
  static Future<void> scheduleDailyFromString(String hhmm, {
    int id = 2001,
  }) async {
    if (kIsWeb) return; // Web: skip
    final parts = hhmm.split(':');
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    await scheduleDailyReminder(hour: h, minute: m, id: id);
  }

  /// One-shot schedule after [seconds] (Android only; useful for quick tests).
  static Future<void> scheduleInSeconds(int seconds, {
    int id = 9999,
    String title = 'Test',
    String body = 'Fires in a few seconds',
  }) async {
    if (kIsWeb) return; // Web: skip

    final when = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel a specific notification by id.
  static Future<void> cancel(int id) async {
    if (kIsWeb) return; // Web: skip
    await _plugin.cancel(id);
  }

  /// Cancel all notifications.
  static Future<void> cancelAll() async {
    if (kIsWeb) return; // Web: skip
    await _plugin.cancelAll();
  }
}