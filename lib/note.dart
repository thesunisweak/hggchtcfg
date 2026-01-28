import 'package:realestatepro/database/tables.dart';
import 'dart:convert';

class Note {
  final int? id;
  final String text;
  final DateTime? date;
  final int? objectId;
  final int? clientId;
  final int? dealId;
  final String? category; // Категория заметки
  final DateTime? reminder; // Напоминание

  Note({
    this.id,
    required this.text,
    this.date,
    this.objectId,
    this.clientId,
    this.dealId,
    this.category,
    this.reminder,
  });

  Map<String, dynamic> toMap() {
    return {
      NoteFields.id: id,
      NoteFields.text: text,
      NoteFields.date: date?.toIso8601String(),
      NoteFields.objectId: objectId,
      NoteFields.clientId: clientId,
      NoteFields.dealId: dealId,
      NoteFields.category: category,
      NoteFields.reminder: reminder?.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map[NoteFields.id] as int?,
      text: map[NoteFields.text] as String,
      date: map[NoteFields.date] != null
          ? DateTime.parse(map[NoteFields.date] as String)
          : null,
      objectId: map[NoteFields.objectId] as int?,
      clientId: map[NoteFields.clientId] as int?,
      dealId: map[NoteFields.dealId] as int?,
      category: map[NoteFields.category] as String?,
      reminder: map[NoteFields.reminder] != null
          ? DateTime.parse(map[NoteFields.reminder] as String)
          : null,
    );
  }
}