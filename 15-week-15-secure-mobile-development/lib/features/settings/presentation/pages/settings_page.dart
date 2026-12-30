import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(darkModeProvider);
    final lastOpened = ref.watch(lastOpenedProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Mode gelap'),
            subtitle: darkMode.isLoading
                ? const Text('Memuat...')
                : darkMode.hasError
                ? Text('${darkMode.error}')
                : null,
            value: darkMode.value ?? false,
            onChanged: darkMode.isLoading
                ? null
                : (_) => ref.read(darkModeProvider.notifier).toggle(),
          ),
          ListTile(
            title: const Text('Terakhir dibuka'),
            subtitle: lastOpened.when(
              loading: () => const Text('Memuat...'),
              error: (e, _) => Text('Gagal memuat: $e'),
              data: (openedAt) => Text(
                openedAt == null
                    ? 'Belum pernah dibuka'
                    : formatDateTime(openedAt),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
