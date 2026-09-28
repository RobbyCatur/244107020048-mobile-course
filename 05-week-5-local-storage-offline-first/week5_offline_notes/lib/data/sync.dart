import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:sqflite/sqflite.dart';

import 'local/db.dart';
import 'repositories/note_repository.dart';

class Post {
  const Post({required this.id, required this.title, required this.body});

  final int id;
  final String title;
  final String body;
}

final forceOfflineProvider = StateProvider<bool>((ref) => false);

final postsProvider = FutureProvider<List<Post>>(
    (ref) => loadPostsCacheFirst(ref));

DateTime? _lastRefreshAt;

void resetPostRefreshThrottle() => _lastRefreshAt = null;

Future<List<Post>> readCachedPosts() async {
  final db = await openNotesDb();
  final rows = await db.query('cached_posts', orderBy: 'id ASC');
  return rows.map((row) {
    final payload =
        jsonDecode(row['payload'] as String) as Map<String, Object?>;
    return Post(
      id: (payload['id'] as num).toInt(),
      title: payload['title'] as String? ?? '',
      body: payload['body'] as String? ?? '',
    );
  }).toList();
}

Future<List<Post>> loadPostsCacheFirst(Ref ref) async {
  final cached = await readCachedPosts(); // dari tabel cached_posts
  // 1. Segera kembalikan cache agar UI tidak blank saat offline.
  // 2. Di background: fetch Dio -> simpan ke cached_posts -> invalidate provider.
  refreshPostsInBackground(ref);
  return cached;
}

void refreshPostsInBackground(Ref ref) {
  if (ref.read(forceOfflineProvider)) return;
  final now = DateTime.now();
  if (_lastRefreshAt != null &&
      now.difference(_lastRefreshAt!) < const Duration(seconds: 30)) {
    return;
  }
  _lastRefreshAt = now;
  unawaited(() async {
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 10),
      ));
      final response = await dio.get<Object?>(
        'https://jsonplaceholder.typicode.com/posts',
        queryParameters: const {'_limit': 20},
      );
      final list = response.data;
      if (list is! List) return;
      final db = await openNotesDb();
      final cachedAt = DateTime.now().toIso8601String();
      await db.transaction((txn) async {
        for (final item in list) {
          await txn.insert('cached_posts', {
            'id': (item as Map<String, Object?>)['id'],
            'payload': jsonEncode(item),
            'cached_at': cachedAt,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      });
      ref.invalidate(postsProvider);
    } catch (_) {
      // Offline: biarkan cache yang tampil, coba lagi pada refresh berikut.
      _lastRefreshAt = null;
    }
  }());
}

Future<int> syncNotes(NoteRepository repo) async {
  final dirtyCount = await repo.countDirty();
  if (dirtyCount == 0) return 0;
  // Simulasi upload: pada project nyata, kirim tiap catatan dirty
  // ke REST API di sini, lalu tandai bersih bila server menjawab 2xx.
  await Future.delayed(const Duration(seconds: 1));
  await repo.markAllSynced();
  return dirtyCount;
}
