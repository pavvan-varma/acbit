import 'package:hive_flutter/hive_flutter.dart';
import 'models/habit.dart';
import 'models/day_record.dart';

class HiveRepository {
  static const String habitBoxName = 'habits';
  static const String recordBoxName = 'records';
  static const String settingsBoxName = 'settings';

  static final HiveRepository _instance = HiveRepository._internal();

  factory HiveRepository() {
    return _instance;
  }

  HiveRepository._internal();

  Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters - generated code will provide these
    Hive.registerAdapter(HabitTypeAdapter());
    Hive.registerAdapter(HabitAdapter());
    Hive.registerAdapter(DayRecordAdapter());

    await Hive.openBox<Habit>(habitBoxName);
    await Hive.openBox<DayRecord>(recordBoxName);
    await Hive.openBox(settingsBoxName);
  }

  Box<Habit> get habitsBox => Hive.box<Habit>(habitBoxName);
  Box<DayRecord> get recordsBox => Hive.box<DayRecord>(recordBoxName);
  Box get settingsBox => Hive.box(settingsBoxName);

  // Settings Helpers
  DateTime? get installDate {
    final dateStr = settingsBox.get('installDate');
    return dateStr != null ? DateTime.parse(dateStr) : null;
  }

  Future<void> setInstallDate(DateTime date) async {
    await settingsBox.put('installDate', date.toIso8601String());
  }

  // Record Helpers
  DayRecord getRecord(DateTime date) {
    final key = _dateKey(date);
    return recordsBox.get(key) ?? DayRecord(dateKey: key);
  }

  Future<void> saveRecord(DayRecord record) async {
    await recordsBox.put(record.dateKey, record);
  }

  String _dateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
