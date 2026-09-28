import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/note_repository.dart';
import '../data/sync.dart';
import 'settings_page.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Catatan baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            TextField(
              controller: bodyController,
              decoration: const InputDecoration(labelText: 'Isi'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved == true && titleController.text.trim().isNotEmpty) {
      await ref
          .read(noteRepositoryProvider)
          .addNote(title: titleController.text.trim(),
              body: bodyController.text);
      ref.invalidate(notesProvider);
      ref.invalidate(dirtyCountProvider);
    }
  }

  Future<void> _sync(BuildContext context, WidgetRef ref) async {
    final synced = await syncNotes(ref.read(noteRepositoryProvider));
    ref.invalidate(notesProvider);
    ref.invalidate(dirtyCountProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(synced == 0
          ? 'Tidak ada catatan yang perlu disinkronkan'
          : '$synced catatan berhasil disinkronkan'),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirty = ref.watch(dirtyCountProvider).value ?? 0;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Offline Notes'),
          actions: [
            if (dirty > 0)
              Chip(
                label: Text('$dirty belum tersinkron'),
                backgroundColor: Colors.orange.shade200,
              ),
            IconButton(
              tooltip: 'Sinkronkan catatan',
              icon: const Icon(Icons.cloud_upload_outlined),
              onPressed: () => _sync(context, ref),
            ),
            IconButton(
              tooltip: 'Pengaturan',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const SettingsPage()),
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Catatan'),
              Tab(text: 'Artikel (cache-first)'),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () => _addNote(context, ref),
            child: const Icon(Icons.add),
          ),
        ),
        body: const TabBarView(
          children: [
            _NotesTab(),
            _PostsTab(),
          ],
        ),
      ),
    );
  }
}

class _NotesTab extends ConsumerWidget {
  const _NotesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    return notes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Gagal memuat catatan: $e'),
            TextButton(
              onPressed: () => ref.invalidate(notesProvider),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
      data: (items) => items.isEmpty
          ? const Center(child: Text('Belum ada catatan.'))
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final note = items[index];
                return ListTile(
                  title: Text(note.title),
                  subtitle: Text(
                    '${note.body}\n${note.updatedAt.toLocal()} '
                    '· ${note.dirty ? "belum tersinkron" : "tersinkron"}',
                  ),
                  isThreeLine: note.body.isNotEmpty,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: note.id == null
                        ? null
                        : () async {
                            await ref
                                .read(noteRepositoryProvider)
                                .deleteNote(note.id!);
                            ref.invalidate(notesProvider);
                            ref.invalidate(dirtyCountProvider);
                          },
                  ),
                );
              },
            ),
    );
  }
}

class _PostsTab extends ConsumerWidget {
  const _PostsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsProvider);
    final forceOffline = ref.watch(forceOfflineProvider);
    return Column(
      children: [
        SwitchListTile(
          title: const Text('forceOffline (simulasi mode pesawat)'),
          subtitle: const Text('Matikan untuk mencoba cache tanpa internet'),
          value: forceOffline,
          onChanged: (value) =>
              ref.read(forceOfflineProvider.notifier).state = value,
        ),
        Expanded(
          child: posts.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat artikel: $e'),
                  TextButton(
                    onPressed: () => ref.invalidate(postsProvider),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
            data: (items) => RefreshIndicator(
              onRefresh: () async {
                ref.read(forceOfflineProvider.notifier).state = false;
                resetPostRefreshThrottle();
                ref.invalidate(postsProvider);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Cache kosong. Tarik untuk memuat artikel dari '
                        'jaringan.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    for (final post in items)
                      ListTile(
                        title: Text(post.title),
                        subtitle: Text(post.body),
                      ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
