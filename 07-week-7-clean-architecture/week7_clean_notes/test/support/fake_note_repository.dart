import 'package:flutter_test/flutter_test.dart';
import 'package:week7_clean_notes/core/failures.dart';
import 'package:week7_clean_notes/features/notes/domain/entities/note.dart';
import 'package:week7_clean_notes/features/notes/domain/repositories/note_repository.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({
    this.items = const [],
    this.fetchFailure,
    this.addFailure,
    this.deleteFailure,
    this.dirtyCount,
    this.markFailure,
  });

  final List<Note> items;
  final Failure? fetchFailure;
  final Failure? addFailure;
  final Failure? deleteFailure;
  final int? dirtyCount;
  final Failure? markFailure;

  final List<Note> _stored = <Note>[];

  int addCalls = 0;
  int markAllSyncedCalls = 0;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async => (
        notes: fetchFailure == null
            ? (_stored.isEmpty ? items : _stored)
            : const <Note>[],
        failure: fetchFailure,
      );

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    addCalls++;
    if (addFailure != null) return (note: null, failure: addFailure);
    final note = Note(
      id: _stored.length + 1,
      title: title,
      body: body,
      updatedAt: DateTime(2026, 10, 9),
      dirty: true,
    );
    _stored.insert(0, note);
    return (note: note, failure: null);
  }

  @override
  Future<({Failure? failure})> deleteNote(int id) async =>
      (failure: deleteFailure);

  @override
  Future<({int count, Failure? failure})> countDirty() async => (
        count: dirtyCount ?? items.where((note) => note.dirty).length,
        failure: null,
      );

  @override
  Future<({Failure? failure})> markAllSynced() async {
    markAllSyncedCalls++;
    return (failure: markFailure);
  }
}
