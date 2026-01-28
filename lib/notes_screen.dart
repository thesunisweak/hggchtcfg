import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:realestatepro/providers/note_provider.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _controller = TextEditingController();
  DateTime? _reminder;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<NoteProvider>().loadNotes();
    });
  }

  void _addNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    context.read<NoteProvider>().addNote(
      text: text,
      date: _reminder,
      category: 'Общее',
    );

    _controller.clear();
    setState(() {
      _reminder = null;
    });
  }

  Future<void> _selectReminder() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _reminder = picked);
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NoteProvider>().notes;

    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Новая заметка',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton(
                        onPressed: _selectReminder,
                        child: Text(_reminder == null
                            ? 'Напоминание'
                            : DateFormat('yyyy-MM-dd').format(_reminder!))),
                    const SizedBox(width: 12),
                    ElevatedButton(onPressed: _addNote, child: const Text('Добавить')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('Заметок нет'))
                : ListView.builder(
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Card(
                        child: ListTile(
                          title: Text(note.text),
                          subtitle: note.date != null
                              ? Text('Напоминание: ${DateFormat('yyyy-MM-dd').format(note.date!)}')
                              : null,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => context.read<NoteProvider>().deleteNote(note.id!),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}