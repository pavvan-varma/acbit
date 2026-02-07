import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 3)
class Note {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String dateKey; // Format: YYYY-MM-DD

  @HiveField(2)
  final String? habitId; // null for daily notes

  @HiveField(3)
  final String content;

  @HiveField(4)
  final DateTime timestamp;

  const Note({
    required this.id,
    required this.dateKey,
    this.habitId,
    required this.content,
    required this.timestamp,
  });

  Note copyWith({
    String? id,
    String? dateKey,
    String? habitId,
    String? content,
    DateTime? timestamp,
  }) {
    return Note(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      habitId: habitId ?? this.habitId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
