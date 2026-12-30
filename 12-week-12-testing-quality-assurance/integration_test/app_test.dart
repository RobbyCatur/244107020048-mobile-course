import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week12_tested_notes/main.dart' as app;
import 'package:week12_tested_notes/app/database/app_database.dart';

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
    expect(find.text('Tidak ada catatan yang cocok.'), findsOneWidget);
    expect(
      await database.query('notes', where: 'title = ?', whereArgs: [title]),
      isEmpty,
    );
  });
}
