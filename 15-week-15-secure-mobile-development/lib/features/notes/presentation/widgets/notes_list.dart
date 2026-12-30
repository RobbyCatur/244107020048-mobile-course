import 'package:flutter/material.dart';
import '../../domain/entities/note.dart';
import 'note_tile.dart';

class NotesList extends StatelessWidget {
  const NotesList(this.notes, {super.key});

  final List<Note> notes;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: notes.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteTile(note, key: ValueKey(note.id ?? note));
      },
    );
  }
}
