import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_providers.dart';

Future<void> showKeyDialog(BuildContext context, WidgetRef ref) async {
  try {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => const _KeyDialog(),
    );
    if (value == null || !context.mounted) return;
    final repo = ref.read(chatRepositoryProvider);
    if (value.trim().isEmpty) {
      await repo.clearApiKey();
    } else {
      await repo.saveApiKey(value);
    }
    ref.read(askAiProvider).clearCache();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan kunci diperbarui.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kunci belum dapat disimpan. Coba lagi.')),
      );
    }
  }
}

class _KeyDialog extends StatefulWidget {
  const _KeyDialog();
  @override
  State<_KeyDialog> createState() => _KeyDialogState();
}

class _KeyDialogState extends State<_KeyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Kunci AI untuk pengujian lokal'),
    content: TextField(
      controller: _controller,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      decoration: const InputDecoration(labelText: 'API key'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, ''),
        child: const Text('Hapus kunci'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Simpan'),
      ),
    ],
  );
}
