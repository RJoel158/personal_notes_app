import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../database/database_helper.dart';

class NoteViewModel extends ChangeNotifier {
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Note> get notes => _filteredNotes.isEmpty && _searchQuery.isEmpty
      ? _notes
      : _filteredNotes;
  bool get isLoading => _isLoading;

  int get totalNotes => _notes.length;

  Map<String, int> get notesByCategory {
    Map<String, int> categories = {};
    for (var note in _notes) {
      categories[note.category] = (categories[note.category] ?? 0) + 1;
    }
    return categories;
  }

  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    _notes = await DatabaseHelper.instance.getNotes();
    _filteredNotes = [];
    _searchQuery = '';

    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchNotes(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredNotes = [];
    } else {
      _filteredNotes = await DatabaseHelper.instance.searchNotes(query);
    }
    notifyListeners();
  }

  Future<void> addNote(Note note) async {
    await DatabaseHelper.instance.insertNote(note);
    await loadNotes();
  }

  Future<void> updateNote(Note note) async {
    await DatabaseHelper.instance.updateNote(note);
    await loadNotes();
  }

  Future<void> deleteNote(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    await loadNotes();
  }
}