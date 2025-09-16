import 'package:hive_flutter/hive_flutter.dart';
import 'package:ai_notes/models/note_model.dart';

class NoteStorage {
  static final _box = Hive.box('notes');

  static Box get box => _box;

  static Future<void> saveNote(Note note) async {
    await _box.put(note.id, note.toMap());
  }

  static List<Note> loadAllNotes() {
    return _box.values
        .map((e) => Note.fromMap(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static Future<void> deleteNote(String id) async {
    await _box.delete(id);
  }
}
