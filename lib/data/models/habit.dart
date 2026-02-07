import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 0)
enum HabitType {
  @HiveField(0)
  wakeup,
  @HiveField(1)
  exercise,
  @HiveField(2)
  eat,
  @HiveField(3)
  sleep,
  @HiveField(4)
  dream,
  @HiveField(5)
  water,
}

@HiveType(typeId: 1)
class Habit {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final HabitType type;
  @HiveField(3)
  final int daysToUnlock;
  @HiveField(4)
  final bool isBackground;

  // Pre-defined habits constant
  static List<Habit> get defaultHabits => [
    Habit(
      id: 'wakeup',
      title: 'Wake up early',
      type: HabitType.wakeup,
      daysToUnlock: 0,
    ),
    Habit(
      id: 'water',
      title: 'Drink enough water',
      type: HabitType.water,
      daysToUnlock: 0,
    ),
    Habit(
      id: 'sleep',
      title: 'Sleep well',
      type: HabitType.sleep,
      daysToUnlock: 0,
    ),
    Habit(
      id: 'exercise',
      title: 'Exercise daily',
      type: HabitType.exercise,
      daysToUnlock: 3,
    ), // Unlocks day 3
    Habit(
      id: 'dream',
      title: 'Work on dreams (1h)',
      type: HabitType.dream,
      daysToUnlock: 7,
    ), // Unlocks day 7
    Habit(
      id: 'eat',
      title: 'Eat well',
      type: HabitType.eat,
      daysToUnlock: 14,
    ), // Unlocks day 14
  ];

  const Habit({
    required this.id,
    required this.title,
    required this.type,
    required this.daysToUnlock,
    this.isBackground = false,
  });

  Habit copyWith({bool? isBackground}) {
    return Habit(
      id: id,
      title: title,
      type: type,
      daysToUnlock: daysToUnlock,
      isBackground: isBackground ?? this.isBackground,
    );
  }
}
