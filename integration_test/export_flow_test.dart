import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_button.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/application/editor_controller.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/presentation/screens/export_complete_screen.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/export/presentation/screens/image_processing_screen.dart';
import 'package:piccraft/features/history/presentation/screens/history_screen.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';

import 'test_overrides.dart';

/// A quick progress source for the device tests.
class FastSource implements ExportProgressSource {
  const FastSource();

  @override
  Stream<ExportProgress> stream() async* {
    for (var i = 0; i <= 20; i++) {
      final fraction = i == 20 ? 1.0 : i / 20;
      yield ExportProgress(
        fraction: fraction,
        stage: fraction < 0.2
            ? 'Preparing image...'
            : fraction < 0.5
            ? 'Applying edits...'
            : fraction < 0.9
            ? 'Encoding output...'
            : 'Saving to PicCraft...',
      );
      if (i < 20) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
    }
  }
}

/// A source that stops at 65 percent so the screen can be photographed.
class PausedSource implements ExportProgressSource {
  const PausedSource();

  @override
  Stream<ExportProgress> stream() {
    final controller = StreamController<ExportProgress>();
    controller.add(
      const ExportProgress(fraction: 0.65, stage: 'Encoding output...'),
    );
    return controller.stream;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const fileName = 'mountain_landscape.jpg';
  late ProviderContainer container;

  Future<void> start(
    WidgetTester tester, {
    ExportProgressSource source = const FastSource(),
  }) async {
    container = ProviderContainer(
      overrides: [
        ...memorySettingsOverrides(),
        exportProgressSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Future<void> openEditor(WidgetTester tester) async {
    await tester.tap(find.text(fileName));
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

  /// Closes the keyboard and taps the primary action of Export Image.
  Future<void> tapExportImageAction(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final finder = find.widgetWithText(AppButton, 'Export Image');
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
  }

  Future<void> openExportImage(WidgetTester tester) async {
    await tester.tap(find.text(AppStrings.editorExport));
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);
  }

  testWidgets('editor to Export Image keeps the rotated size', (tester) async {
    await start(tester);
    await openEditor(tester);
    await tapTool(tester, 'Crop');
    await tapPill(tester, 'Rotate');
    expect(
      container.read(editorControllerProvider(fileName)).edits.width,
      3000,
    );

    await openExportImage(tester);
    expect(find.text('JPG · 3000 × 4000 px · 4.8 MB'), findsOneWidget);
    expect(
      find.widgetWithText(TextField, 'mountain_landscape'),
      findsOneWidget,
    );

    await tester.tap(find.text('PNG'));
    await tester.pumpAndSettle();
    expect(find.text('.png'), findsOneWidget);
    expect(find.text('PNG · 3000 × 4000 px · 14.4 MB'), findsOneWidget);

    await tester.tap(find.text('WebP'));
    await tester.pumpAndSettle();
    expect(find.text('.webp'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'device_export');
    await tester.pumpAndSettle();
    await tapExportImageAction(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ExportCompleteScreen), findsOneWidget);
    expect(find.text('device_export.webp'), findsOneWidget);
    expect(find.text('WebP · 3000 × 4000 px · 3.0 MB'), findsOneWidget);
  });

  testWidgets('invalid names block the export until fixed', (tester) async {
    await start(tester);
    await openEditor(tester);
    await openExportImage(tester);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid file name'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Export Image'))
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField), 'we/ird:name*');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'weirdname'), findsOneWidget);
    expect(find.text('Enter a valid file name'), findsNothing);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Export Image'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('cancel and back keep the Export Image choices', (tester) async {
    await start(tester, source: const PausedSource());
    await openEditor(tester);
    await openExportImage(tester);
    await tester.tap(find.text('WebP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'cancelled_export');
    await tester.pumpAndSettle();

    await tapExportImageAction(tester);
    await tester.pumpAndSettle();
    expect(find.byType(ImageProcessingScreen), findsOneWidget);
    await tester.tap(find.text(AppStrings.processingCancel));
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(find.text('.webp'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'cancelled_export'), findsOneWidget);

    await tapExportImageAction(tester);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(find.widgetWithText(TextField, 'cancelled_export'), findsOneWidget);
  });

  testWidgets('Edit Again returns to the editor and a second export works', (
    tester,
  ) async {
    await start(tester);
    await openEditor(tester);
    await tapPill(tester, 'Brightness');
    await tester.drag(find.byType(Slider), const Offset(40, 0));
    await tester.pumpAndSettle();
    final brightness = container
        .read(editorControllerProvider(fileName))
        .edits
        .valueOf('adjust.brightness');
    expect(brightness, greaterThan(0));

    await openExportImage(tester);
    await tapExportImageAction(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ExportCompleteScreen), findsOneWidget);

    await tester.tap(find.text('Edit Again'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);
    expect(
      container
          .read(editorControllerProvider(fileName))
          .edits
          .valueOf('adjust.brightness'),
      brightness,
    );
    expect(container.read(editorControllerProvider(fileName)).canUndo, isTrue);

    await tester.tap(find.byIcon(AppIcons.undo));
    await tester.pumpAndSettle();
    expect(
      container
          .read(editorControllerProvider(fileName))
          .edits
          .valueOf('adjust.brightness'),
      0,
    );

    await openExportImage(tester);
    await tapExportImageAction(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ExportCompleteScreen), findsOneWidget);
  });

  testWidgets('Done lands on Home and the entry shows in History', (
    tester,
  ) async {
    await start(tester);
    await openEditor(tester);
    await openExportImage(tester);
    await tester.tap(find.text('PNG'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'saved_to_history');
    await tester.pumpAndSettle();
    await tapExportImageAction(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(ExportCompleteScreen), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('saved_to_history.png'), findsWidgets);
    expect(container.read(exportFlowControllerProvider).hasDraft, isFalse);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.text('saved_to_history.png'), findsWidgets);
    expect(find.textContaining('Converted'), findsWidgets);
  });

  testWidgets('the processing screen can be held at 65 percent', (
    tester,
  ) async {
    await start(tester, source: const PausedSource());
    await openEditor(tester);
    await openExportImage(tester);
    await tester.tap(find.widgetWithText(AppButton, 'Export Image'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageProcessingScreen), findsOneWidget);
    expect(find.text('65%'), findsOneWidget);
    expect(find.text('Encoding output...'), findsOneWidget);

    // Keep the screen up for the screenshot run.
    await tester.pump(const Duration(seconds: 1));
    await Future<void>.delayed(const Duration(seconds: 8));
    await tester.pump();
  });
}
