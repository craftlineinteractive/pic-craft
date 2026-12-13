import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/application/editor_controller.dart';
import 'package:piccraft/features/editor/application/editor_state.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';

void main() {
  late ProviderContainer container;

  EditorState state() => container.read(editorControllerProvider(null));

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1236, 2673);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildLightTheme(),
          home: const EditorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 3));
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

  Future<void> dragSlider(WidgetTester tester, double dx) async {
    await tester.drag(find.byType(Slider), Offset(dx, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('dragging a slider updates the value and enables undo', (
    tester,
  ) async {
    await start(tester);
    expect(state().edits.valueOf('adjust.brightness'), 0);

    await dragSlider(tester, 60);
    expect(state().edits.valueOf('adjust.brightness'), greaterThan(0));
    expect(state().canUndo, isTrue);
  });

  testWidgets('undo, redo and a new change follow the stack', (tester) async {
    await start(tester);
    await dragSlider(tester, 60);
    final changed = state().edits.valueOf('adjust.brightness');
    expect(changed, greaterThan(0));

    await tester.tap(find.byIcon(AppIcons.undo));
    await tester.pumpAndSettle();
    expect(state().edits.valueOf('adjust.brightness'), 0);
    expect(state().canRedo, isTrue);

    await tester.tap(find.byIcon(AppIcons.redo));
    await tester.pumpAndSettle();
    expect(state().edits.valueOf('adjust.brightness'), changed);

    await tester.tap(find.byIcon(AppIcons.undo));
    await tester.pumpAndSettle();
    await dragSlider(tester, -40);
    expect(state().canRedo, isFalse);
  });

  testWidgets('reset returns the active slider to its default', (tester) async {
    await start(tester);
    await dragSlider(tester, 60);
    expect(state().edits.valueOf('adjust.brightness'), greaterThan(0));

    await tester.tap(find.byIcon(AppIcons.reset));
    await tester.pumpAndSettle();
    expect(state().edits.valueOf('adjust.brightness'), 0);
  });

  testWidgets('rotate and flip push history and Fit leaves them alone', (
    tester,
  ) async {
    await start(tester);
    await tapTool(tester, 'Crop');
    await tapPill(tester, 'Rotate');
    expect(state().edits.quarterTurns, 1);
    expect(state().canUndo, isTrue);

    await tapPill(tester, 'Flip');
    expect(state().edits.flipHorizontal, isTrue);

    await tester.tap(find.byIcon(AppIcons.fitToScreen));
    await tester.pumpAndSettle();
    expect(state().edits.quarterTurns, 1);
    expect(state().edits.flipHorizontal, isTrue);
    expect(state().viewResetTick, 1);
  });

  testWidgets('resize keeps the ratio with the lock, and not without it', (
    tester,
  ) async {
    await start(tester);
    await tapTool(tester, 'Resize');

    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(state().edits.width, 2000);
    expect(state().edits.height, 1500);

    await tester.tap(find.byIcon(AppIcons.link));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1200');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(state().edits.width, 1200);
    expect(state().edits.height, 1500);
  });

  testWidgets('an empty width field restores the stored value', (tester) async {
    await start(tester);
    await tapTool(tester, 'Resize');

    await tester.enterText(find.byType(TextField).first, '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(state().edits.width, 4000);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      '4000',
    );
  });

  testWidgets('a slider without preview hints once per sub-tool', (
    tester,
  ) async {
    await start(tester);
    await tapPill(tester, 'Exposure');
    await dragSlider(tester, 40);
    expect(find.textContaining('Adjust - Exposure'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('Adjust - Exposure'), findsNothing);

    await dragSlider(tester, 40);
    expect(find.textContaining('Adjust - Exposure'), findsNothing);
  });

  testWidgets('Export shows the coming-soon message', (tester) async {
    await start(tester);
    await tester.tap(find.text(AppStrings.editorExport));
    await tester.pump();
    expect(
      find.text(AppStrings.comingSoon(AppStrings.editorExport)),
      findsOneWidget,
    );
  });

  testWidgets('back without edits leaves at once', (tester) async {
    tester.view.physicalSize = const Size(1236, 2673);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: PicCraftApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('mountain_landscape.jpg'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(EditorScreen), findsNothing);
  });

  testWidgets('back with edits asks, cancel stays, discard leaves', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1236, 2673);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: PicCraftApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('mountain_landscape.jpg'));
    await tester.pumpAndSettle();
    await dragSlider(tester, 60);

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.discardChangesQuestion), findsOneWidget);

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.discard));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(EditorScreen), findsNothing);
  });
}
