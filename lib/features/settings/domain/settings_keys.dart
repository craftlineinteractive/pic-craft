/// Storage keys and schema version of the Settings feature.
abstract final class SettingsKeys {
  /// Prefix of every Settings storage key.
  static const String prefix = 'piccraft.settings.';

  /// Stored schema version.
  static const String schemaVersion = '${prefix}schema_version';

  /// Theme mode key.
  static const String themeMode = '${prefix}theme_mode';

  /// Language code key.
  static const String languageCode = '${prefix}language_code';

  /// Default image quality key.
  static const String defaultQuality = '${prefix}default_quality';

  /// Default export format key.
  static const String defaultExportFormat = '${prefix}default_export_format';

  /// Preserve metadata key.
  static const String preserveMetadata = '${prefix}preserve_metadata';

  /// Remove GPS key.
  static const String removeGps = '${prefix}remove_gps';

  /// Confirm overwrite key.
  static const String confirmOverwrite = '${prefix}confirm_overwrite';

  /// Haptics key.
  static const String hapticsEnabled = '${prefix}haptics_enabled';

  /// Keep screen awake key.
  static const String keepScreenAwake = '${prefix}keep_screen_awake';

  /// Schema version written by this app version.
  static const int currentSchemaVersion = 1;
}
