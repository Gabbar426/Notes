import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';
import '../models/note_category.dart';
import '../services/notes_repository.dart';

class DatabaseService implements NotesRepository {
  static const _databaseName = 'studymate.db';
  static const _databaseVersion = 1;
  static const defaultCategories = [
    'Data Structures',
    'Database Management',
    'Computer Networks',
    'Operating Systems',
    'Software Engineering',
    'Mathematics',
    'Other',
  ];

  Future<Database>? _database;

  Future<Database> get _db => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    return openDatabase(
      path.join(databasePath, _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL COLLATE NOCASE UNIQUE
          )
        ''');
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            category_id INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            is_pinned INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (category_id) REFERENCES categories (id)
              ON DELETE RESTRICT
          )
        ''');
        final batch = db.batch();
        for (final category in defaultCategories) {
          batch.insert('categories', {'name': category});
        }
        await batch.commit(noResult: true);
      },
    );
  }

  @override
  Future<List<Note>> loadNotes() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT notes.*, categories.name AS category_name
      FROM notes
      INNER JOIN categories ON categories.id = notes.category_id
      ORDER BY notes.is_pinned DESC, notes.created_at DESC
    ''');
    return rows.map(Note.fromMap).toList();
  }

  @override
  Future<List<NoteCategory>> loadCategories() async {
    final db = await _db;
    final rows = await db.query('categories', orderBy: 'id ASC');
    return rows.map(NoteCategory.fromMap).toList();
  }

  @override
  Future<void> addNote(Note note) async {
    final db = await _db;
    await db.insert('notes', note.toMap()..remove('id'));
  }

  @override
  Future<void> updateNote(Note note) async {
    final id = note.id;
    if (id == null) {
      throw ArgumentError.value(
        note.id,
        'note.id',
        'An existing note needs an id.',
      );
    }
    final db = await _db;
    await db.update(
      'notes',
      note.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteNote(int id) async {
    final db = await _db;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> addCategory(String name) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name cannot be empty.');
    }
    final db = await _db;
    await db.insert('categories', {'name': normalizedName});
  }
}
