import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';

import 'fake_note_repository.dart';

Note note(int id, String title) =>
    Note(id: id, title: title, updatedAt: DateTime(2026, 10, 9));

void main() {
  test(
    'fake uses increasing IDs after deletion with sparse initial IDs',
    () async {
      final repo = FakeNoteRepository(items: [note(50, 'Lama')]);
      final first = await repo.addNote(title: 'Baru');
      expect(first.note!.id, 51);
      await repo.deleteNote(51);
      expect((await repo.addNote(title: 'Lagi')).note!.id, 52);
    },
  );

  test('fake dirty count follows added, synced, and deleted notes', () async {
    final repo = FakeNoteRepository();
    final added = await repo.addNote(title: 'Baru');
    expect((await repo.countDirty()).count, 1);
    await repo.markAllSynced();
    expect((await repo.countDirty()).count, 0);
    expect((await repo.fetchNotes()).notes.single.dirty, isFalse);
    final next = await repo.addNote(title: 'Lagi');
    await repo.deleteNote(next.note!.id!);
    expect((await repo.countDirty()).count, 0);
    expect((await repo.fetchNotes()).notes.single.id, added.note!.id);
  });

  test('fake retains initial notes when adding a note', () async {
    final repo = FakeNoteRepository(items: [note(1, 'Lama')]);
    await repo.addNote(title: 'Baru');
    final result = await repo.fetchNotes();
    expect(result.notes.map((n) => n.title), ['Baru', 'Lama']);
    expect(result.notes.map((n) => n.id).toSet().length, 2);
  });

  test('fake deletes the last note without restoring initial notes', () async {
    final repo = FakeNoteRepository(items: [note(1, 'Lama')]);
    await repo.deleteNote(1);
    expect((await repo.fetchNotes()).notes, isEmpty);
  });

  test('fake fetch returns a copy instead of mutable storage', () async {
    final repo = FakeNoteRepository(items: [note(1, 'Lama')]);
    (await repo.fetchNotes()).notes.clear();
    expect((await repo.fetchNotes()).notes, hasLength(1));
  });

  test('fake keeps notes when deletion fails', () async {
    final repo = FakeNoteRepository(
      items: [note(1, 'Lama')],
      deleteFailure: const LocalFailure('Gagal menghapus (simulasi)'),
    );
    expect((await repo.deleteNote(1)).failure, isA<LocalFailure>());
    expect((await repo.fetchNotes()).notes, hasLength(1));
  });
}
