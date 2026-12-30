import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/error_view.dart';
import '../providers/notes_providers.dart';
import '../providers/search_providers.dart';
import '../widgets/notes_list.dart';
import '../widgets/notes_search_field.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const NotesSearchField(),
        Expanded(child: _results(ref)),
      ],
    );
  }

  Widget _results(WidgetRef ref) {
    final state = ref.watch(searchResultsProvider);
    final hasNotes = ref.watch(notesProvider).value?.isNotEmpty ?? false;
    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: 'Gagal memuat catatan: $e',
        onRetry: () => ref.invalidate(notesProvider),
      ),
      data: (notes) => notes.isEmpty
          ? Center(
              child: Text(
                hasNotes
                    ? 'Tidak ada catatan yang cocok.'
                    : 'Belum ada catatan.',
              ),
            )
          : NotesList(notes),
    );
  }
}
