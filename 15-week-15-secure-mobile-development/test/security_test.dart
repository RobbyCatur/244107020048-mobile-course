import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_notes/app/security/token_store.dart';
import 'package:week15_secure_notes/core/security/input_policy.dart';
import 'package:week15_secure_notes/features/chat/domain/ask_ai.dart';
import 'package:week15_secure_notes/features/chat/domain/chat_repository.dart';

import 'chat_test.dart' show FakeChatRepository;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'save dan logout menghapus access serta refresh token melalui secure storage',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      const storage = FlutterSecureStorage();
      final store = TokenStore(storage);
      await store.save('access-test-only', 'refresh-test-only');
      expect(await store.readAccess(), 'access-test-only');
      await store.clear();
      expect(await store.readAccess(), isNull);
      expect(await storage.read(key: 'refresh_token'), isNull);
    },
  );

  test(
    'pertanyaan dengan email, nomor identitas, dan bearer ditolak sebelum I/O',
    () async {
      final repo = FakeChatRepository();
      final ask = AskAi(repo);
      for (final question in [
        'Hubungi mahasiswa@example.invalid',
        'NIK contoh 1234567890123456',
        'Bearer EXAMPLE_TOKEN_DO_NOT_USE',
      ]) {
        expect(isPublicStudyQuestion(question), isFalse);
        await expectLater(
          ask(question).toList(),
          throwsA(isA<ChatException>()),
        );
      }
      expect(repo.calls, 0);
      expect(isPublicStudyQuestion('Jelaskan widget Flutter'), isTrue);
    },
  );

  test('manifest memblokir backup dan cleartext, memakai system CA', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final config = File(
      'android/app/src/main/res/xml/network_security_config.xml',
    ).readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:usesCleartextTraffic="false"'));
    expect(manifest, contains('@xml/network_security_config'));
    expect(config, contains('cleartextTrafficPermitted="false"'));
    expect(config, contains('certificates src="system"'));
    expect(config, isNot(contains('src="user"')));
  });

  test('error otomatis Firebase direduksi menjadi label tetap', () {
    final source = File(
      'lib/app/monitoring/firebase_monitoring.dart',
    ).readAsStringSync();
    expect(source, contains("StateError('flutter_error_redacted')"));
    expect(source, contains("StateError('unhandled_error_redacted')"));
    expect(source, isNot(contains('recordFlutterFatalError;')));
  });
}
