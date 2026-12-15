import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/settings_codec.dart';
import '../domain/settings_keys.dart';
import '../domain/settings_migrator.dart';
import '../domain/settings_values.dart';
import 'settings_repository.dart';
import 'settings_write_queue.dart';

/// Typed key-value storage used by the SharedPreferences repository.
abstract interface class SettingsStore {
  /// Reads every stored preference.
  Future<Map<String, Object?>> readAll();

  /// Writes [values] key by key. Keys that are absent stay untouched.
  Future<void> write(Map<String, Object?> values);
}

/// Store backed by the package's SharedPreferencesAsync API.
class SharedPreferencesSettingsStore implements SettingsStore {
  /// Creates a store around [preferences].
  SharedPreferencesSettingsStore(this.preferences);

  /// Underlying package API.
  final SharedPreferencesAsync preferences;

  @override
  Future<Map<String, Object?>> readAll() => preferences.getAll();

  @override
  Future<void> write(Map<String, Object?> values) async {
    final keys = values.keys.toList()..sort();
    for (final key in keys) {
      final value = values[key];
      if (value is bool) {
        await preferences.setBool(key, value);
      } else if (value is int) {
        await preferences.setInt(key, value);
      } else if (value is double) {
        await preferences.setDouble(key, value);
      } else if (value is String) {
        await preferences.setString(key, value);
      } else if (value is List<String>) {
        await preferences.setStringList(key, value);
      } else {
        developer.log(
          'Skipping unsupported type for $key.',
          name: 'piccraft.settings',
        );
      }
    }
  }
}

/// Persistent Settings repository on SharedPreferencesAsync.
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository._(
    this._store,
    this._values,
    this._schemaStored,
  ) {
    _queue = SettingsWriteQueue(
      initialPersisted: SettingsCodec.encode(_values),
      write: _persistChanges,
    );
  }

  final SettingsStore _store;
  late final SettingsWriteQueue _queue;
  // ignore: unused_element
  SettingsValues _values;
  bool _schemaStored;

  /// Opens the store, runs pending migrations and decodes the values.
  static Future<SharedPrefsSettingsRepository> open({
    SettingsStore? store,
    SettingsMigrator? migrator,
  }) async {
    final backing =
        store ?? SharedPreferencesSettingsStore(SharedPreferencesAsync());
    final activeMigrator = migrator ?? SettingsMigrator();
    var raw = await backing.readAll();
    final version = raw[SettingsKeys.schemaVersion];
    if (version is int &&
        version >= 1 &&
        version < activeMigrator.currentVersion) {
      final migrated = activeMigrator.migrate(version, raw);
      final changes = <String, Object?>{};
      for (final key in migrated.keys) {
        if (!raw.containsKey(key) || raw[key] != migrated[key]) {
          changes[key] = migrated[key];
        }
      }
      if (changes.isNotEmpty) {
        final ordered = <String, Object?>{
          for (final key in changes.keys.toList()..sort()) key: changes[key],
        };
        try {
          await backing.write(ordered);
          raw = {...raw, ...ordered};
        } catch (error) {
          developer.log(
            'Settings migration write failed.',
            name: 'piccraft.settings',
            error: error,
          );
        }
      }
    }
    final storedVersion = raw[SettingsKeys.schemaVersion];
    return SharedPrefsSettingsRepository._(
      backing,
      SettingsCodec.decode(raw),
      storedVersion is int && storedVersion >= 1,
    );
  }

  @override
  SettingsValues load() => _values;

  @override
  Future<void> save(SettingsValues values) {
    _values = values;
    return _queue.save(SettingsCodec.encode(values));
  }

  @override
  Future<void> flush() => _queue.flush();

  Future<void> _persistChanges(Map<String, Object?> diff) async {
    final changes = <String, Object?>{};
    if (!_schemaStored) {
      changes[SettingsKeys.schemaVersion] = SettingsKeys.currentSchemaVersion;
    }
    changes.addAll(diff);
    final ordered = <String, Object?>{
      for (final key in changes.keys.toList()..sort()) key: changes[key],
    };
    await _store.write(ordered);
    if (!_schemaStored) {
      _schemaStored = true;
    }
  }
}
