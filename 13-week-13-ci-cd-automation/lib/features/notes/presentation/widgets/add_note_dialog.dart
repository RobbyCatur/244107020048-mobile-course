import 'package:flutter/material.dart';

class AddNoteResult {
  const AddNoteResult({required this.title, required this.body});

  final String title;
  final String body;
}

Future<AddNoteResult?> showAddNoteDialog(BuildContext context) async {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Catatan baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'Judul'),
          ),
          TextField(
            controller: bodyController,
            decoration: const InputDecoration(labelText: 'Isi'),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (saved != true) return null;
  return AddNoteResult(title: titleController.text, body: bodyController.text);
}
