import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/router/app_router.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/export/presentation/screens/export_complete_screen.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/export/presentation/screens/image_processing_screen.dart';

import '../../support/settings_test_support.dart';

class FakeSource implements ExportProgressSource {
  final StreamController<ExportProgress> _controller =
      StreamController<ExportProgress>.broadcast();
  bool cancelled = false;

  void emit(double fraction) => _controller.add(
    ExportProgress(fraction: fraction, stage: _stageFor(fraction)),
  );

  void finish() => _controller.close();

  static String _stageFor(double fraction) {
    if (fraction < 0.20) {
      return 'Preparing image...';
    }
    if (fraction < 0.50) {
      return 'Applying edits...';
    }
    if (fraction < 0.90) {
      return 'Encoding output...';
    }
    return 'Saving to PicCraft...';
  }

  @override
  Stream<ExportProgress> stream() {
    _controller.onCancel = () => cancelled = true;
    return _controller.stream;
  }
}

ExportDraft _draft({String source = 'mountain_landscape.jpg'}) {
  final session = EditorSession.fromFileName(source);
  return ExportDraft(
    session: session,
    edits: EditorEdits.initial(session: session),
    hasChanges: false,
  );
}

class Harness {
  Harness(this.container, this.source);
  final ProviderContainer container;
  final FakeSource source;
}

Future<Harness> start(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1236, 2673);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final source = FakeSource();
  final container = settingsTestContainer(
    overrides: [exportProgressSourceProvider.overrideWithValue(source)],
  );
  addTearDown(() {
    container.dispose();
    source.finish();
  });
  final flow = container.read(exportFlowControllerProvider.notifier);
  flow.begin(_draft());
  flow.setFormat(ExportFormat.webp);
  flow.setFileName('crafted');
  flow.startJob();
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PicCraftApp()),
  );
  await tester.pumpAndSettle();
  container.read(appRouterProvider).go('/export/processing');
  await tester.pumpAndSettle();
  return Harness(container, source);
}

Future<void> emit(WidgetTester tester, FakeSource source, double value) async {
  source.emit(value);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('shows the file, format, percent and stage text', (tester) async {
    final harness = await start(tester);
    expect(find.byType(ImageProcessingScreen), findsOneWidget);
    expect(find.text('PicCraft'), findsOneWidget);
    expect(find.text('crafted.webp'), findsOneWidget);
    expect(find.text('WebP · 4000 × 3000 px'), findsOneWidget);
    expect(find.text(AppStrings.processingTitle), findsOneWidget);
    expect(find.text('Exporting · WebP'), findsOneWidget);

    await emit(tester, harness.source, 0.65);
    expect(find.text('65%'), findsOneWidget);
    expect(find.text('Encoding output...'), findsOneWidget);
  });

  testWidgets('the stage text follows the thresholds', (tester) async {
    final harness = await start(tester);
    await emit(tester, harness.source, 0.1);
    expect(find.text('Preparing image...'), findsOneWidget);
    await emit(tester, harness.source, 0.3);
    expect(find.text('Applying edits...'), findsOneWidget);
    await emit(tester, harness.source, 0.95);
    expect(find.text('Saving to PicCraft...'), findsOneWidget);
    expect(find.text('95%'), findsOneWidget);
  });

  testWidgets('completion replaces the screen with Export Complete', (
    tester,
  ) async {
    final harness = await start(tester);
    await emit(tester, harness.source, 0.9);
    await emit(tester, harness.source, 1);
    harness.source.finish();
    await tester.pumpAndSettle();

    expect(find.byType(ExportCompleteScreen), findsOneWidget);
    expect(find.byType(ImageProcessingScreen), findsNothing);
  });

  testWidgets('Cancel returns to Export Image with the same form', (
    tester,
  ) async {
    final harness = await start(tester);
    await emit(tester, harness.source, 0.4);
    await tester.tap(find.text(AppStrings.processingCancel));
    await tester.pumpAndSettle();

    expect(find.byType(ExportImageScreen), findsOneWidget);
    final flow = harness.container.read(exportFlowControllerProvider);
    expect(flow.format, ExportFormat.webp);
    expect(flow.fileName, 'crafted');
  });

  testWidgets('Android back cancels like the button', (tester) async {
    final harness = await start(tester);
    await emit(tester, harness.source, 0.2);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(
      harness.container.read(exportFlowControllerProvider).format,
      ExportFormat.webp,
    );
  });

  testWidgets('leaving the screen stops the source', (tester) async {
    final harness = await start(tester);
    await emit(tester, harness.source, 0.3);
    await tester.tap(find.text(AppStrings.processingCancel));
    await tester.pumpAndSettle();
    expect(harness.source.cancelled, isTrue);

    await emit(tester, harness.source, 0.9);
    expect(find.byType(ExportCompleteScreen), findsNothing);
  });

  testWidgets('the bar fill grows with the fraction', (tester) async {
    final harness = await start(tester);
    await emit(tester, harness.source, 0.65);
    await tester.pumpAndSettle();
    expect(find.text('65%'), findsOneWidget);
    final finder = find.byType(FractionallySizedBox);
    expect(finder, findsOneWidget);
    final fill = tester.widget<FractionallySizedBox>(finder);
    expect(fill.heightFactor, 1);
    expect(tester.getSize(finder).width, greaterThan(100));
  });

  testWidgets('the progress bar has a semantics value', (tester) async {
    final handle = tester.ensureSemantics();
    final harness = await start(tester);
    await emit(tester, harness.source, 0.65);
    expect(find.bySemanticsLabel(AppStrings.progressLabel), findsOneWidget);
    final node = tester.getSemantics(
      find.bySemanticsLabel(AppStrings.progressLabel),
    );
    expect(node.value, '65%');
    handle.dispose();
  });
}
