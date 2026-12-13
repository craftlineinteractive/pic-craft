import '../../history/domain/history_entry.dart';
import 'export_format.dart';
import 'export_job.dart';

/// Turns a finished export into one History row.
abstract final class ExportHistoryMapper {
  /// History entry for [job].
  ///
  /// The action is Edited when the editor changed something, Converted when
  /// only the format differs from the source, and Exported otherwise.
  static HistoryEntry toEntry(ExportJob job) {
    final sourceFormat = ExportFormat.fromFileName(job.draft.session.fileName);
    final changed = job.draft.hasChanges;
    final action = changed
        ? HistoryAction.edited
        : (job.format != sourceFormat
              ? HistoryAction.converted
              : HistoryAction.exported);
    return HistoryEntry(
      id: 'export_${job.id}',
      fileName: job.fullFileName,
      format: _historyFormat(job.format),
      action: action,
      categories: changed
          ? const {HistoryCategory.exported, HistoryCategory.edited}
          : const {HistoryCategory.exported},
      timestamp: DateTime.now(),
      sizeBytes: job.estimatedBytes,
      thumbnailAsset: job.draft.session.assetPath,
    );
  }

  static HistoryFormat _historyFormat(ExportFormat format) {
    return switch (format) {
      ExportFormat.jpg => HistoryFormat.jpg,
      ExportFormat.png => HistoryFormat.png,
      ExportFormat.webp => HistoryFormat.webp,
    };
  }
}
