import 'dart:convert';
import 'dart:io';

import 'package:week11_performance_notes/features/notes/domain/entities/note.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/filter_notes.dart';
import 'package:week11_performance_notes/features/notes/domain/usecases/search_notes.dart';

void main() {
  final notes = List.generate(
    20000,
    (i) => Note(
      id: i,
      title: 'Catatan BELANJA perlengkapan praktikum nomor $i',
      updatedAt: DateTime(2026),
    ),
  );
  final indexWatch = Stopwatch()..start();
  final index = SearchNotes(notes);
  indexWatch.stop();
  const queries = ['b', 'be', 'bel', 'belanja', '999', 'tak-cocok'];
  int run(List<Note> Function(String) search) {
    var total = 0;
    for (var i = 0; i < 30; i++) {
      for (final query in queries) {
        total += search(query).length;
      }
    }
    return total;
  }

  run((query) => filterNotes(notes, query));
  run(index.call);
  final before = Stopwatch()..start();
  final countBefore = run((query) => filterNotes(notes, query));
  before.stop();
  final after = Stopwatch()..start();
  final countAfter = run(index.call);
  after.stop();
  if (countBefore != countAfter) throw StateError('Hasil tidak setara');
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'scope': 'Dart VM microbenchmark; bukan frame profiling Flutter',
      'notes': notes.length,
      'queries': queries.length * 30,
      'index_build_us': indexWatch.elapsedMicroseconds,
      'before_us': before.elapsedMicroseconds,
      'after_us': after.elapsedMicroseconds,
      'matched_total': countAfter,
      'rss_bytes_at_end': ProcessInfo.currentRss,
    }),
  );
}
