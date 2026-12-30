import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/filter_notes.dart';

void main() {
  final list = [
    Note(id: 1, title: 'Belanja Mingguan', updatedAt: DateTime(2026, 10, 18)),
    Note(id: 2, title: 'BELANJA Buku', updatedAt: DateTime(2026, 10, 19)),
    Note(
      id: 3,
      title: 'Tugas Mobile',
      body: 'Bawa daftar belanja',
      updatedAt: DateTime(2026, 10, 20),
      dirty: true,
    ),
  ];

  // dart format off
test('filter abaikan huruf besar/kecil', () {
  expect(filterNotes(list, 'belanja'), hasLength(2));
});
test('query tak cocok kembalikan kosong', () {
  expect(filterNotes(list, 'zzz-tak-ada'), isEmpty);
});
// dart format on

  test('query kosong mempertahankan semua catatan dan urutannya', () {
    expect(filterNotes(list, ''), orderedEquals(list));
  });

  test('spasi di tepi query diabaikan', () {
    expect(filterNotes(list, '  belanja  '), hasLength(2));
  });

  test('query hanya spasi mengembalikan semua catatan', () {
    expect(filterNotes(list, '   '), orderedEquals(list));
  });

  test('hanya judul dicari, sumber tidak dimutasi', () {
    final source = List<Note>.unmodifiable(list);
    final result = filterNotes(source, 'BELANJA');
    expect(result.map((note) => note.id), [1, 2]);
    expect(source, orderedEquals(list));
    expect(result.first, same(list.first));
    expect(filterNotes([], 'belanja'), isEmpty);
  });
}
