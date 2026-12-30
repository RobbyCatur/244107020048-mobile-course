import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/posts/domain/entities/post.dart';
import 'package:week11_performance_notes/features/posts/domain/repositories/post_repository.dart';

class FakePostRepository implements PostRepository {
  FakePostRepository({
    this.cached = const [],
    this.remote = const [],
    this.cachedFailure,
    this.remoteFailure,
  });

  final List<Post> cached;
  final List<Post> remote;
  final Failure? cachedFailure;
  final Failure? remoteFailure;

  int refreshCalls = 0;

  @override
  Future<({List<Post> posts, Failure? failure})> readCachedPosts() async => (
    posts: cachedFailure == null ? cached : const <Post>[],
    failure: cachedFailure,
  );

  @override
  Future<({List<Post> posts, Failure? failure})> refreshFromRemote() async {
    refreshCalls++;
    return (
      posts: remoteFailure == null ? remote : const <Post>[],
      failure: remoteFailure,
    );
  }
}
