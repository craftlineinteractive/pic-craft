import '../../../core/ui/material_export.dart';
import '../../../core/utils/file_size_label.dart';
import 'export_draft.dart';
import 'export_format.dart';

/// One export attempt with a fixed format and file name.
@immutable
class ExportJob {
  /// Creates a job.
  const ExportJob({
    required this.id,
    required this.draft,
    required this.format,
    required this.fileName,
    required this.estimatedBytes,
  });

  /// Unique id, also used to guard the History entry.
  final String id;

  /// Draft this job came from.
  final ExportDraft draft;

  /// Chosen output format.
  final ExportFormat format;

  /// File name without extension.
  final String fileName;

  /// MOCK size estimate in bytes.
  final int estimatedBytes;

  /// Name with the extension, for example `mountain_landscape.jpg`.
  String get fullFileName => '$fileName.${format.extension}';

  /// "4000 × 3000 px".
  String get dimensionsLabel =>
      '${draft.edits.width} × ${draft.edits.height} px';

  /// "JPG · 4000 × 3000 px · 4.8 MB".
  String get infoLabel =>
      '${format.label} · $dimensionsLabel · $sizeLabel';

  /// "JPG · 4000 × 3000 px".
  String get formatAndSize =>
      '${format.label} · $dimensionsLabel';

  /// MOCK size label with decimal units.
  String get sizeLabel => FileSizeLabel.formatDecimal(estimatedBytes);
}
