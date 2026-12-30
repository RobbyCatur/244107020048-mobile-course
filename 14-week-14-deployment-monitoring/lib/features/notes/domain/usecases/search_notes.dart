import '../entities/note.dart';

/// Indeks hanya hidup selama snapshot daftar sumber tidak berubah.
class SearchNotes {
  SearchNotes(List<Note> notes)
    : _notes = List.unmodifiable(notes),
      _titles = notes.map((note) => note.title.toLowerCase()).toList();

  final List<Note> _notes;
  final List<String> _titles;

  List<Note> call(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return List.of(_notes);
    return [
      for (var i = 0; i < _notes.length; i++)
        if (_titles[i].contains(normalized)) _notes[i],
    ];
  }
}
