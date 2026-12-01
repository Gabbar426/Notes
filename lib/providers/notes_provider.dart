import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/note.dart';
import '../models/note_category.dart';
import '../services/notes_repository.dart';

enum NoteSortOrder { newestFirst, oldestFirst }

class NotesProvider extends ChangeNotifier {
  factory NotesProvider({required NotesRepository repository}) =>
      NotesProvider._(repository);

  NotesProvider._(this._repository) {
    unawaited(load());
  }

  final NotesRepository _repository;
  List<Note> _notes = [];
  List<NoteCategory> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;
  NoteSortOrder _sortOrder = NoteSortOrder.newestFirst;

  List<Note> get notes => List.unmodifiable(_notes);
  List<NoteCategory> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  NoteSortOrder get sortOrder => _sortOrder;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _notes = await _repository.loadNotes();
      _categories = await _repository.loadCategories();
    } catch (error) {
      _errorMessage = 'Could not load your notes: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Note> findNotes({String query = '', int? categoryId}) {
    final normalizedQuery = query.trim().toLowerCase();
    final result = _notes.where((note) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          note.title.toLowerCase().contains(normalizedQuery) ||
          note.content.toLowerCase().contains(normalizedQuery);
      final matchesCategory =
          categoryId == null || note.categoryId == categoryId;
      return matchesQuery && matchesCategory;
    }).toList();

    result.sort((first, second) {
      final pinnedComparison = (second.isPinned ? 1 : 0).compareTo(
        first.isPinned ? 1 : 0,
      );
      if (pinnedComparison != 0) return pinnedComparison;
      return _sortOrder == NoteSortOrder.newestFirst
          ? second.createdAt.compareTo(first.createdAt)
          : first.createdAt.compareTo(second.createdAt);
    });
    return result;
  }

  void setSortOrder(NoteSortOrder value) {
    _sortOrder = value;
    notifyListeners();
  }

  Future<void> addNote(Note note) async {
    await _repository.addNote(note);
    await _refresh();
  }

  Future<void> updateNote(Note note) async {
    await _repository.updateNote(note);
    await _refresh();
  }

  Future<void> deleteNote(int id) async {
    await _repository.deleteNote(id);
    await _refresh();
  }

  Future<void> addCategory(String name) async {
    await _repository.addCategory(name);
    _categories = await _repository.loadCategories();
    notifyListeners();
  }

  Future<void> _refresh() async {
    _notes = await _repository.loadNotes();
    _categories = await _repository.loadCategories();
    _errorMessage = null;
    notifyListeners();
  }
}
