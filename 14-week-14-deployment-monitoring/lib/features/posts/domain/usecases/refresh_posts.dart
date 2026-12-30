import '../../../../core/failures.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class RefreshPosts {
  RefreshPosts(
    this._repository, {
    this.minInterval = const Duration(seconds: 30),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final PostRepository _repository;
  final Duration minInterval;
  final DateTime Function() _now;

  DateTime? _lastAttemptAt;

  /// Dipakai pull-to-refresh: boleh ambil jaringan lagi walau belum
  /// melewati [minInterval].
  void resetThrottle() => _lastAttemptAt = null;

  Future<({List<Post> posts, bool skipped, Failure? failure})> call({
    bool offlineMode = false,
  }) async {
    if (offlineMode) {
      return (posts: const <Post>[], skipped: true, failure: null);
    }

    final now = _now();
    final last = _lastAttemptAt;
    if (last != null && now.difference(last) < minInterval) {
      return (posts: const <Post>[], skipped: true, failure: null);
    }
    _lastAttemptAt = now;

    final result = await _repository.refreshFromRemote();
    if (result.failure != null) {
      // Gagal: biarkan cache yang tampil dan coba lagi pada refresh berikut.
      _lastAttemptAt = null;
      return (posts: const <Post>[], skipped: false, failure: result.failure);
    }
    return (posts: result.posts, skipped: false, failure: null);
  }
}
