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

/// Values of the Settings screen. They only live in memory in the UI phase.
class SettingsValues {
  /// Creates the settings values.
  const SettingsValues({
    this.quality = 90,
    this.exportFormat = ExportFormat.original,
    this.preserveMetadata = true,
    this.removeGps = false,
    this.confirmOverwrite = true,
    this.haptics = true,
    this.keepScreenAwake = true,
    this.language = AppStrings.english,
  });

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

  /// Interface language.
  final String language;

  /// Returns a copy with the given fields replaced.
  SettingsValues copyWith({
    int? quality,
    ExportFormat? exportFormat,
    bool? preserveMetadata,
    bool? removeGps,
    bool? confirmOverwrite,
    bool? haptics,
    bool? keepScreenAwake,
    String? language,
  }) {
    return SettingsValues(
      quality: quality ?? this.quality,
      exportFormat: exportFormat ?? this.exportFormat,
      preserveMetadata: preserveMetadata ?? this.preserveMetadata,
      removeGps: removeGps ?? this.removeGps,
      confirmOverwrite: confirmOverwrite ?? this.confirmOverwrite,
      haptics: haptics ?? this.haptics,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      language: language ?? this.language,
    );
  }
}
