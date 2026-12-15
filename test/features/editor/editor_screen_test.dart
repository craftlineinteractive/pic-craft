import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/resize_panel.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';

import '../../support/settings_test_support.dart';

Widget _harness() {
  return ProviderScope(
    overrides: settingsTestOverrides(),
    child: MaterialApp(
      theme: buildLightTheme(),
      home: const EditorScreen(),
    ),
  );
}

Future<void> _start(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 2673);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_harness());
  await tester.pumpAndSettle();
}

Future<void> _tapTool(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(ToolButton, label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _tapPill(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(AppPillChip, label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await _settle(tester);
}

/// Pumps long enough for the tool animation and any hint snackbar.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(seconds: 3));
}

List<String> _pillLabels(WidgetTester tester) => tester
    .widgetList<AppPillChip>(find.byType(AppPillChip))
    .map((chip) => chip.label)
    .toList();

void main() {
  testWidgets('shows the ten tools in order and Adjust first', (tester) async {
    await _start(tester);
    final labels = tester
        .widgetList<ToolButton>(find.byType(ToolButton))
        .map((button) => button.tool.label)
        .toList();
    expect(labels, [
      'Crop',
      'Resize',
      'Adjust',
      'Filters',
      'Blur',
      'Text',
      'Watermark',
      'Background',
      'Draw',
      'More',
    ]);
    final adjust = tester
        .widgetList<ToolButton>(find.byType(ToolButton))
        .firstWhere((button) => button.tool.label == 'Adjust');
    expect(adjust.selected, isTrue);
    expect(_pillLabels(tester), [
      'Brightness',
      'Contrast',
      'Saturation',
      'Exposure',
      'Temperature',
      'Tint',
      'Sharpness',
    ]);
  });

  testWidgets('every tool shows its own sub-tools', (tester) async {
    await _start(tester);
    const expected = {
      'Crop': ['Free', '1:1', '4:3', '3:4', '16:9', '9:16', 'Rotate', 'Flip'],
      'Resize': ['Custom', 'Percentage', 'Presets', 'Aspect Lock'],
      'Adjust': ['Brightness', 'Contrast', 'Saturation', 'Exposure', 'Temperature', 'Tint', 'Sharpness'],
      'Filters': ['Natural', 'Warm', 'Cool', 'Vintage', 'B&W', 'Sepia', 'Cinematic'],
      'Blur': ['Normal', 'Background', 'Radial', 'Selective'],
      'Text': ['Add Text', 'Font', 'Size', 'Color', 'Align', 'Opacity'],
      'Watermark': ['Text', 'Logo', 'Position', 'Opacity', 'Size'],
      'Background': ['Remove', 'Replace', 'Color', 'Blur', 'Eraser', 'Restore'],
      'Draw': ['Pen', 'Highlighter', 'Eraser', 'Color', 'Size', 'Opacity'],
      'More': ['Border', 'Frame', 'Pixelate', 'Mosaic'],
    };
    for (final entry in expected.entries) {
      await _tapTool(tester, entry.key);
      expect(_pillLabels(tester), entry.value, reason: entry.key);
    }
  });

  testWidgets('panel follows the active sub-tool', (tester) async {
    await _start(tester);
    expect(find.byType(Slider), findsOneWidget);

    await _tapTool(tester, 'Crop');
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(ResizePanel), findsNothing);

    await _tapTool(tester, 'Filters');
    expect(find.byType(Slider), findsNothing);

    await _tapTool(tester, 'Resize');
    expect(find.byType(ResizePanel), findsOneWidget);
    await _tapPill(tester, 'Percentage');
    expect(find.byType(Slider), findsOneWidget);

    await _tapTool(tester, 'Background');
    expect(find.byType(Slider), findsNothing);

    await _tapTool(tester, 'More');
    expect(find.byType(Slider), findsNothing);

    await _tapTool(tester, 'Text');
    expect(find.byType(Slider), findsNothing);
    await _tapPill(tester, 'Size');
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('canvas shows the source size and format', (tester) async {
    await _start(tester);
    expect(find.text('4000 \u00D7 3000 \u00B7 JPG'), findsOneWidget);
    expect(find.text(AppStrings.editorFit), findsOneWidget);
    expect(find.bySemanticsLabel('mountain_landscape.jpg editing canvas'), findsOneWidget);
  });

  testWidgets('a pinch zooms the canvas and Fit resets it', (tester) async {
    await _start(tester);
    final viewer = find.byType(InteractiveViewer);
    final controller =
        tester.widget<InteractiveViewer>(viewer).transformationController!;
    expect(controller.value.getMaxScaleOnAxis(), 1);

    final center = tester.getCenter(viewer);
    final first = await tester.startGesture(center - const Offset(20, 0));
    final second = await tester.startGesture(center + const Offset(20, 0));
    await first.moveBy(const Offset(-80, 0));
    await second.moveBy(const Offset(80, 0));
    await tester.pump();
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));

    await tester.tap(find.byIcon(AppIcons.fitToScreen));
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), 1);
  });

  testWidgets('undo and redo start dimmed and quiet', (tester) async {
    await _start(tester);
    final dimmed = tester
        .widgetList<Opacity>(find.byType(Opacity))
        .where((widget) => widget.opacity == 0.35);
    expect(dimmed, hasLength(2));
  });
}
