import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week11_performance_notes/features/notes/presentation/providers/notes_providers.dart';
import 'package:week11_performance_notes/features/notes/presentation/providers/search_providers.dart';

import 'support/fake_note_repository.dart';

void main() {
  final notes = [
    Note(id: 1, title: 'Belanja Mingguan', updatedAt: DateTime(2026, 10, 18)),
    Note(
      id: 2,
      title: 'Tugas Mobile',
      updatedAt: DateTime(2026, 10, 19),
      dirty: true,
    ),
  ];

  Future<void> showPage(WidgetTester tester, FakeNoteRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [noteRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: Scaffold(body: NotesPage())),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('query cocok, tidak cocok, dan clear memperbarui UI', (
    tester,
  ) async {
    await showPage(tester, FakeNoteRepository(items: notes));
    expect(find.text('Belanja Mingguan'), findsOneWidget);
    expect(find.text('Tugas Mobile'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  BELANJA  ');
    await tester.pumpAndSettle();
    expect(find.text('Belanja Mingguan'), findsOneWidget);
    expect(find.text('Tugas Mobile'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz-tak-ada');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada catatan yang cocok.'), findsOneWidget);
    expect(find.text('Belum ada catatan.'), findsNothing);
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.text('Tugas Mobile'), findsOneWidget);
  });

  testWidgets('database kosong dibedakan dari hasil pencarian kosong', (
    tester,
  ) async {
    await showPage(tester, FakeNoteRepository());
    await tester.enterText(find.byType(TextField), 'belanja');
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan.'), findsOneWidget);
    expect(find.text('Tidak ada catatan yang cocok.'), findsNothing);
  });

  testWidgets('error tidak tersamarkan sebagai hasil pencarian kosong', (
    tester,
  ) async {
    await showPage(
      tester,
      FakeNoteRepository(fetchFailure: const LocalFailure('db terkunci')),
    );
    await tester.enterText(find.byType(TextField), 'belanja');
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat catatan: db terkunci'), findsOneWidget);
    expect(find.text('Tidak ada catatan yang cocok.'), findsNothing);
  });

  test('query tidak mengubah sumber dan badge dirty seluruh daftar', () async {
    final container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(
          FakeNoteRepository(items: notes),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(notesProvider.future);
    container.read(searchQueryProvider.notifier).setQuery('belanja');
    expect(container.read(searchResultsProvider).value, hasLength(1));
    expect(container.read(notesProvider).value, hasLength(2));
    expect(container.read(unsyncedNoteCountProvider), 1);
  });
}
