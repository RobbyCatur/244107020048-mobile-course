import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week15_secure_notes/app/security/token_store.dart';
import 'package:week15_secure_notes/app/monitoring/monitoring_provider.dart';
import 'package:week15_secure_notes/core/monitoring.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:week15_secure_notes/main.dart' as app;
import 'package:week15_secure_notes/app/database/app_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tambah catatan persisten, cari, lalu hapus data uji', (
    tester,
  ) async {
    await app.main();
    await tester.pumpAndSettle();
    final title = 'Integration ${DateTime.now().microsecondsSinceEpoch}';
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), title);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    final database = await openAppDatabase();
    expect(
      await database.query('notes', where: 'title = ?', whereArgs: [title]),
      hasLength(1),
    );
    await tester.enterText(find.byType(TextField).first, title);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, title), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus catatan'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, title), findsNothing);
    final remaining = await database.rawQuery(
      'SELECT COUNT(*) AS count FROM notes',
    );
    final emptyMessage = (remaining.first['count'] as num) > 0
        ? 'Tidak ada catatan yang cocok.'
        : 'Belum ada catatan.';
    expect(find.text(emptyMessage), findsOneWidget);
    expect(
      await database.query('notes', where: 'title = ?', whereArgs: [title]),
      isEmpty,
    );
    await tester.tap(find.byTooltip('Pemeriksaan beta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lokal, tidak mengirim data'), findsOneWidget);
    await tester.tap(find.text('Uji event beta'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Event beta_feedback_sent dicatat.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Uji error nonfatal'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Pemeriksaan Beta'));
    final monitoring = ProviderScope.containerOf(
      context,
    ).read(monitoringProvider);
    expect(monitoring, isA<LocalMonitoring>());
    expect((monitoring as LocalMonitoring).events, ['beta_feedback_sent:home']);
    expect(monitoring.errors, 1);
  });

  testWidgets('secure storage native menyimpan dan menghapus token sintetis', (
    tester,
  ) async {
    const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(storageNamespace: 'p15_storage_demo'),
    );
    final store = TokenStore(storage);
    final preferences = await SharedPreferences.getInstance();
    try {
      await preferences.setString(
        'p15_public_demo',
        'P15_PLAIN_SYNTHETIC_ONLY',
      );
      await store.save(
        'P15_ACCESS_SYNTHETIC_ONLY',
        'P15_REFRESH_SYNTHETIC_ONLY',
      );
      expect(await store.readAccess(), 'P15_ACCESS_SYNTHETIC_ONLY');
      expect(
        await storage.read(key: 'refresh_token'),
        'P15_REFRESH_SYNTHETIC_ONLY',
      );
      final preferenceFiles = Directory(
        '/data/user/0/com.example.week5_offline_notes/shared_prefs',
      ).listSync().whereType<File>().toList();
      final contents = preferenceFiles
          .map((file) => file.readAsStringSync())
          .toList();
      expect(
        contents.any((text) => text.contains('P15_PLAIN_SYNTHETIC_ONLY')),
        isTrue,
      );
      expect(
        contents.any((text) => text.contains('P15_ACCESS_SYNTHETIC_ONLY')),
        isFalse,
      );
      expect(
        contents.any((text) => text.contains('P15_REFRESH_SYNTHETIC_ONLY')),
        isFalse,
      );
      // Report only the verdict, never preference values or existing credentials.
      // ignore: avoid_print
      print(
        'P15_STORAGE: plain marker visible; secure markers absent; native read passed.',
      );
      await store.clear();
      expect(await store.readAccess(), isNull);
      expect(await storage.read(key: 'refresh_token'), isNull);
    } finally {
      await store.clear();
      await preferences.remove('p15_public_demo');
    }
  });
}
