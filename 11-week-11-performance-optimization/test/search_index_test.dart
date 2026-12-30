import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/filter_notes.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/search_notes.dart';

void main() {
  test('indeks mempertahankan hasil filter awal untuk seluruh query', () {
    final notes = List.generate(
      1000,
      (i) => Note(id: i, title: 'BELANJA buku $i', updatedAt: DateTime(2026)),
    );
    final indexed = SearchNotes(notes);
    for (final query in ['', '  ', 'belanja', 'BUKU 21', 'tidak cocok']) {
      expect(indexed(query), orderedEquals(filterNotes(notes, query)));
    }
  });
}
