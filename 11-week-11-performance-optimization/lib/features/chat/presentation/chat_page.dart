import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_providers.dart';
import 'key_dialog.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});
  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _question = TextEditingController();
  bool _consent = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten Belajar'),
        actions: [
          IconButton(
            tooltip: 'Atur kunci AI',
            onPressed: () => showKeyDialog(context, ref),
            icon: const Icon(Icons.key_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tanyakan materi Flutter. Jawaban AI perlu diperiksa kembali.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _question,
            maxLength: 1000,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Pertanyaan'),
          ),
          _consentField(),
          FilledButton.icon(
            onPressed: !_consent || state.loading
                ? null
                : () => ref.read(chatProvider.notifier).send(_question.text),
            icon: const Icon(Icons.send_outlined),
            label: const Text('Kirim pertanyaan'),
          ),
          if (state.loading) const LinearProgressIndicator(),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(state.error!),
            ),
          if (state.answer.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SelectableText(state.answer),
            ),
        ],
      ),
    );
  }

  Widget _consentField() => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    value: _consent,
    onChanged: (value) => setState(() => _consent = value ?? false),
    title: const Text('Saya mengirim pertanyaan umum tanpa data pribadi.'),
    subtitle: const Text(
      'Pertanyaan dikirim ke Google saat layanan AI diaktifkan.',
    ),
  );
}
