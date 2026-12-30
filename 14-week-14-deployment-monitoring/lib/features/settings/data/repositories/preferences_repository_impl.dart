import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/failures.dart';
import '../../domain/repositories/preferences_repository.dart';

class PreferencesRepositoryImpl implements PreferencesRepository {
  PreferencesRepositoryImpl({Future<SharedPreferences> Function()? getPrefs})
    : _getPrefs = getPrefs ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _getPrefs;

  static const _darkModeKey = 'dark_mode';
  static const _lastOpenedKey = 'last_opened_at';

  @override
  Future<({bool enabled, Failure? failure})> getDarkMode() async {
    try {
      final prefs = await _getPrefs();
      return (enabled: prefs.getBool(_darkModeKey) ?? false, failure: null);
    } catch (e) {
      return (
        enabled: false,
        failure: LocalFailure('Gagal membaca preferensi: $e'),
      );
    }
  }

  @override
  Future<({Failure? failure})> setDarkMode(bool value) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setBool(_darkModeKey, value);
      return (failure: null);
    } catch (e) {
      return (failure: LocalFailure('Gagal menyimpan preferensi: $e'));
    }
  }

  @override
  Future<({DateTime? openedAt, Failure? failure})> getLastOpened() async {
    try {
      final prefs = await _getPrefs();
      final iso = prefs.getString(_lastOpenedKey);
      return (openedAt: DateTime.tryParse(iso ?? ''), failure: null);
    } catch (e) {
      return (
        openedAt: null,
        failure: LocalFailure('Gagal membaca waktu aplikasi: $e'),
      );
    }
  }

  @override
  Future<({Failure? failure})> markOpenedNow() async {
    try {
      final prefs = await _getPrefs();
      await prefs.setString(_lastOpenedKey, DateTime.now().toIso8601String());
      return (failure: null);
    } catch (e) {
      return (failure: LocalFailure('Gagal mencatat waktu aplikasi: $e'));
    }
  }
}
