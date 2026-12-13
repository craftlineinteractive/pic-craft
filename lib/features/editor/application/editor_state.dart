import '../../../core/ui/material_export.dart';
import '../domain/editor_edits.dart';
import '../domain/editor_session.dart';
import '../domain/editor_sub_tool.dart';
import '../domain/editor_tool.dart';
import 'resize_math.dart';

/// State of one editing session.
@immutable
class EditorState {
  /// Creates the state.
  const EditorState({
    required this.session,
    required this.initialEdits,
    required this.activeTool,
    required this.activeSubTool,
    required this.edits,
    this.undoStack = const [],
    this.redoStack = const [],
    this.notifiedSubTools = const {},
    this.viewResetTick = 0,
  });

  /// Image of the session.
  final EditorSession session;

  /// Snapshot the session started from, used by [hasChanges].
  final EditorEdits initialEdits;

  /// Active primary tool.
  final EditorTool activeTool;

  /// Active sub-tool of [activeTool].
  final SubTool activeSubTool;

  /// Current edits.
  final EditorEdits edits;

  /// Oldest first, at most 50 entries.
  final List<EditorEdits> undoStack;

  /// Next state to redo.
  final List<EditorEdits> redoStack;

  /// Sub-tools that already showed their one-time hint.
  final Set<String> notifiedSubTools;

  /// Incremented by Fit, so the canvas can reset zoom and pan.
  final int viewResetTick;

  /// True when there is an edit to undo.
  bool get canUndo => undoStack.isNotEmpty;

  /// True when there is an edit to redo.
  bool get canRedo => redoStack.isNotEmpty;

  /// True when the edits differ from the starting snapshot.
  bool get hasChanges => edits != initialEdits;

  /// Panel opened by the active sub-tool.
  SubToolPanel get activePanel => activeSubTool.panel;

  /// Source width after rotation.
  int get orientedOriginalWidth => ResizeMath.orientedWidth(
    session.originalWidth,
    session.originalHeight,
    edits.quarterTurns,
  );

  /// Source height after rotation.
  int get orientedOriginalHeight => ResizeMath.orientedHeight(
    session.originalWidth,
    session.originalHeight,
    edits.quarterTurns,
  );

  /// Percentage of the oriented source width, derived and never stored.
  double get percentage =>
      ResizeMath.percentForWidth(edits.width, orientedOriginalWidth);

  /// Returns a copy with the given fields replaced.
  EditorState copyWith({
    EditorSession? session,
    EditorEdits? initialEdits,
    EditorTool? activeTool,
    SubTool? activeSubTool,
    EditorEdits? edits,
    List<EditorEdits>? undoStack,
    List<EditorEdits>? redoStack,
    Set<String>? notifiedSubTools,
    int? viewResetTick,
  }) {
    return EditorState(
      session: session ?? this.session,
      initialEdits: initialEdits ?? this.initialEdits,
      activeTool: activeTool ?? this.activeTool,
      activeSubTool: activeSubTool ?? this.activeSubTool,
      edits: edits ?? this.edits,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      notifiedSubTools: notifiedSubTools ?? this.notifiedSubTools,
      viewResetTick: viewResetTick ?? this.viewResetTick,
    );
  }
}
