import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/material_export.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/export_draft.dart';
import '../domain/export_format.dart';
import '../domain/export_job.dart';
import '../domain/export_size_estimator.dart';

/// State of the export flow. Kept alive across the three screens.
@immutable
class ExportFlowState {
  /// Creates the state.
  const ExportFlowState({
    this.draft,
    this.format = ExportFormat.jpg,
    this.fileName = '',
    this.job,
    this.completedJobIds = const {},
  });

  /// Handed over by the editor. Null means the flow is not open.
  final ExportDraft? draft;

  /// Chosen format.
  final ExportFormat format;

  /// File name without extension.
  final String fileName;

  /// Job started by the Export Image screen.
  final ExportJob? job;

  /// Jobs that already added a History entry.
  final Set<String> completedJobIds;

  /// True when the flow can be shown.
  bool get hasDraft => draft != null;

  /// Returns a copy with the given fields replaced.
  ExportFlowState copyWith({
    ExportDraft? draft,
    ExportFormat? format,
    String? fileName,
    ExportJob? job,
    Set<String>? completedJobIds,
  }) {
    return ExportFlowState(
      draft: draft ?? this.draft,
      format: format ?? this.format,
      fileName: fileName ?? this.fileName,
      job: job ?? this.job,
      completedJobIds: completedJobIds ?? this.completedJobIds,
    );
  }
}

/// Keeps the export form between the editor and the three export screens.
class ExportFlowController extends Notifier<ExportFlowState> {
  @override
  ExportFlowState build() => const ExportFlowState();

  /// Opens the flow for [draft] with the default format and file name.
  void begin(ExportDraft draft) {
    final settings = ref.read(settingsControllerProvider);
    final format = ExportFormat.fromSettings(
      settings.exportFormat,
      draft.session.fileName,
    );
    state = ExportFlowState(
      draft: draft,
      format: format,
      fileName: baseName(draft.session.fileName),
      completedJobIds: state.completedJobIds,
    );
  }

  /// Sets the format.
  void setFormat(ExportFormat format) =>
      state = state.copyWith(format: format);

  /// Sets the file name, without extension.
  void setFileName(String fileName) =>
      state = state.copyWith(fileName: fileName);

  /// Starts a job for the current form and stores it.
  ExportJob? startJob() {
    final draft = state.draft;
    if (draft == null) {
      return null;
    }
    final quality = ref.read(settingsControllerProvider).quality;
    final job = ExportJob(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      draft: draft,
      format: state.format,
      fileName: state.fileName.trim(),
      estimatedBytes: ExportSizeEstimator.estimateBytes(
        width: draft.edits.width,
        height: draft.edits.height,
        format: state.format,
        quality: quality,
      ),
    );
    state = state.copyWith(job: job);
    return job;
  }

  /// Marks [jobId] as completed. Returns false when it was already marked.
  bool markCompleted(String jobId) {
    if (state.completedJobIds.contains(jobId)) {
      return false;
    }
    state = state.copyWith(
      completedJobIds: {...state.completedJobIds, jobId},
    );
    return true;
  }

  /// Clears the flow after Done. The completed ids stay, so no entry repeats.
  void reset() {
    state = ExportFlowState(completedJobIds: state.completedJobIds);
  }

  /// `mountain_landscape.jpg` becomes `mountain_landscape`.
  static String baseName(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot <= 0) {
      return fileName;
    }
    return fileName.substring(0, dot);
  }
}

/// The export flow state, kept alive between the three screens.
final exportFlowControllerProvider =
    NotifierProvider<ExportFlowController, ExportFlowState>(
      ExportFlowController.new,
    );
