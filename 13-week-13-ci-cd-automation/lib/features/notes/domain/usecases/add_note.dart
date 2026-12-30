import '../../../../core/failures.dart';
import '../../../../is_valid_task_title.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class AddNote {
  const AddNote(this._repository);

  final NoteRepository _repository;

  Future<({Note? note, Failure? failure})> call({
    required String title,
    String body = '',
  }) {
    final trimmed = title.trim();
    if (!isValidTaskTitle(title)) {
      return Future.value((
        note: null,
        failure: const ValidationFailure('Judul tidak boleh kosong'),
      ));
    }
    return _repository.addNote(title: trimmed, body: body);
  }
}
