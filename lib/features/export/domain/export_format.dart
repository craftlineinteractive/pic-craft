import '../../settings/domain/settings_values.dart' as settings;

/// Output formats offered by the export flow. HEIC stays hidden.
enum ExportFormat {
  /// JPEG.
  jpg,

  /// PNG.
  png,

  /// WebP.
  webp;

  /// Tab label.
  String get label => switch (this) {
    ExportFormat.jpg => 'JPG',
    ExportFormat.png => 'PNG',
    ExportFormat.webp => 'WebP',
  };

  /// File extension without the dot.
  String get extension => switch (this) {
    ExportFormat.jpg => 'jpg',
    ExportFormat.png => 'png',
    ExportFormat.webp => 'webp',
  };

  /// MOCK bytes per pixel used by the size estimate.
  double get bytesPerPixel => switch (this) {
    ExportFormat.jpg => 0.40,
    ExportFormat.png => 1.20,
    ExportFormat.webp => 0.25,
  };

  /// True when the quality setting changes the estimate.
  bool get usesQuality => this != ExportFormat.png;

  /// Format of [fileName], with JPG for an unknown extension.
  static ExportFormat fromFileName(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot == -1
        ? ''
        : fileName.substring(dot + 1).toLowerCase();
    return switch (extension) {
      'png' => ExportFormat.png,
      'webp' => ExportFormat.webp,
      _ => ExportFormat.jpg,
    };
  }

  /// Format for the first open of the screen: the Settings default, or the
  /// source format when the setting is "Original".
  static ExportFormat fromSettings(
    settings.ExportFormat value,
    String fileName,
  ) {
    return switch (value) {
      settings.ExportFormat.jpg => ExportFormat.jpg,
      settings.ExportFormat.png => ExportFormat.png,
      settings.ExportFormat.webp => ExportFormat.webp,
      settings.ExportFormat.original => fromFileName(fileName),
    };
  }
}
