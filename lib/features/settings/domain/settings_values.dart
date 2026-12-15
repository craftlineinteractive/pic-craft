import '../../../core/constants/app_strings.dart';

/// Default export formats.
enum ExportFormat {
  /// Keep the source format.
  original,

  /// JPEG.
  jpg,

  /// PNG.
  png,

  /// WebP.
  webp;

  /// Label shown in the UI.
  String get label => switch (this) {
    ExportFormat.original => AppStrings.formatOriginal,
    ExportFormat.jpg => AppStrings.formatJpg,
    ExportFormat.png => AppStrings.formatPng,
    ExportFormat.webp => AppStrings.formatWebp,
  };
}

/// Theme choices stored in Settings.
enum SettingsThemeMode {
  /// Follow the device theme.
  system,

  /// Always light.
  light,

  /// Always dark.
  dark,
}

/// Values of the Settings screen.
class SettingsValues {
  /// Creates the settings values.
  const SettingsValues({
    this.quality = defaultQuality,
    this.exportFormat = ExportFormat.original,
    this.preserveMetadata = true,
    this.removeGps = false,
    this.confirmOverwrite = true,
    this.haptics = true,
    this.keepScreenAwake = true,
    this.languageCode = defaultLanguageCode,
    this.themeMode = SettingsThemeMode.system,
  });

  /// Lowest allowed image quality.
  static const int minQuality = 50;

  /// Highest allowed image quality.
  static const int maxQuality = 100;

  /// Image quality step.
  static const int qualityStep = 5;

  /// Default image quality.
  static const int defaultQuality = 90;

  /// Only language code supported for now.
  static const String defaultLanguageCode = 'en';

  /// Default image quality, 50 to 100.
  final int quality;

  /// Default export format.
  final ExportFormat exportFormat;

  /// Keep EXIF data on export.
  final bool preserveMetadata;

  /// Strip location data on export.
  final bool removeGps;

  /// Ask before overwriting a file.
  final bool confirmOverwrite;

  /// Vibration for interactions.
  final bool haptics;

  /// Keep the screen on while processing.
  final bool keepScreenAwake;

  /// Language code, for example `en`.
  final String languageCode;

  /// App theme choice.
  final SettingsThemeMode themeMode;

  /// Label shown in the UI for [languageCode].
  String get language =>
      languageCode == defaultLanguageCode ? AppStrings.english : languageCode;

  /// Returns a copy with the given fields replaced.
  SettingsValues copyWith({
    int? quality,
    ExportFormat? exportFormat,
    bool? preserveMetadata,
    bool? removeGps,
    bool? confirmOverwrite,
    bool? haptics,
    bool? keepScreenAwake,
    String? languageCode,
    SettingsThemeMode? themeMode,
  }) {
    return SettingsValues(
      quality: quality ?? this.quality,
      exportFormat: exportFormat ?? this.exportFormat,
      preserveMetadata: preserveMetadata ?? this.preserveMetadata,
      removeGps: removeGps ?? this.removeGps,
      confirmOverwrite: confirmOverwrite ?? this.confirmOverwrite,
      haptics: haptics ?? this.haptics,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SettingsValues &&
        other.quality == quality &&
        other.exportFormat == exportFormat &&
        other.preserveMetadata == preserveMetadata &&
        other.removeGps == removeGps &&
        other.confirmOverwrite == confirmOverwrite &&
        other.haptics == haptics &&
        other.keepScreenAwake == keepScreenAwake &&
        other.languageCode == languageCode &&
        other.themeMode == themeMode;
  }

  @override
  int get hashCode => Object.hash(
    quality,
    exportFormat,
    preserveMetadata,
    removeGps,
    confirmOverwrite,
    haptics,
    keepScreenAwake,
    languageCode,
    themeMode,
  );
}
