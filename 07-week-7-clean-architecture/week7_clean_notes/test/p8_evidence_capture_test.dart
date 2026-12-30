import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_clean_notes/core/failures.dart';
import 'package:week7_clean_notes/features/notes/domain/entities/note.dart';
import 'package:week7_clean_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week7_clean_notes/features/notes/presentation/providers/notes_providers.dart';
import 'support/fake_note_repository.dart';

void main() {
  testWidgets('capture actual widgets with synthetic fixtures', (tester) async {
    await tester.runAsync(() async {
      final fontPath = Platform.environment['CAPTURE_FONT_PATH'];
      if (fontPath != null) {
        final bytes = await File(fontPath).readAsBytes();
        final loader = FontLoader('Roboto')
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await loader.load();
        final iconFile = File(
          fontPath.replaceFirst(
            'roboto-regular.ttf',
            'materialicons-regular.otf',
          ),
        );
        final iconBytes = await iconFile.readAsBytes();
        final icons = FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.sublistView(iconBytes)));
        await icons.load();
      }
    });
    tester.view.physicalSize = const Size(432, 864);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final boundaryKey = GlobalKey();
    Future<void> capture(String name) async {
      await tester.pumpAndSettle();
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File(
          '../../08-week-8-mid-project-review/screenshots/$name.png',
        );
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> showNotes({bool failDelete = false}) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            noteRepositoryProvider.overrideWithValue(
              FakeNoteRepository(
                items: [
                  Note(
                    id: 1,
                    title: 'Review arsitektur P7',
                    body: 'Data sintetis untuk bukti widget test P8',
                    updatedAt: DateTime(2026, 10, 9),
                    dirty: true,
                  ),
                ],
                deleteFailure: failDelete
                    ? const LocalFailure('Gagal menghapus (simulasi)')
                    : null,
              ),
            ),
          ],
          child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                fontFamily: 'Roboto',
                colorSchemeSeed: Colors.indigo,
                useMaterial3: true,
              ),
              home: Scaffold(
                appBar: AppBar(title: const Text('Offline Notes')),
                body: const NotesPage(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await showNotes(failDelete: true);
    await capture('01-daftar-catatan-widget');
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Gagal menghapus (simulasi)'), findsOneWidget);
    await capture('02-gagal-hapus-widget');
    await showNotes();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan.'), findsOneWidget);
    await capture('03-hapus-berhasil-widget');
  }, skip: Platform.environment['CAPTURE_EVIDENCE'] != '1');
}
