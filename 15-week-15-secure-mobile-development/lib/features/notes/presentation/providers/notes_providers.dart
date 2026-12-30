import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/database/app_database.dart';
import '../../../../core/failures.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/add_note.dart';
import '../../domain/usecases/get_notes.dart';
import '../../domain/usecases/sync_notes.dart';

/// Satu-satunya tempat wiring: data -> domain -> presentation.
final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepositoryImpl(openDb: openAppDatabase),
);

final getNotesProvider = Provider<GetNotes>(
  (ref) => GetNotes(ref.watch(noteRepositoryProvider)),
);

final addNoteProvider = Provider<AddNote>(
  (ref) => AddNote(ref.watch(noteRepositoryProvider)),
);

final syncNotesProvider = Provider<SyncNotes>(
  (ref) => SyncNotes(ref.watch(noteRepositoryProvider)),
);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final result = await ref.watch(getNotesProvider).call();
    if (result.failure != null) throw AppException(result.failure!);
    return result.notes;
  }

  Future<Failure?> add({required String title, String body = ''}) async {
    final result = await ref
        .read(addNoteProvider)
        .call(title: title, body: body);
    if (result.failure != null) return result.failure;
    ref.invalidateSelf();
    return null;
  }

  Future<Failure?> delete(int id) async {
    final result = await ref.read(noteRepositoryProvider).deleteNote(id);
    if (result.failure != null) return result.failure;
    ref.invalidateSelf();
    return null;
  }

  Future<({int synced, Failure? failure})> sync() async {
    final result = await ref.read(syncNotesProvider).call();
    if (result.failure == null) ref.invalidateSelf();
    return result;
  }
}

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

final unsyncedNoteCountProvider = Provider<int>((ref) {
  return ref.watch(
    notesProvider.select(
      (state) => state.value?.where((note) => note.dirty).length ?? 0,
    ),
  );
});
