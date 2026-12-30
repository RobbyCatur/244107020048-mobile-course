import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week11_performance_notes/features/settings/data/repositories/preferences_repository_impl.dart';

void main() {
  test('dark mode tersimpan dan terbaca kembali', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PreferencesRepositoryImpl();
    final initial = await repo.getDarkMode();
    expect(initial.enabled, isFalse);
    expect(initial.failure, isNull);
    await repo.setDarkMode(true);
    expect((await repo.getDarkMode()).enabled, isTrue);
  });

  test('waktu terakhir dibuka diparsing ke DateTime di data layer', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PreferencesRepositoryImpl();
    expect((await repo.getLastOpened()).openedAt, isNull);
    await repo.markOpenedNow();
    final result = await repo.getLastOpened();
    expect(result.failure, isNull);
    expect(result.openedAt, isA<DateTime>());
  });

  test('kegagalan storage menghasilkan Failure, bukan exception', () async {
    final repo = PreferencesRepositoryImpl(
      getPrefs: () async => throw Exception('storage corrupt (simulasi)'),
    );
    final result = await repo.getDarkMode();
    expect(result.failure, isNotNull);
    expect(result.enabled, isFalse);
  });
}
