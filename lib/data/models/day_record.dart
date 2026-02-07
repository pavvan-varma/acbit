import 'package:hive/hive.dart';

part 'day_record.g.dart';

@HiveType(typeId: 2)
class DayRecord {
  @HiveField(0)
  final String dateKey; // yyyy-MM-dd

  @HiveField(1)
  final List<String> completedHabitIds;

  @HiveField(2)
  final int waterCount; // Number of glasses

  DayRecord({
    required this.dateKey,
    this.completedHabitIds = const [],
    this.waterCount = 0,
  });

  DayRecord copyWith({List<String>? completedHabitIds, int? waterCount}) {
    return DayRecord(
      dateKey: dateKey,
      completedHabitIds: completedHabitIds ?? this.completedHabitIds,
      waterCount: waterCount ?? this.waterCount,
    );
  }
}
