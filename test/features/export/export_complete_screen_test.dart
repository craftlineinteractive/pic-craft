import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/router/app_router.dart';
import 'package:piccraft/core/constants/app_constants.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/editor/application/editor_controller.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/export/presentation/screens/export_complete_screen.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/history/application/history_controller.dart';
import 'package:piccraft/features/history/domain/history_entry.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';

import '../../support/settings_test_support.dart';

ExportDraft _draft({bool changed = false}) {
  final session = EditorSession.fromFileName('mountain_landscape.jpg');
  return ExportDraft(
    session: session,
    edits: EditorEdits.initial(session: session),
    hasChanges: changed,
  );
}

class Harness {
  Harness(this.container, this.jobId);
  final ProviderContainer container;
  final String jobId;
}

Future<Harness> start(
  WidgetTester tester, {
  bool changed = false,
  ExportFormat format = ExportFormat.jpg,
  bool fromEditor = true,
}) async {
  tester.view.physicalSize = const Size(1236, 2673);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = settingsTestContainer();
  addTearDown(container.dispose);
  final flow = container.read(exportFlowControllerProvider.notifier);
  flow.begin(_draft(changed: changed));
  flow.setFormat(format);
  final job = flow.startJob()!;
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PicCraftApp()),
  );
  await tester.pumpAndSettle();
  final router = container.read(appRouterProvider);
  if (fromEditor) {
    router.push('/editor');
    await tester.pumpAndSettle();
  }
  router.push('/export');
  await tester.pumpAndSettle();
  router.push('/export/complete');
  await tester.pumpAndSettle();
  return Harness(container, job.id);
}

void main() {
  testWidgets('shows the success header, result, info and save path', (
    tester,
  ) async {
    final harness = await start(tester);
    expect(find.byType(ExportCompleteScreen), findsOneWidget);
    expect(find.text('Image Exported Successfully'), findsOneWidget);
    expect(find.text('Your image is ready.'), findsOneWidget);
    expect(find.text('mountain_landscape.jpg'), findsOneWidget);
    expect(find.text('JPG · 4000 × 3000 px · 4.8 MB'), findsOneWidget);
    expect(find.text(AppConstants.saveFolder), findsOneWidget);
    expect(find.text('Share Image'), findsOneWidget);
    expect(find.text('Edit Again'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(
      harness.container.read(historyControllerProvider).entries.first.id,
      'export_${harness.jobId}',
    );
  });

  testWidgets('adds exactly one history entry per job on rebuilds', (
    tester,
  ) async {
    final harness = await start(tester, changed: true);
    final entries = harness.container.read(historyControllerProvider).entries;
    expect(entries.first.action, HistoryAction.edited);
    expect(entries.first.categories, {
      HistoryCategory.exported,
      HistoryCategory.edited,
    });

    tester.view.physicalSize = const Size(1236, 2600);
    await tester.pumpAndSettle();
    expect(
      harness.container.read(historyControllerProvider).entries.length,
      entries.length,
    );
  });

  testWidgets('Share shows the coming-soon message', (tester) async {
    await start(tester);
    await tester.tap(find.text('Share Image'));
    await tester.pump();
    expect(find.text('Share is coming soon.'), findsOneWidget);
  });

  testWidgets('Edit Again returns to the editor with its edits', (
    tester,
  ) async {
    final harness = await start(tester);
    harness.container.read(editorControllerProvider(null).notifier).rotate();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit Again'));
    await tester.pumpAndSettle();

    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.byType(ExportCompleteScreen), findsNothing);
    expect(find.byType(ExportImageScreen), findsNothing);
    final editor = harness.container.read(editorControllerProvider(null));
    expect(editor.edits.width, 3000);
    expect(editor.canUndo, isTrue);
  });

  testWidgets('Done clears the flow and lands on Home', (tester) async {
    final harness = await start(tester);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    final flow = harness.container.read(exportFlowControllerProvider);
    expect(flow.hasDraft, isFalse);
    expect(flow.job, isNull);
  });

  testWidgets('Android back acts like Done', (tester) async {
    final harness = await start(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      harness.container.read(exportFlowControllerProvider).hasDraft,
      isFalse,
    );
  });

  testWidgets('a second export works after Done', (tester) async {
    final harness = await start(tester);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('mountain_landscape.jpg').first);
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);
    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(find.text('JPG · 4000 × 3000 px · 4.8 MB'), findsOneWidget);
    expect(
      harness.container.read(exportFlowControllerProvider).hasDraft,
      isTrue,
    );
  });

  testWidgets('a format change alone is Converted', (tester) async {
    final harness = await start(tester, format: ExportFormat.png);
    final entry = harness.container
        .read(historyControllerProvider)
        .entries
        .first;
    expect(entry.action, HistoryAction.converted);
    expect(entry.fileName, 'mountain_landscape.png');
  });
}
