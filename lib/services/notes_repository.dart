import '../models/note.dart';
import '../models/note_category.dart';

abstract interface class NotesRepository {
  Future<List<Note>> loadNotes();
  Future<List<NoteCategory>> loadCategories();
  Future<void> addNote(Note note);
  Future<void> updateNote(Note note);
  Future<void> deleteNote(int id);
  Future<void> addCategory(String name);
}
