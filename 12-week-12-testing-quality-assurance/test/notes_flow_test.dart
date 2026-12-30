import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_tested_notes/core/failures.dart';
import 'package:week12_tested_notes/features/notes/domain/entities/note.dart';
import 'package:week12_tested_notes/features/notes/presentation/providers/notes_providers.dart';
import 'package:week12_tested_notes/features/notes/presentation/widgets/note_tile.dart';

import 'support/fake_note_repository.dart';

void main() {
  test(
    'fake mempertahankan catatan lama saat tambah dan hapus terakhir',
    () async {
      final old = Note(id: 9, title: 'Lama', updatedAt: DateTime(2026));
      final repo = FakeNoteRepository(items: [old]);
      final added = await repo.addNote(title: 'Baru');
      expect((await repo.fetchNotes()).notes, hasLength(2));
      await repo.deleteNote(added.note!.id!);
      expect((await repo.fetchNotes()).notes.single.title, 'Lama');
      await repo.deleteNote(9);
      expect((await repo.fetchNotes()).notes, isEmpty);
    },
  );

  testWidgets('kegagalan hapus tampil tanpa menghilangkan baris', (
    tester,
  ) async {
    final note = Note(id: 1, title: 'Tetap ada', updatedAt: DateTime(2026));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            FakeNoteRepository(
              items: [note],
              deleteFailure: const LocalFailure('Hapus gagal'),
            ),
          ),
        ],
        child: MaterialApp(home: Scaffold(body: NoteTile(note))),
      ),
    );
    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus gagal'), findsOneWidget);
    expect(find.text('Tetap ada'), findsOneWidget);
  });
}
