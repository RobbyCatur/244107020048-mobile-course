import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/sync_notes.dart';

import '../../../../support/fake_note_repository.dart';

Note _note(String title, {bool dirty = true}) =>
    Note(title: title, updatedAt: DateTime(2026, 10, 9), dirty: dirty);

void main() {
  const noDelay = Duration.zero;

  test('SyncNotes menandai bersih saat ada catatan dirty', () async {
    final repo = FakeNoteRepository(
      items: [_note('a'), _note('b'), _note('c', dirty: false)],
    );
    final result = await SyncNotes(repo, uploadDelay: noDelay).call();
    expect(result.failure, isNull);
    expect(result.synced, 2);
    expect(repo.markAllSyncedCalls, 1);
  });

  test(
    'SyncNotes tidak menyentuh markAllSynced saat tidak ada yang dirty',
    () async {
      final repo = FakeNoteRepository(items: [_note('a', dirty: false)]);
      final result = await SyncNotes(repo, uploadDelay: noDelay).call();
      expect(result.synced, 0);
      expect(repo.markAllSyncedCalls, 0);
      expect(result.failure, isNull);
    },
  );

  test('SyncNotes meneruskan failure tanpa melempar', () async {
    final repo = FakeNoteRepository(
      dirtyCount: 3,
      markFailure: const LocalFailure('db locked (simulasi)'),
    );
    final result = await SyncNotes(repo, uploadDelay: noDelay).call();
    expect(result.failure, isA<LocalFailure>());
    expect(result.synced, 0);
  });
}
