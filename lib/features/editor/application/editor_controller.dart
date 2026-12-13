import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/editor_edits.dart';
import '../domain/editor_session.dart';
import '../domain/editor_sub_tool.dart';
import '../domain/editor_tool.dart';
import '../domain/editor_tool_config.dart';
import 'editor_state.dart';
import 'resize_math.dart';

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
    if (subTool.id == 'resize.percentage' ||
        subTool.hasPreview ||
        subTool.panel != SubToolPanel.slider) {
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
    if (id == 'resize.percentage') {
      updateResizePercent(clamped);
      return;
    }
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
    if (subTool.id == 'resize.percentage') {
      if (state.percentage == subTool.defaultValue) {
        return;
      }
      updateResizePercent(subTool.defaultValue);
      commitResizePercent();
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
            quarterTurns: edits.quarterTurns,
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
            quarterTurns: edits.quarterTurns,
          )
        : edits.width;
    if (clamped == edits.height && width == edits.width) {
      return;
    }
    _commit(edits.copyWith(width: width, height: clamped));
  }

  /// Writes the size from [percent] of the oriented source image.
  void updateResizePercent(double percent) {
    _dragOrigin ??= state.edits;
    final width = ResizeMath.widthForPercent(
      state.orientedOriginalWidth,
      percent,
    );
    final height = ResizeMath.heightForPercent(
      state.orientedOriginalHeight,
      percent,
    );
    state = state.copyWith(
      edits: state.edits.copyWith(width: width, height: height),
    );
  }

  /// Applies the percentage slider as a size, one history entry.
  void commitResizePercent() {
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

  /// Turns the aspect lock on or off.
  void toggleAspectLock() {
    state = state.copyWith(
      edits: state.edits.copyWith(aspectLocked: !state.edits.aspectLocked),
    );
  }

  /// Rotates the image a quarter turn clockwise and swaps the output size.
  void rotate() {
    final edits = state.edits;
    _commit(
      edits.copyWith(
        quarterTurns: (edits.quarterTurns + 1) % 4,
        width: edits.height,
        height: edits.width,
      ),
    );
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
final editorControllerProvider = NotifierProvider.autoDispose
    .family<EditorController, EditorState, String?>(EditorController.new);
