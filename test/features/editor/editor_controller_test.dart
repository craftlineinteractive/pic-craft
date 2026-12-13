import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/features/editor/application/editor_controller.dart';
import 'package:piccraft/features/editor/application/editor_state.dart';
import 'package:piccraft/features/editor/domain/editor_tool.dart';
import 'package:piccraft/features/editor/domain/editor_tool_config.dart';

void main() {
  late ProviderContainer container;

  EditorState read() => container.read(editorControllerProvider(null));
  EditorController controller() =>
      container.read(editorControllerProvider(null).notifier);

  setUp(() {
    container = ProviderContainer();
    container.listen(editorControllerProvider(null), (_, _) {});
  });

  tearDown(() => container.dispose());

  test('opens on Adjust with Brightness and the source size', () {
    final state = read();
    expect(state.activeTool, EditorTool.adjust);
    expect(state.activeSubTool.label, 'Brightness');
    expect(state.edits.width, 4000);
    expect(state.edits.height, 3000);
    expect(state.edits.aspectLocked, isTrue);
    expect(state.session.formatLabel, 'JPG');
    expect(state.canUndo, isFalse);
    expect(state.canRedo, isFalse);
    expect(state.hasChanges, isFalse);
  });

  test('a file name resolves its own image and format', () {
    final other = ProviderContainer();
    addTearDown(other.dispose);
    other.listen(editorControllerProvider('portrait_image.webp'), (_, _) {});
    final state = other.read(editorControllerProvider('portrait_image.webp'));
    expect(state.session.fileName, 'portrait_image.webp');
    expect(state.session.formatLabel, 'WEBP');
  });

  test('selecting a tool selects its first sub-tool', () {
    controller().selectTool(EditorTool.crop);
    expect(read().activeTool, EditorTool.crop);
    expect(read().activeSubTool.label, 'Free');
  });

  test('slider values survive tool switches', () {
    controller()
      ..selectTool(EditorTool.adjust)
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 40)
      ..commitSliderChange()
      ..selectTool(EditorTool.blur)
      ..selectTool(EditorTool.adjust);
    expect(read().edits.valueOf('adjust.brightness'), 40);
    expect(read().activeSubTool.label, 'Brightness');
  });

  test('a slider drag does not add history until commit', () {
    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 25);
    expect(read().edits.valueOf('adjust.brightness'), 25);
    expect(read().canUndo, isFalse);

    controller().commitSliderChange();
    expect(read().canUndo, isTrue);
    expect(read().undoStack, hasLength(1));
  });

  test('commit without a change adds no history', () {
    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 0)
      ..commitSliderChange();
    expect(read().canUndo, isFalse);
  });

  test('slider values are clamped to the configured range', () {
    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 900)
      ..commitSliderChange();
    expect(read().edits.valueOf('adjust.brightness'), 100);
    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.sharpness', -50)
      ..commitSliderChange();
    expect(read().edits.valueOf('adjust.sharpness'), 0);
  });

  test('undo and redo walk the stack in order', () {
    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 10)
      ..commitSliderChange()
      ..beginSliderChange()
      ..updateSlider('adjust.contrast', 20)
      ..commitSliderChange();

    controller().undo();
    expect(read().edits.valueOf('adjust.contrast'), 0);
    expect(read().edits.valueOf('adjust.brightness'), 10);
    controller().undo();
    expect(read().edits.valueOf('adjust.brightness'), 0);

    controller().redo();
    expect(read().edits.valueOf('adjust.brightness'), 10);
    controller().redo();
    expect(read().edits.valueOf('adjust.contrast'), 20);
    expect(read().canRedo, isFalse);
  });

  test('a new change clears the redo stack', () {
    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 10)
      ..commitSliderChange()
      ..undo();
    expect(read().canRedo, isTrue);

    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 30)
      ..commitSliderChange();
    expect(read().canRedo, isFalse);
    expect(read().edits.valueOf('adjust.brightness'), 30);
  });

  test('history stops at fifty entries', () {
    for (var i = 1; i <= 60; i++) {
      controller().rotate();
    }
    expect(read().undoStack, hasLength(EditorController.maxHistory));
    expect(read().edits.quarterTurns, 0);
  });

  test('reset only records a change when the value moved', () {
    controller().resetActiveSubTool();
    expect(read().canUndo, isFalse);

    controller()
      ..beginSliderChange()
      ..updateSlider('adjust.brightness', 40)
      ..commitSliderChange();
    final before = read().undoStack.length;
    controller().resetActiveSubTool();
    expect(read().edits.valueOf('adjust.brightness'), 0);
    expect(read().undoStack, hasLength(before + 1));
  });

  test('rotate wraps 0-1-2-3 and flip toggles', () {
    for (var expected = 1; expected <= 3; expected++) {
      controller().rotate();
      expect(read().edits.quarterTurns, expected);
    }
    controller().rotate();
    expect(read().edits.quarterTurns, 0);

    controller().flip();
    expect(read().edits.flipHorizontal, isTrue);
    controller().flip();
    expect(read().edits.flipHorizontal, isFalse);
  });

  test('Crop Rotate and Flip act on tap and become selected', () {
    controller().selectTool(EditorTool.crop);
    final rotate = EditorToolConfig.any('crop.rotate')!;
    controller().selectSubTool(rotate);
    expect(read().edits.quarterTurns, 1);
    expect(read().activeSubTool.id, 'crop.rotate');

    controller().selectSubTool(EditorToolConfig.any('crop.flip')!);
    expect(read().edits.flipHorizontal, isTrue);
    expect(read().canUndo, isTrue);
  });

  test('fit resets only the view', () {
    controller().rotate();
    final before = read().edits;
    controller().fit();
    expect(read().viewResetTick, 1);
    expect(read().edits, before);
  });

  test('resize keeps the ratio while the lock is on', () {
    controller().setResizeWidth(2000);
    expect(read().edits.width, 2000);
    expect(read().edits.height, 1500);
    expect(read().canUndo, isTrue);

    controller().toggleAspectLock();
    controller().setResizeWidth(1200);
    expect(read().edits.width, 1200);
    expect(read().edits.height, 1500);
  });

  test('resize height honours the lock too', () {
    controller().setResizeHeight(1500);
    expect(read().edits.width, 2000);
    expect(read().edits.height, 1500);
  });

  test('percentage is derived and writes width and height', () {
    expect(read().percentage, 100);
    controller().updateResizePercent(50);
    expect(read().edits.width, 2000);
    expect(read().edits.height, 1500);
    expect(read().percentage, 50);
    expect(read().canUndo, isFalse);

    controller().commitResizePercent();
    expect(read().canUndo, isTrue);
    controller().undo();
    expect(read().edits.width, 4000);
    expect(read().percentage, 100);
  });

  test('resize width is clamped', () {
    controller().setResizeWidth(0);
    expect(read().edits.width, 1);
  });

  test('aspect lock is a toggle, not a history entry', () {
    controller().toggleAspectLock();
    expect(read().edits.aspectLocked, isFalse);
    expect(read().canUndo, isFalse);
  });

  test('a selection-only sub-tool hints once per session', () {
    expect(controller().selectTool(EditorTool.filters), 'Filters - Natural');
    expect(controller().selectTool(EditorTool.crop), 'Crop - Free');
    expect(controller().selectTool(EditorTool.crop), isNull);
    expect(
      controller().selectSubTool(EditorToolConfig.any('crop.1_1')!),
      'Crop - 1:1',
    );
    expect(
      controller().selectSubTool(EditorToolConfig.any('crop.1_1')!),
      isNull,
    );
  });

  test('a slider without preview hints once per sub-tool', () {
    controller().selectSubTool(EditorToolConfig.any('adjust.exposure')!);
    expect(controller().beginSliderChange(), 'Adjust - Exposure');
    controller()
      ..updateSlider('adjust.exposure', 12)
      ..commitSliderChange();
    expect(controller().beginSliderChange(), isNull);
    expect(controller().beginSliderChange(), isNull);
  });

  test('a preview slider never hints', () {
    controller().selectSubTool(EditorToolConfig.any('adjust.brightness')!);
    expect(controller().beginSliderChange(), isNull);
  });

  test('changes flag compares against the starting snapshot', () {
    controller().rotate();
    expect(read().hasChanges, isTrue);
    controller().undo();
    expect(read().hasChanges, isFalse);
  });
}
