import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/domain/repositories/note_repository.dart';
import 'package:week11_performance_notes/features/notes/presentation/providers/notes_providers.dart';

import '../../../support/fake_note_repository.dart';

Note _note(String title, {bool dirty = false}) =>
    Note(title: title, updatedAt: DateTime(2026, 10, 9), dirty: dirty);

void main() {
  ProviderContainer containerWith(NoteRepository repo) {
    final container = ProviderContainer(
      overrides: [noteRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('DI: notesProvider memakai repository palsu tanpa SQLite', () async {
    final container = containerWith(
      FakeNoteRepository(items: [_note('Tes'), _note('Kotor', dirty: true)]),
    );
    final notes = await container.read(notesProvider.future);
    expect(notes.length, 2);
    expect(notes.first.title, 'Tes');
    expect(container.read(unsyncedNoteCountProvider), 1);
  });

  test(
    'Failure dari repository tampil sebagai message di state error',
    () async {
      final container = containerWith(
        FakeNoteRepository(
          fetchFailure: const LocalFailure('db locked (simulasi)'),
        ),
      );
      container.read(notesProvider);
      await Future<void>.delayed(Duration.zero);
      final state = container.read(notesProvider);
      expect(state.hasError, isTrue);
      expect('${state.error}', 'db locked (simulasi)');
    },
  );

  test('notifier menambah catatan lalu memuat ulang daftar', () async {
    final repo = FakeNoteRepository(items: [_note('Lama')]);
    final container = containerWith(repo);
    await container.read(notesProvider.future);

    final failure = await container
        .read(notesProvider.notifier)
        .add(title: '  Baru  ', body: 'isi');

    expect(failure, isNull);
    expect(repo.addCalls, 1);
    final notes = await container.read(notesProvider.future);
    expect(notes.first.title, 'Baru');
  });

  test('notifier mengembalikan pesan validasi untuk judul kosong', () async {
    final container = containerWith(FakeNoteRepository());
    await container.read(notesProvider.future);
    final failure = await container
        .read(notesProvider.notifier)
        .add(title: '   ');
    expect(failure, isA<ValidationFailure>());
    expect(failure?.message, 'Judul tidak boleh kosong');
  });
}
