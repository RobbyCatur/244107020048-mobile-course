import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/notes/presentation/pages/notes_page.dart';
import '../../../features/notes/presentation/providers/notes_providers.dart';
import '../../../features/notes/presentation/widgets/add_note_dialog.dart';
import '../../../features/posts/presentation/pages/posts_page.dart';
import '../../../routes.dart';

/// Shell lintas fitur: fitur notes dan posts tidak saling impor,
/// keduanya digabung di sini.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _addNote(WidgetRef ref, BuildContext context) async {
    final input = await showAddNoteDialog(context);
    if (input == null || !context.mounted) return;
    final failure = await ref
        .read(notesProvider.notifier)
        .add(title: input.title, body: input.body);
    if (failure != null && context.mounted) {
      _notify(context, failure.message);
    }
  }

  Future<void> _sync(WidgetRef ref, BuildContext context) async {
    final result = await ref.read(notesProvider.notifier).sync();
    if (!context.mounted) return;
    if (result.failure != null) {
      _notify(context, result.failure!.message);
      return;
    }
    _notify(
      context,
      result.synced == 0
          ? 'Tidak ada catatan yang perlu disinkronkan'
          : '${result.synced} catatan berhasil disinkronkan',
    );
  }

  void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirty = ref.watch(unsyncedNoteCountProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Offline Notes'),
          actions: [
            IconButton(
              tooltip: 'Pemeriksaan beta',
              icon: const Icon(Icons.bug_report_outlined),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.beta),
            ),
            IconButton(
              tooltip: 'Asisten belajar',
              icon: const Icon(Icons.auto_awesome_outlined),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.chat),
            ),
            if (dirty > 0)
              Chip(
                label: Text('$dirty belum tersinkron'),
                backgroundColor: Colors.orange.shade200,
              ),
            IconButton(
              tooltip: 'Sinkronkan catatan',
              icon: const Icon(Icons.cloud_upload_outlined),
              onPressed: () => _sync(ref, context),
            ),
            IconButton(
              tooltip: 'Pengaturan',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Catatan'),
              Tab(text: 'Artikel (cache-first)'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _addNote(ref, context),
          child: const Icon(Icons.add),
        ),
        body: const TabBarView(children: [NotesPage(), PostsPage()]),
      ),
    );
  }
}
