import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../../domain/entities/note.dart';
import '../providers/notes_providers.dart';

class NoteTile extends ConsumerWidget {
  const NoteTile(this.note, {super.key});
  final Note note;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final id = note.id;
    if (id == null) return;
    final failure = await ref.read(notesProvider.notifier).delete(id);
    if (failure != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    title: Text(note.title),
    subtitle: Text(
      '${note.body}\n${formatDateTime(note.updatedAt)} '
      '· ${note.dirty ? "belum tersinkron" : "tersinkron"}',
    ),
    isThreeLine: note.body.isNotEmpty,
    trailing: IconButton(
      tooltip: 'Hapus catatan',
      icon: const Icon(Icons.delete_outline),
      onPressed: note.id == null ? null : () => _delete(context, ref),
    ),
  );
}
