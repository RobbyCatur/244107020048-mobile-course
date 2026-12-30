import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/domain/repositories/note_repository.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({
    this.items = const [],
    this.fetchFailure,
    this.addFailure,
    this.deleteFailure,
    this.dirtyCount,
    this.markFailure,
  }) : _stored = List<Note>.of(items) {
    for (final note in _stored) {
      if (note.id != null && note.id! >= _nextId) _nextId = note.id! + 1;
    }
  }

  final List<Note> items;
  final Failure? fetchFailure;
  final Failure? addFailure;
  final Failure? deleteFailure;
  final int? dirtyCount;
  final Failure? markFailure;

  final List<Note> _stored;
  int _nextId = 1;

  int addCalls = 0;
  int markAllSyncedCalls = 0;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async => (
    notes: fetchFailure == null ? List<Note>.of(_stored) : const <Note>[],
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
      id: _nextId++,
      title: title,
      body: body,
      updatedAt: DateTime(2026, 10, 9),
      dirty: true,
    );
    _stored.insert(0, note);
    return (note: note, failure: null);
  }

  @override
  Future<({Failure? failure})> deleteNote(int id) async {
    if (deleteFailure != null) return (failure: deleteFailure);
    _stored.removeWhere((note) => note.id == id);
    return (failure: null);
  }

  @override
  Future<({int count, Failure? failure})> countDirty() async => (
    count: dirtyCount ?? _stored.where((note) => note.dirty).length,
    failure: null,
  );

  @override
  Future<({Failure? failure})> markAllSynced() async {
    markAllSyncedCalls++;
    if (markFailure != null) return (failure: markFailure);
    for (var i = 0; i < _stored.length; i++) {
      final note = _stored[i];
      _stored[i] = Note(
        id: note.id,
        title: note.title,
        body: note.body,
        updatedAt: note.updatedAt,
        dirty: false,
      );
    }
    return (failure: null);
  }
}
