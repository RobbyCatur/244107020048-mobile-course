import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/monitoring/monitoring_provider.dart';

class BetaPage extends ConsumerStatefulWidget {
  const BetaPage({super.key});
  @override
  ConsumerState<BetaPage> createState() => _BetaPageState();
}

class _BetaPageState extends ConsumerState<BetaPage> {
  String _result = 'Belum ada uji pada sesi ini.';

  Future<void> _test(bool error) async {
    try {
      final monitoring = ref.read(monitoringProvider);
      if (error) {
        await monitoring.recordTestError();
      } else {
        await monitoring.feedbackSent();
      }
      if (mounted) {
        setState(
          () => _result = error
              ? 'Error nonfatal uji dicatat. Mode: ${monitoring.mode}.'
              : 'Event beta_feedback_sent dicatat. Mode: ${monitoring.mode}.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _result = 'Pencatatan belum berhasil. Coba lagi.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pemeriksaan Beta')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Mode monitoring: ${ref.watch(monitoringProvider).mode}'),
        const SizedBox(height: 16),
        const Text(
          'Gunakan data uji. Isi catatan dan pertanyaan tidak disertakan dalam event beta ini.',
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => _test(false),
          child: const Text('Uji event beta'),
        ),
        OutlinedButton(
          onPressed: () => _test(true),
          child: const Text('Uji error nonfatal'),
        ),
        const SizedBox(height: 16),
        Text(_result),
      ],
    ),
  );
}
