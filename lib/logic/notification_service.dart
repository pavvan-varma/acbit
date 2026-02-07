import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../data/models/habit.dart';

final notificationServiceProvider = Provider((ref) => NotificationService());

class NotificationService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notificationsPlugin.initialize(settings: initializationSettings);
  }

  Future<void> scheduleWaterReminders() async {
    // 90-minute interval from 9 AM to 9 PM
    for (int i = 0; i < 8; i++) {
      final hour = 9 + (i * 1.5).floor();
      final minute = (i % 2 == 0) ? 0 : 30;
      await _schedule(
        id: 100 + i,
        title: "Hydrate",
        body: "A quick sip to maintain the system.",
        hour: hour,
        minute: minute,
      );
    }
  }

  Future<void> schedulePhoneNudges(TimeOfDay wake, TimeOfDay sleep) async {
    // 30 min after wake
    final morningH = (wake.hour + (wake.minute + 30 >= 60 ? 1 : 0)) % 24;
    final morningM = (wake.minute + 30) % 60;

    await _schedule(
      id: 200,
      title: "Morning Peace",
      body: "The first 30 minutes are for you, not the screen.",
      hour: morningH,
      minute: morningM,
    );

    // 30 min before sleep
    final eveningTotalMinutes = sleep.hour * 60 + sleep.minute - 30;
    final eveningH = (eveningTotalMinutes ~/ 60) % 24;
    final eveningM = eveningTotalMinutes % 60;

    await _schedule(
      id: 201,
      title: "Unplug",
      body: "30 minutes until sleep. Rest your eyes.",
      hour: eveningH,
      minute: eveningM,
    );
  }

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'acbit_reminders',
          'Acbit Reminders',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleHabitReminders(
    String habitId,
    String title,
    ReminderType type, {
    TimeOfDay? time,
    int? intervalMinutes,
    required TimeOfDay wakeTime,
    required TimeOfDay sleepTime,
  }) async {
    final baseId = habitId.hashCode.abs() % 10000;

    if (type == ReminderType.exact && time != null) {
      await _schedule(
        id: baseId,
        title: title,
        body: "Time for your habit: $title",
        hour: time.hour,
        minute: time.minute,
      );
    } else if (type == ReminderType.interval && intervalMinutes != null) {
      // Schedule intervals within active window (wakeTime to sleepTime)
      int startTotalMinutes = wakeTime.hour * 60 + wakeTime.minute;
      int endTotalMinutes = sleepTime.hour * 60 + sleepTime.minute;

      // If sleep is after midnight (e.g. 01:00), endTotalMinutes < startTotalMinutes
      if (endTotalMinutes <= startTotalMinutes) {
        endTotalMinutes += 24 * 60;
      }

      int currentTotalMinutes = startTotalMinutes;
      int index = 0;

      while (currentTotalMinutes <= endTotalMinutes) {
        final hour = (currentTotalMinutes ~/ 60) % 24;
        final minute = currentTotalMinutes % 60;

        await _schedule(
          id: baseId * 100 + index,
          title: title,
          body: "Interval reminder: $title",
          hour: hour,
          minute: minute,
        );

        currentTotalMinutes += intervalMinutes;
        index++;
        if (index > 20) break; // Safety cap
      }
    }
  }

  Future<void> cancelHabitReminders(String habitId) async {
    final baseId = habitId.hashCode.abs() % 10000;
    // Cancel exact
    await _notificationsPlugin.cancel(id: baseId);
    // Cancel possible intervals (up to index 20)
    for (int i = 0; i < 21; i++) {
      await _notificationsPlugin.cancel(id: baseId * 100 + i);
    }
  }

  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
