import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/note.dart';
import '../../domain/usecases/search_notes.dart';
import 'notes_providers.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

final searchResultsProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref.watch(searchIndexProvider).whenData((index) => index(query));
});

final searchIndexProvider = Provider<AsyncValue<SearchNotes>>((ref) {
  return ref.watch(notesProvider).whenData(SearchNotes.new);
});
