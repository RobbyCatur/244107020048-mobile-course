import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../app/database/app_database.dart';
import '../../../../core/failures.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/get_cached_posts.dart';
import '../../domain/usecases/refresh_posts.dart';

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepositoryImpl(openDb: openAppDatabase),
);

final getCachedPostsProvider = Provider<GetCachedPosts>(
  (ref) => GetCachedPosts(ref.watch(postRepositoryProvider)),
);

/// Instance ini juga menyimpan batas waktu refresh, makanya pakai
/// Provider biasa (bukan autoDispose) agar state throttle bertahan.
final refreshPostsProvider = Provider<RefreshPosts>(
  (ref) => RefreshPosts(ref.watch(postRepositoryProvider)),
);

final forceOfflineProvider = StateProvider<bool>((ref) => false);

final postsProvider = FutureProvider<List<Post>>((ref) async {
  final cached = await ref.watch(getCachedPostsProvider).call();
  if (cached.failure != null) throw AppException(cached.failure!);
  unawaited(_refreshInBackground(ref));
  return cached.posts;
});

Future<void> _refreshInBackground(Ref ref) async {
  final result = await ref
      .read(refreshPostsProvider)
      .call(offlineMode: ref.read(forceOfflineProvider));
  if (result.skipped || result.failure != null) return;
  ref.invalidate(postsProvider);
}
