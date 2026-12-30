import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../domain/ask_ai.dart';
import '../domain/chat_repository.dart';

class GeminiChatRepository implements ChatRepository {
  GeminiChatRepository({
    required this.readKey,
    required this.writeKey,
    required this.deleteKey,
    http.Client Function()? createClient,
    this.model = const String.fromEnvironment('AI_MODEL'),
  }) : createClient = createClient ?? http.Client.new;

  factory GeminiChatRepository.secure() {
    const storage = FlutterSecureStorage();
    return GeminiChatRepository(
      readKey: () => storage.read(key: 'ai_api_key'),
      writeKey: (value) => storage.write(key: 'ai_api_key', value: value),
      deleteKey: () => storage.delete(key: 'ai_api_key'),
    );
  }

  final Future<String?> Function() readKey;
  final Future<void> Function(String) writeKey;
  final Future<void> Function() deleteKey;
  final http.Client Function() createClient;
  final String model;

  @override
  Future<void> saveApiKey(String value) => writeKey(value.trim());

  @override
  Future<void> clearApiKey() => deleteKey();

  @override
  Stream<String> ask(String question) async* {
    final http.Client client = createClient();
    try {
      final apiKey = await readKey();
      if (apiKey == null || apiKey.isEmpty || model.isEmpty) {
        throw const ChatException(
          'Layanan AI belum diatur. Catatan dan pencarian tetap bisa dipakai offline.',
        );
      }
      final request = _request(question, apiKey);
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw ChatException(_errorMessage(response.statusCode));
      }
      await for (final chunk in _readStream(response)) {
        yield chunk;
      }
    } on ChatException {
      rethrow;
    } on TimeoutException {
      throw const ChatException(
        'Layanan AI terlalu lama merespons. Coba lagi.',
      );
    } catch (_) {
      throw const ChatException(
        'AI tidak dapat dihubungi. Gunakan catatan offline.',
      );
    } finally {
      client.close();
    }
  }

  http.Request _request(String question, String key) {
    final request = http.Request(
      'POST',
      Uri.https('generativelanguage.googleapis.com', '/v1beta/interactions', {
        'alt': 'sse',
      }),
    );
    request.headers.addAll({
      'Content-Type': 'application/json',
      'x-goog-api-key': key,
    });
    request.body = jsonEncode({
      'model': model,
      'system_instruction': chatSystemPrompt,
      'input': question,
      'stream': true,
      'store': false,
    });
    return request;
  }

  Stream<String> _readStream(http.StreamedResponse response) async* {
    final lines = response.stream
        .timeout(const Duration(seconds: 20))
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data:')) continue;
      final payload = line.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;
      final event = jsonDecode(payload) as Map<String, dynamic>;
      if (event['event_type'] == 'error') {
        throw const ChatException(
          'Layanan AI menghentikan jawaban. Coba lagi nanti.',
        );
      }
      final delta = event['delta'];
      if (event['event_type'] == 'step.delta' &&
          delta is Map &&
          delta['type'] == 'text' &&
          delta['text'] is String) {
        yield delta['text'] as String;
      }
    }
  }

  String _errorMessage(int status) => switch (status) {
    401 || 403 => 'Kunci atau akses AI ditolak. Periksa pengaturan layanan.',
    404 => 'Model AI tidak tersedia. Periksa konfigurasi AI_MODEL.',
    429 => 'Batas layanan AI tercapai. Tunggu sebelum mencoba lagi.',
    _ => 'Layanan AI sedang bermasalah. Catatan offline tetap tersedia.',
  };
}
