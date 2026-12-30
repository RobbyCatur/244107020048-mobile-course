import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week11_performance_notes/features/chat/data/gemini_chat_repository.dart';
import 'package:week11_performance_notes/features/chat/domain/ask_ai.dart';
import 'package:week11_performance_notes/features/chat/domain/chat_repository.dart';
import 'package:week11_performance_notes/features/chat/presentation/chat_page.dart';
import 'package:week11_performance_notes/features/chat/presentation/chat_providers.dart';

class FakeChatRepository implements ChatRepository {
  int calls = 0;
  @override
  Stream<String> ask(String question) async* {
    calls++;
    yield 'Jawaban ';
    yield 'contoh dari fake.';
  }

  @override
  Future<void> saveApiKey(String value) async {}
  @override
  Future<void> clearApiKey() async {}
}

void main() {
  GeminiChatRepository repository({
    String? key = 'FAKE_KEY_TEST_ONLY',
    String model = 'test-model',
    required MockClient client,
  }) => GeminiChatRepository(
    readKey: () async => key,
    writeKey: (_) async {},
    deleteKey: () async {},
    createClient: () => client,
    model: model,
  );

  test(
    'SSE mengirim prompt sistem, key di header, dan menggabungkan chunk',
    () async {
      final repo = repository(
        client: MockClient((request) async {
          expect(request.url.queryParameters.containsKey('key'), isFalse);
          expect(request.headers['x-goog-api-key'], 'FAKE_KEY_TEST_ONLY');
          final body = jsonDecode(request.body) as Map;
          expect(body['system_instruction'], chatSystemPrompt);
          expect(body['input'], 'Apa itu widget?');
          expect(body['store'], false);
          return http.Response(
            'data: {"event_type":"step.delta","delta":{"type":"text","text":"Halo "}}\n\n'
            'data: {"event_type":"step.delta","delta":{"type":"text","text":"Flutter"}}\n\n',
            200,
          );
        }),
      );
      expect(await repo.ask('Apa itu widget?').join(), 'Halo Flutter');
    },
  );

  test('tanpa key tidak ada panggilan HTTP', () async {
    final repo = repository(
      key: null,
      client: MockClient((_) async {
        fail('HTTP tidak boleh dipanggil tanpa konfigurasi');
      }),
    );
    await expectLater(repo.ask('Halo').toList(), throwsA(isA<ChatException>()));
  });

  test('tanpa model tidak ada panggilan HTTP', () async {
    final repo = repository(
      model: '',
      client: MockClient((_) async {
        fail('HTTP tidak boleh dipanggil tanpa model');
      }),
    );
    await expectLater(repo.ask('Halo').toList(), throwsA(isA<ChatException>()));
  });

  for (final status in [401, 403, 404, 429, 500]) {
    test('HTTP $status menghasilkan pesan ramah tanpa payload', () async {
      final repo = repository(
        client: MockClient(
          (_) async => http.Response('PRIVATE_SERVER_PAYLOAD', status),
        ),
      );
      await expectLater(
        repo.ask('Halo').toList(),
        throwsA(
          isA<ChatException>().having(
            (e) => e.message.contains('PRIVATE_SERVER_PAYLOAD'),
            'redacted',
            false,
          ),
        ),
      );
    });
  }

  test('respons rusak tidak membocorkan exception teknis', () async {
    final repo = repository(
      client: MockClient(
        (_) async => http.Response('data: invalid-json\n', 200),
      ),
    );
    await expectLater(repo.ask('Halo').toList(), throwsA(isA<ChatException>()));
  });

  test('cache mencegah request ulang, input kosong ditolak', () async {
    final repo = FakeChatRepository();
    final ask = AskAi(repo);
    expect(await ask('Halo').join(), 'Jawaban contoh dari fake.');
    expect(await ask('  Halo  ').join(), 'Jawaban contoh dari fake.');
    expect(repo.calls, 1);
    await expectLater(ask('  ').toList(), throwsA(isA<ChatException>()));
  });

  test('batas sesi menolak request kesebelas', () async {
    final repo = FakeChatRepository();
    final ask = AskAi(repo);
    for (var i = 0; i < 10; i++) {
      await ask('Pertanyaan $i').toList();
    }
    await expectLater(ask('Kesebelas').toList(), throwsA(isA<ChatException>()));
    expect(repo.calls, 10);
  });

  testWidgets(
    'dialog key menyamarkan input dan menutup tanpa controller disposed',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
          ],
          child: const MaterialApp(home: ChatPage()),
        ),
      );
      await tester.tap(find.byTooltip('Atur kunci AI'));
      await tester.pumpAndSettle();
      final field = find.widgetWithText(TextField, 'API key');
      expect(tester.widget<TextField>(field).obscureText, isTrue);
      await tester.enterText(field, 'EXAMPLE_KEY_TEST_ONLY');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan kunci diperbarui.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('chat memerlukan persetujuan dan merender jawaban stream', (
    tester,
  ) async {
    final repo = FakeChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ChatPage()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Apa itu Flutter?');
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Kirim pertanyaan'));
    await tester.pumpAndSettle();
    expect(find.text('Jawaban contoh dari fake.'), findsOneWidget);
    expect(repo.calls, 1);
  });
}
