import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/day_record.dart';
import '../data/repository.dart';
import 'habit_provider.dart'; // for repositoryProvider

// Key provider for the date we are looking at (usually today)
final selectedDateProvider = NotifierProvider<DateNotifier, DateTime>(
  DateNotifier.new,
);

class DateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void setDate(DateTime date) {
    state = DateTime(date.year, date.month, date.day);
  }
}

// The record for the selected date
final dayRecordProvider = NotifierProvider<DayRecordNotifier, DayRecord>(
  DayRecordNotifier.new,
);

class DayRecordNotifier extends Notifier<DayRecord> {
  late HiveRepository _repo;

  @override
  DayRecord build() {
    final date = ref.watch(selectedDateProvider);
    _repo = ref.watch(repositoryProvider);
    return _repo.getRecord(date);
  }

  Future<void> toggleHabit(String habitId) async {
    final currentList = List<String>.from(state.completedHabitIds);
    if (currentList.contains(habitId)) {
      currentList.remove(habitId);
    } else {
      currentList.add(habitId);
    }

    final newRecord = state.copyWith(completedHabitIds: currentList);
    await _repo.saveRecord(newRecord);
    state = newRecord;
  }

  Future<void> incrementWater() async {
    final newCount = state.waterCount + 1;
    final newRecord = state.copyWith(waterCount: newCount);
    await _repo.saveRecord(newRecord);
    state = newRecord;
  }

  Future<void> resetWater() async {
    final newRecord = state.copyWith(waterCount: 0);
    await _repo.saveRecord(newRecord);
    state = newRecord;
  }
}
