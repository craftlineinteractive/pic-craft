import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/material_export.dart';
import '../domain/editor_edits.dart';
import '../domain/editor_session.dart';
import '../domain/editor_sub_tool.dart';
import '../domain/editor_tool.dart';
import '../domain/editor_tool_config.dart';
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

  /// Oldest first. At most [EditorController.maxHistory] entries.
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

/// In-memory editor state with undo and redo. Nothing is persisted and no
/// pixels are processed in this phase.
class EditorController extends Notifier<EditorState> {
  /// Creates a controller for [fileName]; null opens the default image.
  EditorController(this.fileName);

  /// File name passed by the route, or null.
  final String? fileName;

  /// Most undo steps kept.
  static const int maxHistory = 50;

  EditorEdits? _dragOrigin;

  @override
  EditorState build() {
    final session = EditorSession.fromFileName(fileName);
    final edits = EditorEdits.initial(session: session);
    final tool = EditorToolConfig.defaultTool;
    return EditorState(
      session: session,
      initialEdits: edits,
      activeTool: tool,
      activeSubTool: EditorToolConfig.firstOf(tool),
      edits: edits,
    );
  }

  /// Selects [tool] and its first sub-tool. Returns a hint name when that
  /// sub-tool only selects and shows a coming-soon message.
  String? selectTool(EditorTool tool) {
    final first = EditorToolConfig.firstOf(tool);
    state = state.copyWith(activeTool: tool, activeSubTool: first);
    if (first.isSelectionOnly) {
      return _announce(tool, first);
    }
    return null;
  }

  /// Selects [subTool] and runs its action, toggle or hint.
  String? selectSubTool(SubTool subTool) {
    switch (subTool.id) {
      case 'crop.rotate':
        rotate();
        state = state.copyWith(activeSubTool: subTool);
        return null;
      case 'crop.flip':
        flip();
        state = state.copyWith(activeSubTool: subTool);
        return null;
      case 'resize.lock':
        toggleAspectLock();
        state = state.copyWith(activeSubTool: subTool);
        return null;
    }
    state = state.copyWith(activeSubTool: subTool);
    if (subTool.isSelectionOnly) {
      return _announce(state.activeTool, subTool);
    }
    return null;
  }

  /// Starts a slider drag. Returns a hint name for sliders without preview.
  String? beginSliderChange() {
    _dragOrigin = state.edits;
    final subTool = state.activeSubTool;
    if (subTool.hasPreview || subTool.panel != SubToolPanel.slider) {
      return null;
    }
    return _announce(state.activeTool, subTool);
  }

  /// Updates one slider value without touching history.
  void updateSlider(String id, double value) {
    final subTool = EditorToolConfig.any(id);
    if (subTool == null) {
      return;
    }
    _dragOrigin ??= state.edits;
    final clamped = value.clamp(subTool.min, subTool.max).toDouble();
    state = state.copyWith(edits: state.edits.withValue(id, clamped));
  }

  /// Ends a slider drag and records one history entry when the value moved.
  void commitSliderChange() {
    final origin = _dragOrigin;
    _dragOrigin = null;
    if (origin == null || origin == state.edits) {
      return;
    }
    state = state.copyWith(
      undoStack: _push(state.undoStack, origin),
      redoStack: const [],
    );
  }

  /// Returns the active slider to its configured default.
  void resetActiveSubTool() {
    final subTool = state.activeSubTool;
    if (subTool.panel != SubToolPanel.slider) {
      return;
    }
    final current = state.edits.valueOf(subTool.id);
    if (current == subTool.defaultValue) {
      return;
    }
    final before = state.edits;
    state = state.copyWith(
      edits: before.withValue(subTool.id, subTool.defaultValue),
      undoStack: _push(state.undoStack, before),
      redoStack: const [],
    );
  }

  /// Sets the output width, keeping the ratio while the lock is on.
  void setResizeWidth(int width) {
    final edits = state.edits;
    final clamped = ResizeMath.clampSide(width);
    final height = edits.aspectLocked
        ? ResizeMath.heightForWidth(
            width: clamped,
            originalWidth: state.session.originalWidth,
            originalHeight: state.session.originalHeight,
          )
        : edits.height;
    if (clamped == edits.width && height == edits.height) {
      return;
    }
    _commit(edits.copyWith(width: clamped, height: height));
  }

  /// Sets the output height, keeping the ratio while the lock is on.
  void setResizeHeight(int height) {
    final edits = state.edits;
    final clamped = ResizeMath.clampSide(height);
    final width = edits.aspectLocked
        ? ResizeMath.widthForHeight(
            height: clamped,
            originalWidth: state.session.originalWidth,
            originalHeight: state.session.originalHeight,
          )
        : edits.width;
    if (clamped == edits.height && width == edits.width) {
      return;
    }
    _commit(edits.copyWith(width: width, height: clamped));
  }

  /// Sets the size from a percentage of the source image.
  void setResizePercent(double percent) {
    final edits = state.edits;
    state = state.copyWith(edits: edits.withValue('resize.percentage', percent));
  }

  /// Applies the percentage slider as a size, one history entry.
  void commitResizePercent() {
    final percent = state.edits.valueOf('resize.percentage');
    final width = ResizeMath.widthForPercent(state.session.originalWidth, percent);
    final height = ResizeMath.heightForPercent(
      state.session.originalHeight,
      percent,
    );
    if (width == state.edits.width && height == state.edits.height) {
      return;
    }
    _commit(state.edits.copyWith(width: width, height: height));
  }

  /// Turns the aspect lock on or off.
  void toggleAspectLock() {
    state = state.copyWith(
      edits: state.edits.copyWith(aspectLocked: !state.edits.aspectLocked),
    );
  }

  /// Rotates the image a quarter turn clockwise.
  void rotate() {
    final edits = state.edits;
    _commit(edits.copyWith(quarterTurns: (edits.quarterTurns + 1) % 4));
  }

  /// Mirrors the image on the x axis.
  void flip() {
    _commit(state.edits.copyWith(flipHorizontal: !state.edits.flipHorizontal));
  }

  /// Restores the snapshot before the last edit.
  void undo() {
    if (!state.canUndo) {
      return;
    }
    final previous = state.undoStack.last;
    state = state.copyWith(
      edits: previous,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: _push(state.redoStack, state.edits),
    );
  }

  /// Re-applies the last undone edit.
  void redo() {
    if (!state.canRedo) {
      return;
    }
    final next = state.redoStack.last;
    state = state.copyWith(
      edits: next,
      undoStack: _push(state.undoStack, state.edits),
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
    );
  }

  /// Asks the canvas to reset zoom and pan. Changes no edit.
  void fit() {
    state = state.copyWith(viewResetTick: state.viewResetTick + 1);
  }

  void _commit(EditorEdits next) {
    state = state.copyWith(
      edits: next,
      undoStack: _push(state.undoStack, state.edits),
      redoStack: const [],
    );
  }

  List<EditorEdits> _push(List<EditorEdits> stack, EditorEdits entry) {
    final next = [...stack, entry];
    if (next.length > maxHistory) {
      next.removeRange(0, next.length - maxHistory);
    }
    return List.unmodifiable(next);
  }

  String? _announce(EditorTool tool, SubTool subTool) {
    if (state.notifiedSubTools.contains(subTool.id)) {
      return null;
    }
    state = state.copyWith(
      notifiedSubTools: {...state.notifiedSubTools, subTool.id},
    );
    return '${tool.label} - ${subTool.label}';
  }
}

/// The editor state for one file. Auto-disposed, so every visit starts fresh.
final editorControllerProvider =
    NotifierProvider.autoDispose.family<EditorController, EditorState, String?>(
      EditorController.new,
    );
