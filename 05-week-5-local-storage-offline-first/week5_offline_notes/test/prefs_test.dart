import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week5_offline_notes/data/prefs.dart';

void main() {
  test('dark mode tersimpan dan terbaca kembali', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrefsRepository();
    expect(await repo.getDarkMode(), isFalse);
    await repo.setDarkMode(true);
    expect(await repo.getDarkMode(), isTrue);
  });

  test('last opened tercatat sebagai ISO-8601', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = PrefsRepository();
    expect(await repo.getLastOpened(), isNull);
    await repo.markOpenedNow();
    final iso = await repo.getLastOpened();
    expect(iso, isNotNull);
    expect(DateTime.parse(iso!), isA<DateTime>());
  });
}
