import '../../../core/ui/material_export.dart';
import '../../editor/domain/editor_edits.dart';
import '../../editor/domain/editor_session.dart';

/// What the editor hands to the export flow.
@immutable
class ExportDraft {
  /// Creates a draft.
  const ExportDraft({
    required this.session,
    required this.edits,
    required this.hasChanges,
  });

  /// Source image of the job.
  final EditorSession session;

  /// Edits applied on top of the source.
  final EditorEdits edits;

  /// True when the editor made at least one change.
  final bool hasChanges;
}
