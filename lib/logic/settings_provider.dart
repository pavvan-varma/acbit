import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repository.dart';
import 'habit_provider.dart';
import 'notification_service.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

class SettingsState {
  final ThemeMode themeMode;
  final TimeOfDay wakeTime;
  final TimeOfDay sleepTime;
  final bool notificationsEnabled;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.wakeTime = const TimeOfDay(hour: 7, minute: 0),
    this.sleepTime = const TimeOfDay(hour: 22, minute: 0),
    this.notificationsEnabled = true,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    TimeOfDay? wakeTime,
    TimeOfDay? sleepTime,
    bool? notificationsEnabled,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      wakeTime: wakeTime ?? this.wakeTime,
      sleepTime: sleepTime ?? this.sleepTime,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  late HiveRepository _repo;
  late NotificationService _notifs;

  @override
  SettingsState build() {
    _repo = ref.watch(repositoryProvider);
    _notifs = ref.watch(notificationServiceProvider);
    return _loadSettings();
  }

  SettingsState _loadSettings() {
    final box = _repo.settingsBox;
    final themeIndex = box.get('themeMode', defaultValue: 0);
    final wakeH = box.get('wakeH', defaultValue: 7);
    final wakeM = box.get('wakeM', defaultValue: 0);
    final sleepH = box.get('sleepH', defaultValue: 22);
    final sleepM = box.get('sleepM', defaultValue: 0);
    final notif = box.get('notificationsEnabled', defaultValue: true);

    return SettingsState(
      themeMode: ThemeMode.values[themeIndex],
      wakeTime: TimeOfDay(hour: wakeH, minute: wakeM),
      sleepTime: TimeOfDay(hour: sleepH, minute: sleepM),
      notificationsEnabled: notif,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repo.settingsBox.put('themeMode', mode.index);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setWakeTime(TimeOfDay time) async {
    await _repo.settingsBox.put('wakeH', time.hour);
    await _repo.settingsBox.put('wakeM', time.minute);
    state = state.copyWith(wakeTime: time);
    await _reschedule();
  }

  Future<void> setSleepTime(TimeOfDay time) async {
    await _repo.settingsBox.put('sleepH', time.hour);
    await _repo.settingsBox.put('sleepM', time.minute);
    state = state.copyWith(sleepTime: time);
    await _reschedule();
  }

  Future<void> toggleNotifications(bool enable) async {
    await _repo.settingsBox.put('notificationsEnabled', enable);
    state = state.copyWith(notificationsEnabled: enable);
    if (enable) {
      await _reschedule();
    } else {
      await _notifs.cancelAll();
    }
  }

  Future<void> _reschedule() async {
    if (!state.notificationsEnabled) return;
    await _notifs.cancelAll();
    await _notifs.scheduleWaterReminders();
    await _notifs.schedulePhoneNudges(state.wakeTime, state.sleepTime);
    await ref.read(habitsProvider.notifier).rescheduleAllNotifications(state);
  }
}
