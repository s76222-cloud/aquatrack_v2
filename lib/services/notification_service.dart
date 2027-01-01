import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'aquatrack_reminders',
      'Hydration Reminders',
      channelDescription: 'Daily water intake reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  Future<void> showTestNotification() async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        0,
        'Time to hydrate!',
        'Take a sip of water to keep your AquaTrack streak going.',
        _channelDetails,
      );
    } catch (e) {
      debugPrint('showTestNotification error: $e');
    }
  }

  Future<void> scheduleDailyReminders(List<TimeOfDay> times) async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      final now = tz.TZDateTime.now(tz.local);

      for (int i = 0; i < times.length; i++) {
        final t = times[i];
        var scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          t.hour,
          t.minute,
        );
        if (scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }

        await _plugin.zonedSchedule(
          i + 1,
          'AquaTrack Reminder',
          'Time to drink some water and log it!',
          scheduled,
          _channelDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (e) {
      debugPrint('scheduleDailyReminders error: $e');
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('cancelAll error: $e');
    }
  }
}
