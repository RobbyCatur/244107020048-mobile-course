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

# Praktikum 2: Service dan arsitektur

| Bagian | Tanggung jawab |
|------|-----------------------|
| `features/chat/domain/chat_repository.dart` | Kontrak stream jawaban dan penyimpanan key |
| `features/chat/domain/ask_ai.dart` | Validasi input, batas 10 permintaan per sesi, cache memori |
| `features/chat/data/gemini_chat_repository.dart` | HTTPS, secure storage, decoding SSE, timeout dan pemetaan error |
| `features/chat/presentation/chat_providers.dart` | State jawaban, indikator proses, dan error |
| `features/chat/presentation/chat_page.dart` | Input, persetujuan, dan tampilan jawaban |

Model dipilih melalui konfigurasi publik `AI_MODEL`; tidak ada model yang diasumsikan tersedia pada akun. Key dimasukkan melalui dialog tersembunyi dan disimpan oleh secure storage. Menghapus key juga membersihkan cache jawaban.

Adapter memakai pola Interactions API dari [dokumentasi Gemini](https://ai.google.dev/gemini-api/docs/text-generation). Model dan hak akses harus diperiksa kembali pada akun sebelum uji layanan. Pada adapter chat yang digunakan layar aplikasi, API key dibaca dari secure storage dan dikirim melalui header HTTPS. Cuplikan `AiService` sumber tetap memakai parameter URL sesuai codelab dan tidak dipanggil oleh layar chat.

# Praktikum 3: Chat dan fallback

Tombol kirim baru aktif setelah pengguna menyatakan pertanyaannya tidak memuat data pribadi. Indikator proses terlihat saat permintaan berjalan. Jawaban diperbarui saat chunk diterima, dan tombol kirim dinonaktifkan selama proses agar permintaan tidak bertumpuk.

Pesan berbeda tersedia untuk konfigurasi kosong, akses ditolak, model tidak tersedia, rate limit, timeout, dan gangguan layanan. Respons error server tidak ditampilkan mentah. Daftar catatan dan pencarian tidak bergantung pada layanan AI.

OCR dan speech-to-text tidak ditambahkan karena tugas mini project meminta satu fitur AI. Method ilustrasi `recognizeText` dan `speechToText` pada halaman tidak dianggap tersedia pada `AiService` sumber.

## Pengujian

Analisis tercatat bersih dan 58 unit/widget test lulus. Tambahan test memeriksa SSE, header key, system prompt, konfigurasi kosong, HTTP 401/403/404/429/500, respons rusak, cache, batas sesi, persetujuan pengguna, dan tampilan jawaban. Semua respons AI dalam test berasal dari fake atau HTTP mock; bukan keluaran model sungguhan.

- [`docs/evidence/analyze-emulator-retry.txt`](docs/evidence/analyze-emulator-retry.txt)
- [`docs/evidence/tests-emulator-retry.txt`](docs/evidence/tests-emulator-retry.txt)
- [`docs/evidence/format-emulator-retry.txt`](docs/evidence/format-emulator-retry.txt)

Satu test sempat menemukan `FormatException` dari stream yang lolos pemetaan error. Delegasi `yield*` diganti iterasi `await for` di dalam batas `try/catch`; test yang sama kemudian lulus.

<img src="screenshots/05-chat-tanpa-key-emulator.png" width="280">

Pengujian pada emulator `10inch` dalam mode profile memeriksa tombol kirim sebelum persetujuan, pesan konfigurasi AI kosong, dan navigasi kembali ke daftar catatan. Ketiganya berhasil. Bukti tersimpan pada [hasil uji chat](docs/evidence/device-chat-results.json) dan [log build profile](docs/evidence/android-profile-10inch.txt). Uji Gemini nyata juga berhasil pada emulator tersebut dengan model `gemini-3.5-flash-lite`. Pertanyaan “Apa itu widget Flutter? Jawab satu kalimat.” menghasilkan jawaban yang tampil di layar chat. API key disimpan melalui dialog aplikasi ke secure storage. Bukti permintaan layanan ada pada [hasil API](docs/evidence/gemini-live-service.json), sedangkan hasil aplikasi tersimpan pada [hasil chat nyata](docs/evidence/device-chat-live-results.json).

<img src="screenshots/06-chat-gemini-emulator.png" width="280">

# Tugas: Risiko dan mitigasi

| Risiko | Kontrol yang diterapkan | Batas yang masih ada |
|------|-----------------------|---|
| Key terbaca dari source/log | Secure storage, input tersembunyi, header HTTPS, tanpa log payload | Key masih digunakan pada klien; produksi memerlukan backend dan pembatasan key |
| Pengiriman data pribadi | Persetujuan eksplisit; catatan tidak dikirim otomatis | Pengguna masih dapat mengetik data sensitif; peringatan bukan jaminan |
| Biaya berulang | Cache memori dan batas 10 request per sesi | Batas sesi dapat diulang dengan restart; kuota server tetap diperlukan |
| Jawaban keliru | System prompt singkat dan peringatan pemeriksaan jawaban | Kebenaran keluaran model tidak dapat dijamin |
| Layanan gagal | Timeout, pesan ramah, penggunaan catatan offline | Tidak ada jawaban AI baru tanpa jaringan dan layanan aktif |

## Cara menjalankan

```bash
cd 10-week-10-ai-feature-integration
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=AI_MODEL=gemini-3.5-flash-lite
```

Isi key melalui ikon kunci di layar Asisten Belajar. Jangan menaruh key pada `--dart-define`. Konfigurasi model adalah nama publik; key merupakan kredensial.

# Refleksi

Chat dipilih karena dapat membantu pertanyaan singkat tentang materi Flutter tanpa meminta akses kamera atau mikrofon. Pemisahan repository membuat alur stream dan kegagalan layanan dapat diuji tanpa mengirim permintaan berbayar.

Persetujuan pengguna, key tersembunyi, dan tidak adanya pengiriman catatan otomatis mengurangi pengiriman yang tidak disengaja. Untuk distribusi nyata, backend tetap diperlukan agar kredensial penyedia layanan tidak bergantung pada perlindungan aplikasi klien.

Indikator loading dan pesan konfigurasi kosong diperlukan supaya pengguna memahami perbedaan antara fitur yang belum diatur dengan aplikasi yang rusak. Fallback yang tersedia adalah fitur catatan dan search offline.

Prompt, output awal, serta keputusan tercatat pada [`docs/ai-log.md`](docs/ai-log.md).

# Referensi

- [Codelab pertemuan](https://jti-polinema.github.io/flutter-codelab/10-minggu-10-ai-feature-integration/index.html)
- [Flutter: Pengujian aplikasi](https://docs.flutter.dev/testing/overview)
