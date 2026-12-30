import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/add_note.dart';

import '../../../../support/fake_note_repository.dart';

void main() {
  test('AddNote memotong spasi dan menyimpan judul bersih', () async {
    final repo = FakeNoteRepository();
    final result = await AddNote(repo).call(title: '  Belanja  ', body: 'susu');
    expect(result.failure, isNull);
    expect(result.note?.title, 'Belanja');
    expect(result.note?.dirty, isTrue);
  });

  test('AddNote menolak judul kosong tanpa menyentuh repository', () async {
    final repo = FakeNoteRepository();
    final result = await AddNote(repo).call(title: '   ');
    expect(result.failure, isA<ValidationFailure>());
    expect(result.note, isNull);
    expect(repo.addCalls, 0);
  });

  test('AddNote meneruskan failure dari repository', () async {
    final repo = FakeNoteRepository(
      addFailure: const LocalFailure('disk penuh (simulasi)'),
    );
    final result = await AddNote(repo).call(title: 'Catatan');
    expect(result.failure, isA<LocalFailure>());
    expect(result.note, isNull);
  });
}
