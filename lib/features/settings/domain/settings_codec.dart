import 'dart:developer' as developer;

import 'settings_keys.dart';
import 'settings_values.dart';

/// Converts Settings values to and from validated storage maps.
abstract final class SettingsCodec {
  static const Map<SettingsThemeMode, String> _themeValues = {
    SettingsThemeMode.system: 'system',
    SettingsThemeMode.light: 'light',
    SettingsThemeMode.dark: 'dark',
  };

  static const Map<ExportFormat, String> _formatValues = {
    ExportFormat.original: 'original',
    ExportFormat.jpg: 'jpg',
    ExportFormat.png: 'png',
    ExportFormat.webp: 'webp',
  };

  static final Set<String> _loggedKeys = {};

  /// Decodes [raw] and falls back to the default for each bad key.
  static SettingsValues decode(Map<String, Object?> raw) {
    return SettingsValues(
      quality: _quality(raw),
      exportFormat: _format(raw),
      preserveMetadata: _bool(raw, SettingsKeys.preserveMetadata, true),
      removeGps: _bool(raw, SettingsKeys.removeGps, false),
      confirmOverwrite: _bool(raw, SettingsKeys.confirmOverwrite, true),
      haptics: _bool(raw, SettingsKeys.hapticsEnabled, true),
      keepScreenAwake: _bool(raw, SettingsKeys.keepScreenAwake, true),
      languageCode: _language(raw),
      themeMode: _themeMode(raw),
    );
  }

  /// Encodes [values] into the full settings map without schema_version.
  static Map<String, Object?> encode(SettingsValues values) {
    return <String, Object?>{
      SettingsKeys.themeMode: _themeValues[values.themeMode]!,
      SettingsKeys.languageCode: values.languageCode,
      SettingsKeys.defaultQuality: values.quality,
      SettingsKeys.defaultExportFormat: _formatValues[values.exportFormat]!,
      SettingsKeys.preserveMetadata: values.preserveMetadata,
      SettingsKeys.removeGps: values.removeGps,
      SettingsKeys.confirmOverwrite: values.confirmOverwrite,
      SettingsKeys.hapticsEnabled: values.haptics,
      SettingsKeys.keepScreenAwake: values.keepScreenAwake,
    };
  }

  /// Returns only the keys whose encoded value differs between two snapshots.
  static Map<String, Object?> changedKeys(
    SettingsValues oldValues,
    SettingsValues newValues,
  ) {
    final before = encode(oldValues);
    final after = encode(newValues);
    final keys = after.keys.toList()..sort();
    final diff = <String, Object?>{};
    for (final key in keys) {
      if (before[key] != after[key]) {
        diff[key] = after[key];
      }
    }
    return diff;
  }

  /// Clamps a quality value and snaps it to the nearest step.
  static int normalizeQuality(int value) {
    final clamped = value.clamp(
      SettingsValues.minQuality,
      SettingsValues.maxQuality,
    );
    final snapped =
        (clamped / SettingsValues.qualityStep).round() *
        SettingsValues.qualityStep;
    return snapped.clamp(SettingsValues.minQuality, SettingsValues.maxQuality);
  }

  static void _logInvalid(String key) {
    if (_loggedKeys.add(key)) {
      developer.log(
        'Invalid stored value for $key; using default.',
        name: 'piccraft.settings',
      );
    }
  }

  static int _quality(Map<String, Object?> raw) {
    final key = SettingsKeys.defaultQuality;
    if (!raw.containsKey(key)) {
      return SettingsValues.defaultQuality;
    }
    final value = raw[key];
    if (value is int) {
      return normalizeQuality(value);
    }
    _logInvalid(key);
    return SettingsValues.defaultQuality;
  }

  static SettingsThemeMode _themeMode(Map<String, Object?> raw) {
    final key = SettingsKeys.themeMode;
    if (!raw.containsKey(key)) {
      return SettingsThemeMode.system;
    }
    final value = raw[key];
    if (value is String) {
      for (final entry in _themeValues.entries) {
        if (entry.value == value) {
          return entry.key;
        }
      }
    }
    _logInvalid(key);
    return SettingsThemeMode.system;
  }

  static ExportFormat _format(Map<String, Object?> raw) {
    final key = SettingsKeys.defaultExportFormat;
    if (!raw.containsKey(key)) {
      return ExportFormat.original;
    }
    final value = raw[key];
    if (value is String) {
      for (final entry in _formatValues.entries) {
        if (entry.value == value) {
          return entry.key;
        }
      }
    }
    _logInvalid(key);
    return ExportFormat.original;
  }

  static String _language(Map<String, Object?> raw) {
    final key = SettingsKeys.languageCode;
    if (!raw.containsKey(key)) {
      return SettingsValues.defaultLanguageCode;
    }
    final value = raw[key];
    if (value == SettingsValues.defaultLanguageCode) {
      return SettingsValues.defaultLanguageCode;
    }
    _logInvalid(key);
    return SettingsValues.defaultLanguageCode;
  }

  static bool _bool(Map<String, Object?> raw, String key, bool fallback) {
    if (!raw.containsKey(key)) {
      return fallback;
    }
    final value = raw[key];
    if (value is bool) {
      return value;
    }
    _logInvalid(key);
    return fallback;
  }
}
