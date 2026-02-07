import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/habit.dart';
import '../data/repository.dart';
import 'notification_service.dart';
import 'settings_provider.dart';

// Provider to access the repository
final repositoryProvider = Provider<HiveRepository>((ref) => HiveRepository());

// Provider for the list of *available* habits (unlocked)
final habitsProvider = NotifierProvider<HabitNotifier, List<Habit>>(
  HabitNotifier.new,
);

class HabitNotifier extends Notifier<List<Habit>> {
  late HiveRepository _repo;

  @override
  List<Habit> build() {
    _repo = ref.watch(repositoryProvider);
    _initializeDefaultsIfNeeded();
    return _getPrescribedHabits();
  }

  void _initializeDefaultsIfNeeded() {
    final defaults = Habit.defaultHabits;
    final defaultIds = defaults.map((h) => h.id).toSet();

    // 1. Remove habits that are no longer in defaults
    final existingIds = _repo.habitsBox.keys.cast<String>().toList();
    for (var id in existingIds) {
      if (!defaultIds.contains(id)) {
        _repo.habitsBox.delete(id);
        ref.read(notificationServiceProvider).cancelHabitReminders(id);
      }
    }

    // 2. Sync defaults (add or update titles/clarifiers)
    for (var defaultHabit in defaults) {
      final existingHabit = _repo.habitsBox.get(defaultHabit.id);
      if (existingHabit == null) {
        _repo.habitsBox.put(defaultHabit.id, defaultHabit);
      } else {
        if (existingHabit.title != defaultHabit.title ||
            existingHabit.clarifier != defaultHabit.clarifier) {
          final updatedHabit = existingHabit.copyWith(
            title: defaultHabit.title,
            clarifier: defaultHabit.clarifier,
          );
          _repo.habitsBox.put(updatedHabit.id, updatedHabit);
        }
      }
    }

    if (_repo.habitsBox.isEmpty || _repo.installDate == null) {
      _repo.setInstallDate(DateTime.now());
    }

    // Ensure all habits (especially new defaults) have their reminders scheduled
    final settings = ref.read(settingsProvider);
    if (settings.notificationsEnabled) {
      rescheduleAllNotifications(settings);
    }
  }

  List<Habit> _getPrescribedHabits() {
    // SHOW ALL HABITS FROM DAY 1 - no gradual unlocking
    final allHabits = _repo.habitsBox.values.toList();

    final today = DateTime.now();
    final dateToday = DateTime(today.year, today.month, today.day);

    // Identify "Resurfaced" habits (Missed twice in a row)
    final dateYesterday = dateToday.subtract(const Duration(days: 1));
    final dateDayBefore = dateToday.subtract(const Duration(days: 2));

    final recordYesterday = _repo.getRecord(dateYesterday);
    final recordDayBefore = _repo.getRecord(dateDayBefore);

    final resurfacedIds = <String>{};
    for (var habit in allHabits) {
      // Check if missed both days
      final missedYest = !recordYesterday.completedHabitIds.contains(habit.id);
      final missedDayBefore = !recordDayBefore.completedHabitIds.contains(
        habit.id,
      );

      // Never Miss Twice: If you missed it twice, it's CRITICAL now
      if (missedYest && missedDayBefore) {
        resurfacedIds.add(habit.id);
      }
    }

    // Sort: Resurfaced first, then by importance (lower daysToUnlock = more foundational)
    allHabits.sort((a, b) {
      final aResurfaced = resurfacedIds.contains(a.id);
      final bResurfaced = resurfacedIds.contains(b.id);

      if (aResurfaced && !bResurfaced) return -1;
      if (!aResurfaced && bResurfaced) return 1;

      // Sort by daysToUnlock ascending (foundational habits first)
      return a.daysToUnlock.compareTo(b.daysToUnlock);
    });

    // Mark top 3 as Active (Today), others as Stabilizing (Background)
    return allHabits.asMap().entries.map((entry) {
      final index = entry.key;
      final habit = entry.value;
      // Cap at 3, UNLESS we have more than 3 resurfaced habits (Crisis mode)
      // If we have 4 resurfaced habits, all 4 stay active.
      final activeCount = resurfacedIds.length > 3 ? resurfacedIds.length : 3;

      return habit.copyWith(isBackground: index >= activeCount);
    }).toList();
  }

  int get daysSinceInstall {
    final installDate = _repo.installDate ?? DateTime.now();
    final today = DateTime.now();
    final d1 = DateTime(installDate.year, installDate.month, installDate.day);
    final d2 = DateTime(today.year, today.month, today.day);
    return d2.difference(d1).inDays;
  }

  String get currentPhase {
    final days = daysSinceInstall;
    if (days <= 7) return "Foundation";
    if (days <= 21) return "Stacking";
    if (days <= 66) return "Systemizing";
    return "Identity";
  }

  Future<void> updateHabitTrigger({
    required String habitId,
    required ReminderType type,
    TimeOfDay? time,
    int? intervalMinutes,
  }) async {
    final habit = _repo.habitsBox.get(habitId);
    if (habit == null) return;

    final updatedHabit = habit.copyWith(
      reminderType: type,
      scheduledHour: time?.hour,
      scheduledMinute: time?.minute,
      intervalMinutes: intervalMinutes,
    );

    await _repo.habitsBox.put(habitId, updatedHabit);
    state = _getPrescribedHabits();

    final settings = ref.read(settingsProvider);
    final notif = ref.read(notificationServiceProvider);

    // Schedule in background (avoid blocking the UI/state refresh)
    _updateNotificationsForHabit(notif, updatedHabit, settings);
  }

  Future<void> _updateNotificationsForHabit(
    NotificationService notif,
    Habit habit,
    SettingsState settings,
  ) async {
    await notif.cancelHabitReminders(habit.id);

    if (habit.reminderType == ReminderType.exact &&
        habit.scheduledHour != null) {
      await notif.scheduleHabitReminders(
        habit.id,
        habit.title,
        habit.reminderType,
        time: TimeOfDay(
          hour: habit.scheduledHour!,
          minute: habit.scheduledMinute!,
        ),
        wakeTime: settings.wakeTime,
        sleepTime: settings.sleepTime,
      );
    } else if (habit.reminderType == ReminderType.interval &&
        habit.intervalMinutes != null) {
      await notif.scheduleHabitReminders(
        habit.id,
        habit.title,
        habit.reminderType,
        intervalMinutes: habit.intervalMinutes,
        wakeTime: settings.wakeTime,
        sleepTime: settings.sleepTime,
      );
    }
  }

  Future<void> rescheduleAllNotifications(SettingsState settings) async {
    final notif = ref.read(notificationServiceProvider);
    for (var habit in _repo.habitsBox.values) {
      await notif.cancelHabitReminders(habit.id);
      if (habit.reminderType == ReminderType.exact &&
          habit.scheduledHour != null) {
        await notif.scheduleHabitReminders(
          habit.id,
          habit.title,
          habit.reminderType,
          time: TimeOfDay(
            hour: habit.scheduledHour!,
            minute: habit.scheduledMinute!,
          ),
          wakeTime: settings.wakeTime,
          sleepTime: settings.sleepTime,
        );
      } else if (habit.reminderType == ReminderType.interval &&
          habit.intervalMinutes != null) {
        await notif.scheduleHabitReminders(
          habit.id,
          habit.title,
          habit.reminderType,
          intervalMinutes: habit.intervalMinutes,
          wakeTime: settings.wakeTime,
          sleepTime: settings.sleepTime,
        );
      }
    }
  }
}
