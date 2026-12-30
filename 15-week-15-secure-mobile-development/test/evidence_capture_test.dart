import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_notes/features/notes/domain/entities/note.dart';
import 'package:week15_secure_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week15_secure_notes/features/notes/presentation/providers/notes_providers.dart';
import 'support/fake_note_repository.dart';
import 'package:week15_secure_notes/features/chat/presentation/chat_page.dart';
import 'package:week15_secure_notes/shared/pages/beta_page.dart';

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
        final file = File('screenshots/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(
            FakeNoteRepository(
              items: [
                Note(
                  id: 1,
                  title: 'Belanja Buku Flutter',
                  body: 'Data contoh untuk praktikum',
                  updatedAt: DateTime(2026, 10, 18),
                  dirty: true,
                ),
                Note(
                  id: 2,
                  title: 'Tugas Pemrograman Mobile',
                  body: 'Selesaikan laporan dan pengujian',
                  updatedAt: DateTime(2026, 10, 17),
                ),
              ],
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
            home: const Scaffold(
              appBar: null,
              body: SafeArea(child: NotesPage()),
            ),
          ),
        ),
      ),
    );
    await capture('01-query-kosong-widget');
    await tester.enterText(find.byType(TextField), '  BELANJA  ');
    await capture('02-query-cocok-widget');
    await tester.enterText(find.byType(TextField), 'zzz-tak-ada');
    await capture('03-query-tidak-cocok-widget');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Roboto'),
            home: const ChatPage(),
          ),
        ),
      ),
    );
    await capture('04-chat-belum-diatur-widget');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Roboto'),
            home: const BetaPage(),
          ),
        ),
      ),
    );
    await capture('05-monitoring-lokal-widget');
  }, skip: Platform.environment['CAPTURE_EVIDENCE'] != '1');
}
