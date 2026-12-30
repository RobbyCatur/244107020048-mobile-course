| Key | Value |
|------|-----------------------|
| Nama | Robby Catur Wicaksono |
| NIM | 244107020048 |
| Kelas | TI - 3H |
| Mata Kuliah | Pemrograman Mobile |

Proyek ini melanjutkan aplikasi catatan P9 dengan fitur chat Asisten Belajar. Pengguna menulis pertanyaan umum, menyetujui pengiriman, lalu menerima potongan jawaban melalui stream. Catatan lokal tidak dilampirkan ke pertanyaan. Tanpa konfigurasi layanan, aplikasi menampilkan pesan dan fitur offline tetap dapat dipakai.

# Praktikum 1: Dependency dan kesesuaian codelab

Dependency `http: ^1.2.0` dan `flutter_secure_storage: ^9.0.0` mengikuti cuplikan [codelab P10](https://jti-polinema.github.io/flutter-codelab/10-minggu-10-ai-feature-integration/index.html). Riverpod 3 milik proyek dipertahankan karena contoh `riverpod: ^2.5.0` berbenturan dengan `flutter_riverpod` yang sudah digunakan.

File [`lib/ai/ai_service.dart`](lib/ai/ai_service.dart) mengikuti kode `AiService` pada codelab. Salinan sumber tersimpan pada [`docs/codelab/ai_service.dart.txt`](docs/codelab/ai_service.dart.txt). Untuk memenuhi instruksi chat streaming, layar Asisten Belajar menggunakan adapter `GeminiChatRepository` dengan endpoint streaming, key pada header, timeout, dan pemetaan error.

## 1. Kode service pada codelab

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AiService {
  final _storage = const FlutterSecureStorage();
  final _apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  Future<String> ask(String question) async {
    final apiKey = await _storage.read(key: 'ai_api_key');
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API key tidak tersedia. Silakan atur di pengaturan.');
    }

    final response = await http.post(
      Uri.parse('$_apiUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [{
          'parts': [{'text': question}]
        }]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Gagal memanggil AI API: ${response.statusCode}');
    }
  }

  Future<void> saveApiKey(String key) async {
    await _storage.write(key: 'ai_api_key', value: key);
  }
}
```
