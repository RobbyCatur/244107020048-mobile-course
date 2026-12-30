import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../data/repositories/preferences_repository_impl.dart';
import '../../domain/repositories/preferences_repository.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepositoryImpl(),
);

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final result = await ref.watch(preferencesRepositoryProvider).getDarkMode();
    if (result.failure != null) throw AppException(result.failure!);
    return result.enabled;
  }

  Future<Failure?> toggle() async {
    final next = !(state.value ?? false);
    state = const AsyncLoading();
    final result = await ref
        .read(preferencesRepositoryProvider)
        .setDarkMode(next);
    if (result.failure != null) {
      state = AsyncError(result.failure!, StackTrace.current);
      return result.failure;
    }
    state = AsyncData(next);
    return null;
  }
}

final darkModeProvider = AsyncNotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

final lastOpenedProvider = FutureProvider<DateTime?>((ref) async {
  final result = await ref.watch(preferencesRepositoryProvider).getLastOpened();
  if (result.failure != null) throw AppException(result.failure!);
  return result.openedAt;
});
