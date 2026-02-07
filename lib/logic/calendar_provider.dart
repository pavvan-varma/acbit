import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repository.dart';
import 'habit_provider.dart';

final calendarProvider = Provider((ref) => CalendarProvider(ref));

class CalendarProvider {
  final Ref _ref;

  CalendarProvider(this._ref);

  HiveRepository get _repo => _ref.read(repositoryProvider);

  Map<int, DayStatus> getMonthStatus(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final statusMap = <int, DayStatus>{};

    // We need to know how many habits were unlocking/active on that day?
    // That's complex because we don't store "Active Habits Count" history.
    // We only store "Completed Habit IDs".
    //
    // Simplification for MVP:
    // If completed count > X -> Completed.
    // X depends on the day...
    //
    // Alternative: Just check if *any* were done (Partial) or *many* (Completed).
    // Or compare against current total habits? No, habits grow.
    //
    // Let's rely on the record's "completedHabitIds".
    // If > 0, it's at least Partial.
    // If it equals the number of "prescribed habits for that day", it's Completed.
    // We can re-calculate prescribed habits for past days using `daysSinceInstall` logic!

    final installDate = _repo.installDate ?? DateTime.now();
    final dateInstall = DateTime(
      installDate.year,
      installDate.month,
      installDate.day,
    );

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      if (date.isAfter(DateTime.now())) {
        statusMap[day] = DayStatus.future;
        continue;
      }

      final daysSince = date.difference(dateInstall).inDays;
      if (daysSince < 0) {
        statusMap[day] = DayStatus.none; // Before install
        continue;
      }

      final record = _repo.getRecord(date);
      final completedCount = record.completedHabitIds.length;

      if (completedCount == 0) {
        statusMap[day] = DayStatus.missed;
        continue;
      }

      // Calculate how many habits *should* have been active
      final allHabits = _repo.habitsBox.values.toList();
      final unlockedCount = allHabits
          .where((h) => daysSince >= h.daysToUnlock)
          .length;

      // If we did all unlocked, it's completed.
      // Note: This considers "stabilizing" habits as required for "Complete" status.
      // This is strict but accurate to "System".
      if (completedCount >= unlockedCount) {
        statusMap[day] = DayStatus.completed;
      } else {
        statusMap[day] = DayStatus.partial;
      }
    }
    return statusMap;
  }
}

enum DayStatus {
  future,
  none, // Before install
  missed,
  partial,
  completed,
}
