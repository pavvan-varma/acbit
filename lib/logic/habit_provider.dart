import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/habit.dart';
import '../data/repository.dart';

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
    return _getUnlockedHabits();
  }

  void _initializeDefaultsIfNeeded() {
    if (_repo.habitsBox.isEmpty) {
      final defaults = Habit.defaultHabits;
      for (var habit in defaults) {
        _repo.habitsBox.put(habit.id, habit);
      }
      _repo.setInstallDate(DateTime.now());
    }
  }

  List<Habit> _getUnlockedHabits() {
    final installDate = _repo.installDate ?? DateTime.now();
    final daysSinceInstall = DateTime.now().difference(installDate).inDays;

    // Get all habits from box
    final allHabits = _repo.habitsBox.values.toList();

    // Filter and sort
    return allHabits.where((h) => daysSinceInstall >= h.daysToUnlock).toList()
      ..sort((a, b) {
        if (a.isBackground != b.isBackground) {
          return a.isBackground ? 1 : -1; // Background last
        }
        return a.daysToUnlock.compareTo(b.daysToUnlock);
      });
  }

  Future<void> moveToBackground(String habitId) async {
    final habit = _repo.habitsBox.get(habitId);
    if (habit != null) {
      final updated = habit.copyWith(isBackground: true);
      await _repo.habitsBox.put(habitId, updated);
      // Update state logic
      state = _getUnlockedHabits();
    }
  }

  // Method to refresh state if needed (though watch(repositoryProvider) doesn't trigger on box changes automatically unless we listen to box)
  // For now, simple manual refresh or relying on rebuilds if needed.
  // Actually, build() is called when dependencies change. repositoryProvider is stable.
  // So we manually update state when we mutate data.
}
