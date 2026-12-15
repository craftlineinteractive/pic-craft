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
import 'package:piccraft/features/export/presentation/screens/export_complete_screen.dart';

import '../../support/settings_test_support.dart';

ExportDraft _draft() {
  final session = EditorSession.fromFileName('mountain_landscape.jpg');
  return ExportDraft(
    session: session,
    edits: EditorEdits.initial(session: session),
    hasChanges: true,
  );
}

void main() {
  testWidgets('Edit Again opens the editor when it is not in the stack', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1236, 2673);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = settingsTestContainer();
    addTearDown(container.dispose);
    final flow = container.read(exportFlowControllerProvider.notifier);
    flow.begin(_draft());
    flow.startJob();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();

    final router = container.read(appRouterProvider);
    router.push('/export');
    await tester.pumpAndSettle();
    router.push('/export/complete');
    await tester.pumpAndSettle();
    expect(find.byType(ExportCompleteScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Edit Again'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.text('Edit Image'), findsOneWidget);
    expect(find.text('4000 × 3000 · JPG'), findsOneWidget);
  });
}
