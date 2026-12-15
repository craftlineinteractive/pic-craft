import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/router/app_router.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/home/presentation/screens/home_screen.dart';

import '../../support/settings_test_support.dart';

ExportDraft _draft() {
  final session = EditorSession.fromFileName('mountain_landscape.jpg');
  return ExportDraft(
    session: session,
    edits: EditorEdits.initial(session: session),
    hasChanges: false,
  );
}

void main() {
  testWidgets('a null draft sends every export route to Home', (tester) async {
    final container = settingsTestContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    final router = container.read(appRouterProvider);
    for (final path in ['/export', '/export/processing', '/export/complete']) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget, reason: path);
      expect(find.byType(ExportImageScreen), findsNothing, reason: path);
    }
  });

  testWidgets('Export opens on top of the editor without duplicates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1236, 2673);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = settingsTestContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('mountain_landscape.jpg'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);

    await tester.tap(find.text('Export'));
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(find.byType(EditorScreen), findsNothing);

    final stack = container.read(appRouterProvider).routerDelegate;
    expect(stack, isNotNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(EditorScreen), findsOneWidget);
  });

  testWidgets('a draft lets the export route open directly', (tester) async {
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
    expect(find.byType(ExportImageScreen), findsOneWidget);
  });
}
