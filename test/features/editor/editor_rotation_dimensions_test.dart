import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/application/editor_controller.dart';
import 'package:piccraft/features/editor/application/editor_state.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';

import '../../support/settings_test_support.dart';

void main() {
  late ProviderContainer container;

  EditorState state() => container.read(editorControllerProvider(null));
  EditorController controller() =>
      container.read(editorControllerProvider(null).notifier);

  setUp(() {
    container = ProviderContainer();
    container.listen(editorControllerProvider(null), (_, _) {});
  });

  tearDown(() => container.dispose());

  test('rotate swaps the output size', () {
    controller().rotate();
    expect(state().edits.width, 3000);
    expect(state().edits.height, 4000);
    expect(state().edits.quarterTurns, 1);

    controller().rotate();
    expect(state().edits.width, 4000);
    expect(state().edits.height, 3000);
    expect(state().edits.quarterTurns, 2);
  });

  test('rotate after a resize swaps the resized size', () {
    controller().setResizeWidth(2000);
    expect((state().edits.width, state().edits.height), (2000, 1500));

    controller().rotate();
    expect((state().edits.width, state().edits.height), (1500, 2000));
  });

  test('aspect lock uses the oriented source ratio', () {
    controller().rotate();
    controller().setResizeWidth(1500);
    expect((state().edits.width, state().edits.height), (1500, 2000));

    controller().rotate();
    controller().setResizeHeight(1500);
    expect((state().edits.width, state().edits.height), (2000, 1500));
  });

  test('percentage is derived after a manual resize', () {
    controller().setResizeWidth(2000);
    expect(state().percentage, 50);

    controller().setResizeWidth(4000);
    expect(state().percentage, 100);
  });

  test('percentage follows the oriented source after a rotate', () {
    controller().rotate();
    expect(state().percentage, 100);
    expect(state().edits.width, 3000);

    controller().updateResizePercent(50);
    expect((state().edits.width, state().edits.height), (1500, 2000));
    expect(state().percentage, 50);
  });

  test('percentage after undo returns to the restored width', () {
    controller().setResizeWidth(2000);
    expect(state().percentage, 50);
    controller().undo();
    expect(state().percentage, 100);
  });

  test('undo of a rotate restores the dimensions', () {
    controller().rotate();
    expect((state().edits.width, state().edits.height), (3000, 4000));

    controller().undo();
    expect((state().edits.width, state().edits.height), (4000, 3000));
    expect(state().edits.quarterTurns, 0);
  });

  test('four rotations restore the start and clear hasChanges', () {
    for (var i = 0; i < 4; i++) {
      controller().rotate();
    }
    expect(state().edits, state().initialEdits);
    expect(state().hasChanges, isFalse);
    expect(state().percentage, 100);
  });

  testWidgets('the info chip shows the swapped size after a rotate', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1236, 2673);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: settingsTestOverrides(),
        child: MaterialApp(
          theme: buildLightTheme(),
          home: const EditorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4000 \u00D7 3000 \u00B7 JPG'), findsOneWidget);

    await tester.tap(find.widgetWithText(ToolButton, 'Crop'));
    await tester.pump(const Duration(seconds: 3));
    final rotate = find.widgetWithText(AppPillChip, 'Rotate');
    await tester.ensureVisible(rotate);
    await tester.pumpAndSettle();
    await tester.tap(rotate);
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('3000 \u00D7 4000 \u00B7 JPG'), findsOneWidget);
    expect(find.text(AppStrings.editorFit), findsOneWidget);
  });
}
