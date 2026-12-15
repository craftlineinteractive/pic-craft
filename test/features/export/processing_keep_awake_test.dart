import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/router/app_router.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/services/keep_awake_service.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_button.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/application/processing_keep_awake.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/presentation/screens/export_complete_screen.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/export/presentation/screens/image_processing_screen.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';

import '../../support/settings_test_support.dart';

class RecordingKeepAwake implements KeepAwakeService {
  int enableCalls = 0;
  int disableCalls = 0;
  bool throwOnEnable = false;
  bool throwOnDisable = false;
  Completer<void>? enableGate;

  @override
  Future<void> enable() async {
    enableCalls++;
    final gate = enableGate;
    if (gate != null) {
      await gate.future;
    }
    if (throwOnEnable) {
      throw StateError('enable failed');
    }
  }

  @override
  Future<void> disable() async {
    disableCalls++;
    if (throwOnDisable) {
      throw StateError('disable failed');
    }
  }
}

class ControlledSource implements ExportProgressSource {
  StreamController<ExportProgress>? _controller;

  void emit(double fraction) => _controller?.add(
    ExportProgress(fraction: fraction, stage: 'Working...'),
  );

  void finish() => _controller?.close();

  void fail() => _controller?.addError(StateError('source failed'));

  @override
  Stream<ExportProgress> stream() {
    final controller = StreamController<ExportProgress>();
    _controller = controller;
    return controller.stream;
  }
}

class Harness {
  Harness(this.container, this.fake, this.source);

  final ProviderContainer container;
  final RecordingKeepAwake fake;
  final ControlledSource source;
}

Future<Harness> _start(
  WidgetTester tester, {
  bool keepAwake = true,
  bool throwOnEnable = false,
  bool throwOnDisable = false,
}) async {
  tester.view.physicalSize = const Size(1236, 2673);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final fake = RecordingKeepAwake()
    ..throwOnEnable = throwOnEnable
    ..throwOnDisable = throwOnDisable;
  final source = ControlledSource();
  final container = settingsTestContainer(
    initial: SettingsValues(keepScreenAwake: keepAwake),
    overrides: [
      keepAwakeServiceProvider.overrideWithValue(fake),
      exportProgressSourceProvider.overrideWithValue(source),
    ],
  );
  addTearDown(container.dispose);
  final session = EditorSession.fromFileName('mountain_landscape.jpg');
  final flow = container.read(exportFlowControllerProvider.notifier);
  flow.begin(
    ExportDraft(
      session: session,
      edits: EditorEdits.initial(session: session),
      hasChanges: false,
    ),
  );
  flow.startJob();
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PicCraftApp()),
  );
  await tester.pumpAndSettle();
  container.read(appRouterProvider).go('/export/processing');
  await tester.pumpAndSettle();
  return Harness(container, fake, source);
}

Future<void> _emit(
  WidgetTester tester,
  ControlledSource source,
  double value,
) async {
  source.emit(value);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  group('ProcessingKeepAwake hook', () {
    test('disabled setting does nothing', () async {
      final fake = RecordingKeepAwake();
      final hook = ProcessingKeepAwake(service: fake, enabled: false);
      await hook.start();
      await hook.release();
      await hook.dispose();
      expect(fake.enableCalls, 0);
      expect(fake.disableCalls, 0);
      expect(hook.isEngaged, isFalse);
    });

    test('enable and release are paired once per job', () async {
      final fake = RecordingKeepAwake();
      final hook = ProcessingKeepAwake(service: fake, enabled: true);
      await hook.start();
      expect(fake.enableCalls, 1);
      await hook.release();
      await hook.release();
      expect(fake.disableCalls, 1);
    });

    test('dispose releases the lock', () async {
      final fake = RecordingKeepAwake();
      final hook = ProcessingKeepAwake(service: fake, enabled: true);
      await hook.start();
      await hook.dispose();
      expect(fake.disableCalls, 1);
    });

    test('disable still runs when enable threw', () async {
      final fake = RecordingKeepAwake()..throwOnEnable = true;
      final hook = ProcessingKeepAwake(service: fake, enabled: true);
      await hook.start();
      await hook.release();
      expect(fake.enableCalls, 1);
      expect(fake.disableCalls, 1);
    });

    test('disable errors do not escape release', () async {
      final fake = RecordingKeepAwake()..throwOnDisable = true;
      final hook = ProcessingKeepAwake(service: fake, enabled: true);
      await hook.start();
      await hook.release();
      expect(fake.disableCalls, 1);
    });

    test('release during a pending enable still disables afterwards', () async {
      final fake = RecordingKeepAwake()..enableGate = Completer<void>();
      final hook = ProcessingKeepAwake(service: fake, enabled: true);
      final start = hook.start();
      final release = hook.release();
      fake.enableGate!.complete();
      await start;
      await release;
      expect(fake.enableCalls, 1);
      expect(fake.disableCalls, 1);
    });

    test('two consecutive jobs give two enable and disable pairs', () async {
      final fake = RecordingKeepAwake();
      for (var i = 0; i < 2; i++) {
        final hook = ProcessingKeepAwake(service: fake, enabled: true);
        await hook.start();
        await hook.dispose();
      }
      expect(fake.enableCalls, 2);
      expect(fake.disableCalls, 2);
    });
  });

  group('Processing screen keep-awake', () {
    testWidgets('setting on enables on mount and disables on complete', (
      tester,
    ) async {
      final harness = await _start(tester);
      expect(harness.fake.enableCalls, 1);
      expect(harness.fake.disableCalls, 0);

      await _emit(tester, harness.source, 1);
      harness.source.finish();
      await tester.pumpAndSettle();
      expect(find.byType(ExportCompleteScreen), findsOneWidget);
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('cancel releases the lock', (tester) async {
      final harness = await _start(tester);
      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();
      expect(find.byType(ExportImageScreen), findsOneWidget);
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('back releases the lock', (tester) async {
      final harness = await _start(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ExportImageScreen), findsOneWidget);
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('dispose releases the lock', (tester) async {
      final harness = await _start(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('source error releases the lock', (tester) async {
      final harness = await _start(tester);
      await _emit(tester, harness.source, 0.5);
      harness.source.fail();
      await tester.pumpAndSettle();
      expect(find.byType(ExportCompleteScreen), findsOneWidget);
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('setting off never enables the lock', (tester) async {
      final harness = await _start(tester, keepAwake: false);
      expect(harness.fake.enableCalls, 0);
      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();
      expect(harness.fake.enableCalls, 0);
      expect(harness.fake.disableCalls, 0);
    });

    testWidgets('enable error still shows processing and cancel disables', (
      tester,
    ) async {
      final harness = await _start(tester, throwOnEnable: true);
      expect(tester.takeException(), isNull);
      expect(find.byType(ImageProcessingScreen), findsOneWidget);
      expect(harness.fake.enableCalls, 1);

      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('setting is read once at job start and next job reads again', (
      tester,
    ) async {
      final harness = await _start(tester);
      expect(harness.fake.enableCalls, 1);

      harness.container
          .read(settingsControllerProvider.notifier)
          .setKeepScreenAwake(false);
      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();
      expect(harness.fake.disableCalls, 1);

      await tester.tap(
        find.widgetWithText(AppButton, AppStrings.exportImageTitle),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImageProcessingScreen), findsOneWidget);
      expect(harness.fake.enableCalls, 1);

      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();
      expect(harness.fake.disableCalls, 1);
    });

    testWidgets('two consecutive jobs with setting on pair enable and disable', (
      tester,
    ) async {
      final harness = await _start(tester);
      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(AppButton, AppStrings.exportImageTitle),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImageProcessingScreen), findsOneWidget);
      expect(harness.fake.enableCalls, 2);
      expect(harness.fake.disableCalls, 1);

      await tester.tap(find.text(AppStrings.processingCancel));
      await tester.pumpAndSettle();
      expect(harness.fake.disableCalls, 2);
    });
  });
}
