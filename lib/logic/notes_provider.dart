import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/note.dart';
import '../data/repository.dart';
import 'habit_provider.dart';

final notesProvider = NotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

class NotesNotifier extends Notifier<List<Note>> {
  late HiveRepository _repo;

  @override
  List<Note> build() {
    _repo = ref.watch(repositoryProvider);
    return _repo.notesBox.values.toList();
  }

  Future<void> addNote({
    required String dateKey,
    String? habitId,
    required String content,
  }) async {
    if (content.trim().isEmpty) return;

    final note = Note(
      id: const Uuid().v4(),
      dateKey: dateKey,
      habitId: habitId,
      content: content.trim(),
      timestamp: DateTime.now(),
    );

    await _repo.notesBox.put(note.id, note);
    state = _repo.notesBox.values.toList();
  }

  Future<void> updateNote(String noteId, String newContent) async {
    final note = _repo.notesBox.get(noteId);
    if (note == null || newContent.trim().isEmpty) return;

    final updatedNote = note.copyWith(
      content: newContent.trim(),
      timestamp: DateTime.now(), // Optionally update timestamp on edit
    );

    await _repo.notesBox.put(noteId, updatedNote);
    state = _repo.notesBox.values.toList();
  }

  Future<void> deleteNote(String noteId) async {
    await _repo.notesBox.delete(noteId);
    state = _repo.notesBox.values.toList();
  }

  List<Note> getNotesForDate(String dateKey) {
    return state.where((n) => n.dateKey == dateKey).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<Note> getNotesForHabit(String dateKey, String habitId) {
    return state
        .where((n) => n.dateKey == dateKey && n.habitId == habitId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  List<Note> getDailyNotes(String dateKey) {
    return state
        .where((n) => n.dateKey == dateKey && n.habitId == null)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  bool hasNotesForDate(String dateKey) {
    return state.any((n) => n.dateKey == dateKey);
  }
}
