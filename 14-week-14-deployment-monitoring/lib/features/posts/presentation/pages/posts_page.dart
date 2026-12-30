import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/error_view.dart';
import '../providers/posts_providers.dart';

class PostsPage extends ConsumerWidget {
  const PostsPage({super.key});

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
            error: (e, _) => ErrorView(
              message: 'Gagal memuat artikel: $e',
              onRetry: () => ref.invalidate(postsProvider),
            ),
            data: (items) => RefreshIndicator(
              onRefresh: () async {
                ref.read(forceOfflineProvider.notifier).state = false;
                ref.read(refreshPostsProvider).resetThrottle();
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
