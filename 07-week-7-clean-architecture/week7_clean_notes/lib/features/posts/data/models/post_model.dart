import 'dart:convert';

import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
  });

  factory PostModel.fromJson(Map<String, Object?> json) => PostModel(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
  );

  factory PostModel.fromCacheRow(Map<String, Object?> row) {
    final payload =
        jsonDecode(row['payload'] as String) as Map<String, Object?>;
    return PostModel.fromJson(payload);
  }

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'body': body};

  Map<String, Object?> toCacheRow({required String cachedAt}) => {
    'id': id,
    'payload': jsonEncode(toJson()),
    'cached_at': cachedAt,
  };

  Post toEntity() => Post(id: id, title: title, body: body);
}
