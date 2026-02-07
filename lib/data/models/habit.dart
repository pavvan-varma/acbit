import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 4)
enum ReminderType {
  @HiveField(0)
  exact,
  @HiveField(1)
  interval,
}

@HiveType(typeId: 0)
enum HabitType {
  @HiveField(1)
  sleep,
  @HiveField(4)
  water,
  @HiveField(6)
  dreamWork,
  @HiveField(8)
  dailyPriority,
  @HiveField(10)
  readLearn,
  @HiveField(11)
  deepWork,
  @HiveField(15)
  giveBack,
  @HiveField(16)
  adaptAdjust,
  @HiveField(18)
  boldAction,
  @HiveField(19)
  emotionalCheck,
  @HiveField(20)
  reflection,
  @HiveField(14)
  moneyCheck,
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
  @HiveField(5)
  final int? iconCodePoint; // Store Material icon codepoint
  @HiveField(6)
  final int? scheduledHour;
  @HiveField(7)
  final int? scheduledMinute;
  @HiveField(8)
  final String? clarifier;
  @HiveField(9, defaultValue: ReminderType.exact)
  final ReminderType reminderType;
  @HiveField(10)
  final int? intervalMinutes;

  const Habit({
    required this.id,
    required this.title,
    required this.type,
    required this.daysToUnlock,
    this.isBackground = false,
    this.iconCodePoint,
    this.scheduledHour,
    this.scheduledMinute,
    this.clarifier,
    this.reminderType = ReminderType.exact,
    this.intervalMinutes,
  });

  IconData get icon => IconData(
    iconCodePoint ?? Icons.circle.codePoint,
    fontFamily: 'MaterialIcons',
  );

  TimeOfDay? get scheduledTime =>
      (scheduledHour != null && scheduledMinute != null)
      ? TimeOfDay(hour: scheduledHour!, minute: scheduledMinute!)
      : null;

  // Strict prescriptive habits according to Atomic Habits principles
  static List<Habit> get defaultHabits => [
    Habit(
      id: 'sleep',
      title: 'Sleep On Time',
      type: HabitType.sleep,
      daysToUnlock: 0,
      iconCodePoint: Icons.bedtime_outlined.codePoint,
      clarifier: 'Begin wind-down and be in bed by your set time.',
    ),
    Habit(
      id: 'water',
      title: 'Hydrate Regularly',
      type: HabitType.water,
      daysToUnlock: 0,
      iconCodePoint: Icons.water_drop_outlined.codePoint,
      clarifier: 'Drink water when reminded (every 90 minutes).',
      reminderType: ReminderType.interval,
      intervalMinutes: 90,
    ),
    Habit(
      id: 'dream',
      title: 'One Hour on Dreams',
      type: HabitType.dreamWork,
      daysToUnlock: 7,
      iconCodePoint: Icons.rocket_launch_outlined.codePoint,
      clarifier: 'Uninterrupted work on your long-term goal.',
    ),
    Habit(
      id: 'deepwork',
      title: 'Deep Focus Block',
      type: HabitType.deepWork,
      daysToUnlock: 14,
      iconCodePoint: Icons.psychology_outlined.codePoint,
      clarifier: 'One uninterrupted 60-minute focus session.',
    ),
    Habit(
      id: 'priority',
      title: 'Decide Today\'s One Thing',
      type: HabitType.dailyPriority,
      daysToUnlock: 21,
      iconCodePoint: Icons.star_outline.codePoint,
      clarifier: 'Identify the single most important task today.',
    ),
    Habit(
      id: 'read',
      title: 'Read 10 Pages',
      type: HabitType.readLearn,
      daysToUnlock: 35,
      iconCodePoint: Icons.auto_stories_outlined.codePoint,
      clarifier: 'Read any meaningful book or material.',
    ),
    Habit(
      id: 'reflection',
      title: 'Daily Reflection',
      type: HabitType.reflection,
      daysToUnlock: 42,
      iconCodePoint: Icons.self_improvement_outlined.codePoint,
      clarifier: 'Answer one short prompt or note one insight.',
    ),
    Habit(
      id: 'emotion',
      title: 'Emotional Check-In',
      type: HabitType.emotionalCheck,
      daysToUnlock: 49,
      iconCodePoint: Icons.mood.codePoint,
      clarifier: 'Name your dominant emotion right now.',
    ),
    Habit(
      id: 'adapt',
      title: 'Adjust Tomorrow',
      type: HabitType.adaptAdjust,
      daysToUnlock: 56,
      iconCodePoint: Icons.build_outlined.codePoint,
      clarifier: 'Note one thing to improve or change tomorrow.',
    ),
    Habit(
      id: 'bold',
      title: 'Take One Bold Step',
      type: HabitType.boldAction,
      daysToUnlock: 63,
      iconCodePoint: Icons.bolt.codePoint,
      clarifier: 'Do one thing you’ve been avoiding.',
    ),
    Habit(
      id: 'money',
      title: 'Money Check-In',
      type: HabitType.moneyCheck,
      daysToUnlock: 70,
      iconCodePoint: Icons.payments_outlined.codePoint,
      clarifier: 'Review or record one expense or decision.',
    ),
    Habit(
      id: 'give',
      title: 'Give One Small Help',
      type: HabitType.giveBack,
      daysToUnlock: 77,
      iconCodePoint: Icons.volunteer_activism_outlined.codePoint,
      clarifier: 'Help or contribute without expecting return.',
    ),
  ];

  Habit copyWith({
    bool? isBackground,
    int? scheduledHour,
    int? scheduledMinute,
    String? title,
    String? clarifier,
    ReminderType? reminderType,
    int? intervalMinutes,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      type: type,
      daysToUnlock: daysToUnlock,
      isBackground: isBackground ?? this.isBackground,
      iconCodePoint: iconCodePoint,
      scheduledHour: scheduledHour ?? this.scheduledHour,
      scheduledMinute: scheduledMinute ?? this.scheduledMinute,
      clarifier: clarifier ?? this.clarifier,
      reminderType: reminderType ?? this.reminderType,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    );
  }
}
