import 'package:dio/dio.dart';

import '../../../../app/network/http_client.dart';

class PostRemoteDataSource {
  PostRemoteDataSource({Dio? client}) : _client = client ?? httpClient();

  final Dio _client;

  static const _endpoint = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<Map<String, Object?>>> fetchPosts() async {
    final response = await _client.get<Object?>(
      _endpoint,
      queryParameters: const {'_limit': 20},
    );
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Respons JSON bukan daftar post');
    }
    return data.cast<Map<String, Object?>>();
  }
}
