import '../../../../core/failures.dart';

abstract class PreferencesRepository {
  Future<({bool enabled, Failure? failure})> getDarkMode();

  Future<({Failure? failure})> setDarkMode(bool value);

  Future<({DateTime? openedAt, Failure? failure})> getLastOpened();

  Future<({Failure? failure})> markOpenedNow();
}
