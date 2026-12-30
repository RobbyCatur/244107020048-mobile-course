import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../app/database/app_database.dart';
import '../../../../core/failures.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../models/post_model.dart';
import '../remote/post_remote_data_source.dart';

class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl({
    PostRemoteDataSource? remote,
    Future<Database> Function()? openDb,
  }) : _remote = remote ?? PostRemoteDataSource(),
       _openDb = openDb ?? openAppDatabase;

  final PostRemoteDataSource _remote;
  final Future<Database> Function() _openDb;

  @override
  Future<({List<Post> posts, Failure? failure})> readCachedPosts() async {
    try {
      final db = await _openDb();
      final rows = await db.query('cached_posts', orderBy: 'id ASC');
      return (
        posts: rows
            .map((row) => PostModel.fromCacheRow(row).toEntity())
            .toList(),
        failure: null,
      );
    } catch (e) {
      return (
        posts: const <Post>[],
        failure: LocalFailure('Gagal membaca cache artikel: $e'),
      );
    }
  }

  @override
  Future<({List<Post> posts, Failure? failure})> refreshFromRemote() async {
    try {
      final payloads = await _remote.fetchPosts();
      final models = payloads.map(PostModel.fromJson).toList();
      final db = await _openDb();
      final cachedAt = DateTime.now().toIso8601String();
      await db.transaction((txn) async {
        for (final model in models) {
          await txn.insert(
            'cached_posts',
            model.toCacheRow(cachedAt: cachedAt),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
      return (
        posts: models.map((model) => model.toEntity()).toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (
        posts: const <Post>[],
        failure: NetworkFailure(
          'Jaringan tidak tersedia: ${e.message ?? e.type.name}',
        ),
      );
    } catch (e) {
      return (
        posts: const <Post>[],
        failure: NetworkFailure('Gagal menyimpan artikel: $e'),
      );
    }
  }
}
