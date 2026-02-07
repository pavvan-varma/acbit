import 'package:hive_flutter/hive_flutter.dart';
import 'models/habit.dart';
import 'models/day_record.dart';
import 'models/note.dart';

class HiveRepository {
  static const String habitBoxName = 'habits';
  static const String recordBoxName = 'records';
  static const String settingsBoxName = 'settings';
  static const String notesBoxName = 'notes';

  static final HiveRepository _instance = HiveRepository._internal();

  factory HiveRepository() {
    return _instance;
  }

  HiveRepository._internal();

  Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters - generated code will provide these
    Hive.registerAdapter(HabitTypeAdapter());
    Hive.registerAdapter(ReminderTypeAdapter());
    Hive.registerAdapter(HabitAdapter());
    Hive.registerAdapter(DayRecordAdapter());
    Hive.registerAdapter(NoteAdapter());

    try {
      await Hive.openBox<Habit>(habitBoxName);
      await Hive.openBox<DayRecord>(recordBoxName);
      await Hive.openBox(settingsBoxName);
      await Hive.openBox<Note>(notesBoxName);
    } catch (e) {
      // If boxes are corrupted (e.g. Hive field mismatch or TypeId conflict), clear and restart
      await Hive.deleteBoxFromDisk(habitBoxName);
      await Hive.deleteBoxFromDisk(recordBoxName);
      await Hive.deleteBoxFromDisk(settingsBoxName);
      await Hive.deleteBoxFromDisk(notesBoxName);

      await Hive.openBox<Habit>(habitBoxName);
      await Hive.openBox<DayRecord>(recordBoxName);
      await Hive.openBox(settingsBoxName);
      await Hive.openBox<Note>(notesBoxName);
    }
  }

  Box<Habit> get habitsBox => Hive.box<Habit>(habitBoxName);
  Box<DayRecord> get recordsBox => Hive.box<DayRecord>(recordBoxName);
  Box get settingsBox => Hive.box(settingsBoxName);
  Box<Note> get notesBox => Hive.box<Note>(notesBoxName);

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
