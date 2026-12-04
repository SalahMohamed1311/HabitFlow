import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/habit_model.dart';

/// Uses inexact schedules: no Android exact-alarm special access is needed.
/// Each selected weekday is a weekly repeating request, at most 7 per habit.
/// iOS has a 64-request pending limit. We enforce 60 across both platforms
/// rather than silently allowing iOS to drop requests.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  static const maxRequests = 60;

  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    final local = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(local.identifier));
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_habitflow'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ));
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  Future<void> cancelAll() async {
    await initialize();
    await _plugin.cancelAll();
  }

  static List<int> weekdays(Habit habit) => [
        for (var day = 1; day <= 7; day++)
          if (habit.frequency == HabitFrequency.daily ||
              (habit.frequency == HabitFrequency.weekdays && day <= 5) ||
              (habit.frequency == HabitFrequency.weekends && day >= 6)) day,
      ];

  Future<void> sync(List<Habit> habits, {required bool enabled}) async {
    await initialize();
    // Re-resolve on foreground resume in case the user changed time zones.
    final local = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(local.identifier));
    final reminders = habits.where((habit) =>
        habit.deletedAt == null && !habit.isArchived && habit.reminderTime != null).toList();
    final requests = reminders.fold<int>(0, (sum, habit) => sum + weekdays(habit).length);
    if (enabled && requests > maxRequests) {
      // Clear stale requests rather than leaving reminders for deleted habits.
      await _plugin.cancelAll();
      throw StateError('Reminder limit exceeded ($requests/$maxRequests). '
          'Turn off some habit reminders; no reminders are currently scheduled.');
    }
    await _plugin.cancelAll();
    if (!enabled) return;
    try {
      for (final habit in reminders) {
        final parts = habit.reminderTime!.split(':');
        for (final weekday in weekdays(habit)) {
          final now = tz.TZDateTime.now(tz.local);
          var next = tz.TZDateTime(tz.local, now.year, now.month, now.day,
              int.parse(parts[0]), int.parse(parts[1]));
          while (next.weekday != weekday || !next.isAfter(now)) {
            next = tz.TZDateTime(tz.local, next.year, next.month, next.day + 1,
                int.parse(parts[0]), int.parse(parts[1]));
          }
          final id = habit.id! * 8 + weekday;
          if (id > 2147483647) throw StateError('Notification identifier limit reached.');
          await _plugin.zonedSchedule(
            id, 'Time for ${habit.title}',
            'A small step today is progress. Open HabitFlow to check in.', next,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'habitflow_reminders', 'Habit reminders',
                channelDescription: 'Your scheduled habit check-ins',
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            payload: 'habit:${habit.id}',
          );
        }
      }
    } catch (_) {
      await _plugin.cancelAll();
      rethrow;
    }
  }
}
