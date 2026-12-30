import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week11_performance_notes/features/notes/presentation/providers/notes_providers.dart';

import '../../../support/fake_note_repository.dart';

Note note(int id, String title) =>
    Note(id: id, title: title, updatedAt: DateTime(2026, 10, 9));

void main() {
  Future<void> showNotes(WidgetTester tester, FakeNoteRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [noteRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: Scaffold(body: NotesPage())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('delete failure shows feedback and retains the note', (
    tester,
  ) async {
    await showNotes(
      tester,
      FakeNoteRepository(
        items: [note(1, 'Lama')],
        deleteFailure: const LocalFailure('Gagal menghapus (simulasi)'),
      ),
    );
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Lama'), findsOneWidget);
    expect(find.text('Gagal menghapus (simulasi)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('successful deletion reloads the empty state', (tester) async {
    await showNotes(tester, FakeNoteRepository(items: [note(1, 'Lama')]));
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Lama'), findsNothing);
    expect(find.text('Belum ada catatan.'), findsOneWidget);
  });
}
