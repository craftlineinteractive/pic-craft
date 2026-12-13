import '../../../core/constants/app_strings.dart';

/// File format of a history entry.
enum HistoryFormat {
  /// JPEG image.
  jpg,

  /// PNG image.
  png,

  /// WebP image.
  webp;

  /// Short label such as "JPG".
  String get label => switch (this) {
    HistoryFormat.jpg => AppStrings.formatJpg,
    HistoryFormat.png => AppStrings.formatPng,
    HistoryFormat.webp => AppStrings.formatWebp,
  };
}

/// Action that created a history entry.
enum HistoryAction {
  /// Compressed image.
  compressed,

  /// Resized image.
  resized,

  /// Converted image.
  converted,

  /// Edited image.
  edited,

  /// Image exported without other changes.
  exported;

  /// Label such as "Compressed".
  String get label => switch (this) {
    HistoryAction.compressed => 'Compressed',
    HistoryAction.resized => 'Resized',
    HistoryAction.converted => 'Converted',
    HistoryAction.edited => 'Edited',
    HistoryAction.exported => 'Exported',
  };
}

/// Category used by the History filters.
enum HistoryCategory {
  /// Image was edited.
  edited,

  /// Image was exported.
  exported,

  /// Image is a favourite.
  favorites,
}

/// One row of the History list.
class HistoryEntry {
  /// Creates an entry.
  const HistoryEntry({
    required this.id,
    required this.fileName,
    required this.format,
    required this.action,
    required this.categories,
    required this.timestamp,
    required this.sizeBytes,
    required this.thumbnailAsset,
  });

  /// Stable identifier.
  final String id;

  /// File name with extension.
  final String fileName;

  /// File format.
  final HistoryFormat format;

  /// Action that created the entry.
  final HistoryAction action;

  /// Filter categories of the entry.
  final Set<HistoryCategory> categories;

  /// Time of the action.
  final DateTime timestamp;

  /// File size in bytes.
  final int sizeBytes;

  /// Asset path of the thumbnail.
  final String thumbnailAsset;

  /// "FORMAT · Action" line for the Home tiles.
  String get homeMeta => '${format.label} · ${action.label}';

  /// "FORMAT · size" line for the History rows.
  String get formatAndSize => '${format.label} · ${_sizeLabel(sizeBytes)}';

  static String _sizeLabel(int bytes) {
    const kilobyte = 1024;
    const megabyte = 1024 * 1024;
    if (bytes >= megabyte) {
      return '${(bytes / megabyte).toStringAsFixed(1)} MB';
    }
    if (bytes >= kilobyte) {
      return '${(bytes / kilobyte).round()} KB';
    }
    return '$bytes B';
  }
}
