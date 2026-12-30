import '../entities/note.dart';

List<Note> filterNotes(List<Note> notes, String query) {
  final normalized = query.trim().toLowerCase();
  return notes
      .where((note) => note.title.toLowerCase().contains(normalized))
      .toList();
}
