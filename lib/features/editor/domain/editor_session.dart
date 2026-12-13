import '../../../core/ui/material_export.dart';
import '../../history/data/mock/history_mock_data.dart';

/// The image an editing session works on. Metadata is MOCK in this phase.
@immutable
class EditorSession {
  /// Creates a session.
  const EditorSession({
    required this.fileName,
    required this.assetPath,
    required this.originalWidth,
    required this.originalHeight,
    required this.formatLabel,
  });

  /// Resolves [fileName] through the history mock data and falls back to the
  /// first mock entry.
  factory EditorSession.fromFileName(String? fileName) {
    final entries = historyMockEntries();
    final match = entries.where(
      (entry) => entry.fileName == fileName,
    );
    final entry = match.isEmpty ? entries.first : match.first;
    return EditorSession(
      fileName: entry.fileName,
      assetPath: entry.thumbnailAsset,
      originalWidth: 4000,
      originalHeight: 3000,
      formatLabel: formatLabelFor(entry.fileName),
    );
  }

  /// File name with extension.
  final String fileName;

  /// Asset shown on the canvas.
  final String assetPath;

  /// Source width in pixels.
  final int originalWidth;

  /// Source height in pixels.
  final int originalHeight;

  /// Short format label: JPG, PNG or WEBP.
  final String formatLabel;

  /// "4000 × 3000 · JPG" style caption for [width] and [height].
  String infoLabel(int width, int height) => '$width × $height · $formatLabel';

  /// Format label for [fileName]; unknown extensions become JPG.
  static String formatLabelFor(String fileName) {
    final dot = fileName.lastIndexOf('.');
    final extension = dot == -1
        ? ''
        : fileName.substring(dot + 1).toUpperCase();
    return switch (extension) {
      'PNG' => 'PNG',
      'WEBP' => 'WEBP',
      _ => 'JPG',
    };
  }
}
