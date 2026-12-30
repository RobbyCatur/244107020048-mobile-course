import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/monitoring/firebase_monitoring.dart';
import 'app/monitoring/monitoring_provider.dart';
import 'features/settings/presentation/providers/settings_providers.dart';
import 'routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final monitoring = await FirebaseMonitoring.initialize();
  final container = ProviderContainer(
    overrides: [monitoringProvider.overrideWithValue(monitoring)],
  );
  await container.read(preferencesRepositoryProvider).markOpenedNow();
  runApp(
    UncontrolledProviderScope(container: container, child: const NotesApp()),
  );
}

class NotesApp extends ConsumerWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(darkModeProvider).value ?? false;
    return MaterialApp(
      title: 'Week15 Secure Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: AppRoutes.home,
      routes: appRoutes,
    );
  }
}
