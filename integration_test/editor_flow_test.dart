import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';

import 'test_overrides.dart';

/// Editor flows on a real device: tools, sliders, undo, resize, discard.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: memorySettingsOverrides(),
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  Future<void> openEditorFromHome(WidgetTester tester) async {
    await start(tester);
    await tester.tap(find.text('mountain_landscape.jpg'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(EditorScreen), findsOneWidget);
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

  testWidgets('editor opens from a History row', (tester) async {
    await start(tester);
    await tester.tap(find.byIcon(AppIcons.history).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('mountain_landscape.jpg'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(EditorScreen), findsOneWidget);
  });

  testWidgets('every tool shows its sub-tools', (tester) async {
    await openEditorFromHome(tester);
    const firstPill = {
      'Crop': 'Free',
      'Resize': 'Custom',
      'Adjust': 'Brightness',
      'Filters': 'Natural',
      'Blur': 'Normal',
      'Text': 'Add Text',
      'Watermark': 'Text',
      'Background': 'Remove',
      'Draw': 'Pen',
      'More': 'Border',
    };
    for (final entry in firstPill.entries) {
      await tapTool(tester, entry.key);
      expect(
        find.widgetWithText(AppPillChip, entry.value),
        findsOneWidget,
        reason: entry.key,
      );
    }
  });

  testWidgets('adjust sliders preview and undo', (tester) async {
    await openEditorFromHome(tester);
    await tester.drag(find.byType(Slider), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.undo), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.undo));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.redo));
    await tester.pumpAndSettle();

    await tapPill(tester, 'Contrast');
    await tester.drag(find.byType(Slider), const Offset(40, 0));
    await tester.pumpAndSettle();

    await tapPill(tester, 'Saturation');
    await tester.drag(find.byType(Slider), const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);
  });

  testWidgets('blur, crop and Fit behave', (tester) async {
    await openEditorFromHome(tester);
    await tapTool(tester, 'Blur');
    await tester.drag(find.byType(Slider), const Offset(50, 0));
    await tester.pumpAndSettle();

    await tapTool(tester, 'Crop');
    await tapPill(tester, 'Rotate');
    await tapPill(tester, 'Flip');
    await tester.tap(find.byIcon(AppIcons.fitToScreen));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);
  });

  testWidgets('resize lock keeps the ratio with the keyboard open', (
    tester,
  ) async {
    await openEditorFromHome(tester);
    await tapTool(tester, 'Resize');
    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('2000 \u00D7 1500 \u00B7 JPG'), findsOneWidget);
  });

  testWidgets('discard dialog then Export screen then discard', (tester) async {
    await openEditorFromHome(tester);
    await tester.drag(find.byType(Slider), const Offset(60, 0));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.discardChangesQuestion), findsOneWidget);
    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);

    await tester.tap(find.text(AppStrings.editorExport));
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.discard));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
