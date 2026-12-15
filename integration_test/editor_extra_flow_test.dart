import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/application/editor_controller.dart';
import 'package:piccraft/features/editor/application/editor_state.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';

import 'test_overrides.dart';

/// Editor extras on a real device: every slider, undo/redo order, rotation
/// dimensions and pinch zoom.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const fileName = 'mountain_landscape.jpg';
  late ProviderContainer container;

  EditorState state() => container.read(editorControllerProvider(fileName));

  Future<void> start(WidgetTester tester) async {
    container = ProviderContainer(overrides: memorySettingsOverrides());
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.text(fileName));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(EditorScreen), findsOneWidget);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  Future<void> tapTool(WidgetTester tester, String label) async {
    final finder = find.widgetWithText(ToolButton, label);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> tapPill(WidgetTester tester, String label) async {
    final finder = find.widgetWithText(AppPillChip, label);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('all seven Adjust sliders change their value', (tester) async {
    await start(tester);
    const sliders = [
      'Brightness',
      'Contrast',
      'Saturation',
      'Exposure',
      'Temperature',
      'Tint',
      'Sharpness',
    ];
    const ids = [
      'adjust.brightness',
      'adjust.contrast',
      'adjust.saturation',
      'adjust.exposure',
      'adjust.temperature',
      'adjust.tint',
      'adjust.sharpness',
    ];

    for (var i = 0; i < sliders.length; i++) {
      await tapPill(tester, sliders[i]);
      await tester.drag(find.byType(Slider), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(state().edits.valueOf(ids[i]), greaterThan(0), reason: sliders[i]);
      if (i < 3) {
        expect(
          find.byType(ColorFiltered),
          findsOneWidget,
          reason: '${sliders[i]} preview',
        );
        // Reset so the next slider is checked on its own.
        await tester.tap(find.byIcon(AppIcons.reset));
        await tester.pumpAndSettle();
      } else {
        expect(
          find.byType(ColorFiltered),
          findsNothing,
          reason: '${sliders[i]} has no preview',
        );
      }
    }
  });

  testWidgets('undo and redo walk four different edits in order', (
    tester,
  ) async {
    await start(tester);
    final initial = state().initialEdits;

    await tester.drag(find.byType(Slider), const Offset(50, 0));
    await tester.pumpAndSettle();
    await tapTool(tester, 'Crop');
    await tapPill(tester, 'Rotate');
    await tapPill(tester, 'Flip');
    await tapTool(tester, 'Resize');
    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    // One quarter turn: the oriented lock ratio is 3:4.
    expect(state().edits.width, 2000);
    expect(state().edits.height, 2667);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(AppIcons.undo));
      await tester.pumpAndSettle();
    }
    expect(state().edits, initial);
    expect(state().canUndo, isFalse);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(AppIcons.redo));
      await tester.pumpAndSettle();
    }
    expect(state().edits.width, 2000);
    expect(state().canRedo, isFalse);
  });

  testWidgets('four rotations restore the size and back leaves at once', (
    tester,
  ) async {
    await start(tester);
    await tapTool(tester, 'Crop');
    await tapPill(tester, 'Rotate');
    expect(state().edits.width, 3000);
    for (var i = 0; i < 3; i++) {
      await tapPill(tester, 'Rotate');
    }
    expect(state().edits, state().initialEdits);
    expect(find.text('4000 \u00D7 3000 \u00B7 JPG'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.discardChangesQuestion), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a pinch zooms and Fit resets the canvas', (tester) async {
    await start(tester);
    final viewer = find.byType(InteractiveViewer);
    final controller = tester
        .widget<InteractiveViewer>(viewer)
        .transformationController!;
    expect(controller.value.getMaxScaleOnAxis(), 1);

    final center = tester.getCenter(viewer);
    final first = await tester.startGesture(center - const Offset(30, 0));
    final second = await tester.startGesture(center + const Offset(30, 0));
    for (var i = 0; i < 3; i++) {
      await first.moveBy(const Offset(-20, 0));
      await second.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));

    await tester.tap(find.byIcon(AppIcons.fitToScreen));
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), 1);
  });
}
