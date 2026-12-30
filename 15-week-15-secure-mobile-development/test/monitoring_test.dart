import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_notes/core/monitoring.dart';
import 'package:week15_secure_notes/app/monitoring/monitoring_provider.dart';
import 'package:week15_secure_notes/shared/pages/beta_page.dart';

void main() {
  test(
    'kolektor lokal mencatat hanya event tetap tanpa payload pribadi',
    () async {
      final monitoring = LocalMonitoring();
      await monitoring.feedbackSent();
      await monitoring.recordTestError();
      expect(monitoring.events, ['beta_feedback_sent:home']);
      expect(monitoring.errors, 1);
    },
  );

  testWidgets('mode lokal terlihat dan tombol uji dapat dijalankan', (
    tester,
  ) async {
    final monitoring = LocalMonitoring();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [monitoringProvider.overrideWithValue(monitoring)],
        child: const MaterialApp(home: BetaPage()),
      ),
    );
    expect(find.textContaining('Lokal, tidak mengirim data'), findsOneWidget);
    await tester.tap(find.text('Uji event beta'));
    await tester.pumpAndSettle();
    expect(monitoring.events, hasLength(1));
    expect(
      find.textContaining('Event beta_feedback_sent dicatat.'),
      findsOneWidget,
    );
  });
}
