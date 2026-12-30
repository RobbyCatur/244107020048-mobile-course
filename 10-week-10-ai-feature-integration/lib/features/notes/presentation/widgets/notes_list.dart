import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../domain/entities/note.dart';
import '../providers/notes_providers.dart';

class NotesList extends ConsumerWidget {
  const NotesList(this.notes, {super.key});

  final List<Note> notes;

  Future<void> _deleteNote(BuildContext context, WidgetRef ref, int id) async {
    final failure = await ref.read(notesProvider.notifier).delete(id);
    if (failure != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      itemCount: notes.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final note = notes[index];
        return ListTile(
          title: Text(note.title),
          subtitle: Text(
            '${note.body}\n${formatDateTime(note.updatedAt)} '
            '· ${note.dirty ? "belum tersinkron" : "tersinkron"}',
          ),
          isThreeLine: note.body.isNotEmpty,
          trailing: IconButton(
            tooltip: 'Hapus catatan',
            icon: const Icon(Icons.delete_outline),
            onPressed: note.id == null
                ? null
                : () => _deleteNote(context, ref, note.id!),
          ),
        );
      },
    );
  }
}
