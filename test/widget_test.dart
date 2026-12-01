import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/main.dart';
import 'package:project/models/note.dart';
import 'package:project/models/note_category.dart';
import 'package:project/services/notes_repository.dart';
import 'package:project/services/theme_preferences.dart';

void main() {
  testWidgets('a note can be created, edited, viewed, and deleted', (
    tester,
  ) async {
    final repository = _MemoryNotesRepository();
    await tester.pumpWidget(
      StudyMateApp(
        notesRepository: repository,
        themePreferences: _MemoryThemePreferences(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('StudyMate'), findsOneWidget);
    expect(find.text('Your notes start here'), findsOneWidget);

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Trees and traversal',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Remember to compare depth-first and breadth-first traversal.',
    );
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data Structures').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Trees and traversal'), findsOneWidget);
    expect(repository.notes, hasLength(1));

    await tester.tap(find.text('Trees and traversal'));
    await tester.pumpAndSettle();
    expect(
      find.text('Remember to compare depth-first and breadth-first traversal.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Edit note'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Updated traversal notes',
    );
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(find.text('Updated traversal notes'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repository.notes, isEmpty);
    expect(find.text('Your notes start here'), findsOneWidget);
  });
}

class _MemoryNotesRepository implements NotesRepository {
  final List<Note> notes = [];
  final List<NoteCategory> categories = [
    const NoteCategory(id: 1, name: 'Data Structures'),
    const NoteCategory(id: 2, name: 'Other'),
  ];
  int _nextNoteId = 1;
  int _nextCategoryId = 3;

  @override
  Future<void> addCategory(String name) async {
    categories.add(NoteCategory(id: _nextCategoryId++, name: name));
  }

  @override
  Future<void> addNote(Note note) async {
    notes.add(
      Note(
        id: _nextNoteId++,
        title: note.title,
        content: note.content,
        categoryId: note.categoryId,
        categoryName: note.categoryName,
        createdAt: note.createdAt,
        isPinned: note.isPinned,
      ),
    );
  }

  @override
  Future<void> deleteNote(int id) async {
    notes.removeWhere((note) => note.id == id);
  }

  @override
  Future<List<NoteCategory>> loadCategories() async => List.of(categories);

  @override
  Future<List<Note>> loadNotes() async => List.of(notes);

  @override
  Future<void> updateNote(Note note) async {
    final index = notes.indexWhere((value) => value.id == note.id);
    notes[index] = note;
  }
}

class _MemoryThemePreferences implements ThemePreferences {
  bool isDark = false;

  @override
  Future<bool> loadDarkMode() async => isDark;

  @override
  Future<void> saveDarkMode(bool value) async {
    isDark = value;
  }
}
