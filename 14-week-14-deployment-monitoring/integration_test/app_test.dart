import 'package:week14_beta_notes/app/monitoring/monitoring_provider.dart';
import 'package:week14_beta_notes/core/monitoring.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week14_beta_notes/main.dart' as app;
import 'package:week14_beta_notes/app/database/app_database.dart';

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
}
