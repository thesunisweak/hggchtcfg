import 'package:flutter/material.dart';
import 'package:realestatepro/database/database_helper.dart';
import 'package:realestatepro/models/note.dart';

class NoteProvider extends ChangeNotifier {
  final List<Note> _notes = [];

  List<Note> get notes => _notes;

  // ---------- LOAD ----------
  Future<void> loadNotes() async {
    final data = await DatabaseHelper.instance.getNotes();
    _notes
      ..clear()
      ..addAll(data.map((e) => Note.fromMap(e)));
    notifyListeners();
  }

  // ---------- ADD ----------
  Future<void> addNote({
    required String text,
    DateTime? date,
    int? objectId,
    int? clientId,
    int? dealId,
    String category = 'Общее',
  }) async {
    final note = Note(
      text: text,
      date: date,
      objectId: objectId,
      clientId: clientId,
      dealId: dealId,
      category: category,
    );

    await DatabaseHelper.instance.insertNote(note.toMap());
    await loadNotes();
  }

  // ---------- UPDATE ----------
  Future<void> updateNote(Note note) async {
    await DatabaseHelper.instance.updateNote(note.toMap(), note.id!);
    await loadNotes();
  }

  // ---------- DELETE ----------
  Future<void> deleteNote(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    await loadNotes();
  }

  // ---------- FILTER ----------
  List<Note> filterNotes({String? category, int? objectId, int? clientId, int? dealId}) {
    return _notes.where((n) {
      final matchCategory = category == null || n.category == category;
      final matchObject = objectId == null || n.objectId == objectId;
      final matchClient = clientId == null || n.clientId == clientId;
      final matchDeal = dealId == null || n.dealId == dealId;
      return matchCategory && matchObject && matchClient && matchDeal;
    }).toList();
  }
}