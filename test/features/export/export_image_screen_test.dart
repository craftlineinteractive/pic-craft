import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/router/app_router.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_button.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';

import 'dart:async';

import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/export/presentation/screens/image_processing_screen.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart'
    as settings;

import '../../support/settings_test_support.dart';

/// A progress source that never sends events, so the processing screen stays.
class _StalledSource implements ExportProgressSource {
  final StreamController<ExportProgress> _controller =
      StreamController<ExportProgress>();

  @override
  Stream<ExportProgress> stream() => _controller.stream;
}

ExportDraft _draft({String source = 'mountain_landscape.jpg'}) {
  final session = EditorSession.fromFileName(source);
  return ExportDraft(
    session: session,
    edits: EditorEdits.initial(session: session),
    hasChanges: false,
  );
}

Future<ProviderContainer> start(
  WidgetTester tester, {
  String source = 'mountain_landscape.jpg',
  settings.ExportFormat? setting,
  bool fromEditor = false,
}) async {
  tester.view.physicalSize = const Size(1236, 2673);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = settingsTestContainer(
    overrides: [
      exportProgressSourceProvider.overrideWithValue(_StalledSource()),
    ],
  );
  addTearDown(container.dispose);
  if (setting != null) {
    container
        .read(settingsControllerProvider.notifier)
        .setExportFormat(setting);
  }
  container
      .read(exportFlowControllerProvider.notifier)
      .begin(_draft(source: source));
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
  return container;
}

AppButton exportButton(WidgetTester tester) =>
    tester.widget<AppButton>(find.widgetWithText(AppButton, 'Export Image'));

void main() {
  testWidgets('shows title, preview info, three tabs and the default name', (
    tester,
  ) async {
    await start(tester);
    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(find.text('File Format'), findsOneWidget);
    expect(find.text('File Name'), findsOneWidget);
    expect(find.text('JPG · 4000 × 3000 px · 4.8 MB'), findsOneWidget);
    expect(find.text('JPG'), findsOneWidget);
    expect(find.text('PNG'), findsOneWidget);
    expect(find.text('WebP'), findsOneWidget);
    expect(find.text('HEIC'), findsNothing);
    expect(
      find.widgetWithText(TextField, 'mountain_landscape'),
      findsOneWidget,
    );
    expect(find.text('.jpg'), findsOneWidget);
  });

  testWidgets('a PNG selection changes the chip and the info line', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('PNG'));
    await tester.pumpAndSettle();
    expect(find.text('.png'), findsOneWidget);
    expect(find.text('PNG · 4000 × 3000 px · 14.4 MB'), findsOneWidget);
    expect(find.text('.jpg'), findsNothing);
  });

  testWidgets('an empty name disables Export and shows the error', (
    tester,
  ) async {
    await start(tester);
    expect(exportButton(tester).onPressed, isNotNull);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid file name'), findsOneWidget);
    expect(exportButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid file name'), findsOneWidget);
    expect(exportButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'photo');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid file name'), findsNothing);
    expect(exportButton(tester).onPressed, isNotNull);
  });

  testWidgets('forbidden characters are filtered as the user types', (
    tester,
  ) async {
    await start(tester);
    await tester.enterText(find.byType(TextField), 'we/ird:na*me?');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'weirdname'), findsOneWidget);
  });

  testWidgets('Export pushes the processing route with the chosen format', (
    tester,
  ) async {
    final container = await start(tester);
    await tester.tap(find.text('WebP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'crafted');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export Image').last);
    await tester.pumpAndSettle();

    expect(find.byType(ImageProcessingScreen), findsOneWidget);
    final flow = container.read(exportFlowControllerProvider);
    expect(flow.job?.fullFileName, 'crafted.webp');
    expect(flow.format, ExportFormat.webp);
  });

  testWidgets('Back pops to the editor', (tester) async {
    await start(tester, fromEditor: true);
    expect(find.byType(EditorScreen), findsNothing);
    await tester.tap(find.byTooltip('Back to editor'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.byType(ExportImageScreen), findsNothing);
  });

  testWidgets('Original follows a PNG source', (tester) async {
    final container = await start(tester, source: 'city_photo.png');
    expect(
      container.read(exportFlowControllerProvider).format,
      ExportFormat.png,
    );
    expect(find.text('.png'), findsOneWidget);
    expect(find.text('PNG · 4000 × 3000 px · 14.4 MB'), findsOneWidget);
  });

  testWidgets('at 360x640 with the keyboard open it scrolls, no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = const FakeViewPadding(bottom: 1008);
    addTearDown(tester.view.reset);
    final container = settingsTestContainer();
    addTearDown(container.dispose);
    container.read(exportFlowControllerProvider.notifier).begin(_draft());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();
    container.read(appRouterProvider).push('/export');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(AppButton, 'Export Image'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(AppButton, 'Export Image'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an explicit JPG setting wins over a PNG source', (tester) async {
    final container = await start(
      tester,
      source: 'city_photo.png',
      setting: settings.ExportFormat.jpg,
    );
    expect(
      container.read(exportFlowControllerProvider).format,
      ExportFormat.jpg,
    );
    expect(find.text('.jpg'), findsOneWidget);
  });
}
