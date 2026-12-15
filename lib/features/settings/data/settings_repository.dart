import '../domain/settings_values.dart';

/// Storage boundary of the Settings feature.
abstract interface class SettingsRepository {
  /// Returns the loaded values. Synchronous after the repository is opened.
  SettingsValues load();

  /// Queues [values] for persistence. Never throws into the UI.
  Future<void> save(SettingsValues values);

  /// Finishes pending writes. Never throws into the UI.
  Future<void> flush();
}
