import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance_notes/core/failures.dart';
import 'package:week11_performance_notes/features/posts/domain/entities/post.dart';
import 'package:week11_performance_notes/features/posts/domain/usecases/get_cached_posts.dart';
import 'package:week11_performance_notes/features/posts/domain/usecases/refresh_posts.dart';

import '../../../../support/fake_post_repository.dart';

const _post = Post(id: 1, title: 'Judul', body: 'Isi');

void main() {
  group('GetCachedPosts', () {
    test('meneruskan isi cache', () async {
      final repo = FakePostRepository(cached: const [_post]);
      final result = await GetCachedPosts(repo).call();
      expect(result.failure, isNull);
      expect(result.posts, const [_post]);
    });

    test('meneruskan failure cache', () async {
      final repo = FakePostRepository(
        cachedFailure: const LocalFailure('tabel hilang (simulasi)'),
      );
      final result = await GetCachedPosts(repo).call();
      expect(result.failure, isA<LocalFailure>());
      expect(result.posts, isEmpty);
    });
  });

  group('RefreshPosts', () {
    final clock = _FakeClock(DateTime(2026, 10, 9, 10));
    final repo = FakePostRepository(remote: const [_post]);

    test('mode offline tidak memanggil jaringan sama sekali', () async {
      final useCase = RefreshPosts(repo, now: clock.now);
      final result = await useCase.call(offlineMode: true);
      expect(result.skipped, isTrue);
      expect(repo.refreshCalls, 0);
    });

    test('memanggil jaringan lalu skip sebelum lewat 30 detik', () async {
      repo.refreshCalls = 0;
      final useCase = RefreshPosts(repo, now: clock.now);
      final first = await useCase.call();
      clock.advance(const Duration(seconds: 10));
      final second = await useCase.call();
      expect(first.skipped, isFalse);
      expect(first.posts, const [_post]);
      expect(second.skipped, isTrue);
      expect(repo.refreshCalls, 1);
    });

    test('boleh panggil lagi setelah melewati minInterval', () async {
      repo.refreshCalls = 0;
      final useCase = RefreshPosts(repo, now: clock.now);
      await useCase.call();
      clock.advance(const Duration(seconds: 31));
      await useCase.call();
      expect(repo.refreshCalls, 2);
    });

    test('pull-to-refresh melepas batas waktu', () async {
      repo.refreshCalls = 0;
      final useCase = RefreshPosts(repo, now: clock.now);
      await useCase.call();
      useCase.resetThrottle();
      await useCase.call();
      expect(repo.refreshCalls, 2);
    });

    test(
      'failure jaringan tidak membuat user terkunci percobaan berikutnya',
      () async {
        final failing = FakePostRepository(
          remoteFailure: const NetworkFailure('timeout (simulasi)'),
        );
        final useCase = RefreshPosts(failing, now: clock.now);
        final result = await useCase.call();
        expect(result.failure, isA<NetworkFailure>());
        await useCase.call();
        expect(failing.refreshCalls, 2);
      },
    );
  });
}

class _FakeClock {
  _FakeClock(this._current);

  DateTime _current;

  DateTime now() => _current;

  void advance(Duration delta) => _current = _current.add(delta);
}
