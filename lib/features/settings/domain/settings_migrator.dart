import 'dart:developer' as developer;

import 'settings_keys.dart';

/// One migration step that takes a raw map from one schema version to the next.
typedef SettingsMigrationStep = Map<String, Object?> Function(
  Map<String, Object?> raw,
);

/// Applies schema migration steps to raw Settings maps.
class SettingsMigrator {
  /// Creates a migrator with optional [steps] keyed by their "from" version.
  SettingsMigrator({
    Map<int, SettingsMigrationStep>? steps,
    this.currentVersion = SettingsKeys.currentSchemaVersion,
  }) : _steps = steps ?? const {};

  /// Version this migrator brings maps to.
  final int currentVersion;

  final Map<int, SettingsMigrationStep> _steps;

  /// Migrates [raw] from [storedVersion] to [currentVersion].
  ///
  /// Fresh installs and downgrades return the map unchanged. A failing step
  /// stops the migration and leaves the map as it was before that step.
  Map<String, Object?> migrate(int storedVersion, Map<String, Object?> raw) {
    final data = Map<String, Object?>.from(raw);
    if (storedVersion < 1 || storedVersion >= currentVersion) {
      return data;
    }
    var version = storedVersion;
    while (version < currentVersion) {
      final step = _steps[version];
      if (step == null) {
        developer.log(
          'No migration step from schema $version.',
          name: 'piccraft.settings',
        );
        return data;
      }
      try {
        final next = step(Map.unmodifiable(data));
        data
          ..clear()
          ..addAll(next);
        version++;
      } catch (error) {
        developer.log(
          'Settings migration $version failed; using defaults for its keys.',
          name: 'piccraft.settings',
          error: error,
        );
        return data;
      }
    }
    data[SettingsKeys.schemaVersion] = currentVersion;
    return data;
  }
}
