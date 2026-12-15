import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/services/app_info_service.dart';
import 'package:piccraft/core/services/keep_awake_service.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_button.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/presentation/screens/export_complete_screen.dart';
import 'package:piccraft/features/export/presentation/screens/export_image_screen.dart';
import 'package:piccraft/features/export/presentation/screens/image_processing_screen.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/application/settings_providers.dart';
import 'package:piccraft/features/settings/data/non_persistent_settings_repository.dart';

class _FakeAppInfo implements AppInfoService {
  const _FakeAppInfo(this.version);

  final String version;

  @override
  Future<String> versionName() async => version;
}

class RecordingKeepAwake implements KeepAwakeService {
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  Future<void> enable() async => enableCalls++;

  @override
  Future<void> disable() async => disableCalls++;
}

class ControlledSource implements ExportProgressSource {
  StreamController<ExportProgress>? _controller;

  void emit(double fraction) => _controller?.add(
    ExportProgress(fraction: fraction, stage: 'Working...'),
  );

  void finish() => _controller?.close();

  @override
  Stream<ExportProgress> stream() {
    final controller = StreamController<ExportProgress>();
    _controller = controller;
    return controller.stream;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings version, toggles and processing keep-awake work', (
    tester,
  ) async {
    final keepAwake = RecordingKeepAwake();
    final source = ControlledSource();
    addTearDown(() => source._controller?.close());
    final version = await loadAppVersion(service: const _FakeAppInfo('9.8.7'));
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          NonPersistentSettingsRepository(),
        ),
        appVersionProvider.overrideWithValue(version),
        keepAwakeServiceProvider.overrideWithValue(keepAwake),
        exportProgressSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const PicCraftApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.settings));
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    const switches = [
      (AppStrings.preserveMetadata, false),
      (AppStrings.removeGps, true),
      (AppStrings.confirmOverwrite, false),
      (AppStrings.hapticFeedback, false),
      (AppStrings.keepScreenAwake, false),
    ];
    for (final (label, expectedAfterFirstTap) in switches) {
      final finder = find.text(label);
      await tester.scrollUntilVisible(finder, 250, scrollable: scrollable);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
      final values = container.read(settingsControllerProvider);
      final actual = switch (label) {
        AppStrings.preserveMetadata => values.preserveMetadata,
        AppStrings.removeGps => values.removeGps,
        AppStrings.confirmOverwrite => values.confirmOverwrite,
        AppStrings.hapticFeedback => values.haptics,
        _ => values.keepScreenAwake,
      };
      expect(actual, expectedAfterFirstTap, reason: label);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.text(AppStrings.versionLineOf('9.8.7')),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Version 9.8.7'), findsOneWidget);
    expect(find.text('9.8.7'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(AppIcons.home));
    await tester.pumpAndSettle();
    await tester.tap(find.text('mountain_landscape.jpg').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.editorExport));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(AppButton, AppStrings.exportImageTitle),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ImageProcessingScreen), findsOneWidget);
    expect(keepAwake.enableCalls, 1);
    expect(keepAwake.disableCalls, 0);

    await tester.tap(find.text(AppStrings.processingCancel));
    await tester.pumpAndSettle();
    expect(find.byType(ExportImageScreen), findsOneWidget);
    expect(keepAwake.enableCalls, 1);
    expect(keepAwake.disableCalls, 1);

    await tester.tap(
      find.widgetWithText(AppButton, AppStrings.exportImageTitle),
    );
    await tester.pumpAndSettle();
    expect(keepAwake.enableCalls, 2);
    expect(keepAwake.disableCalls, 1);

    source.emit(0.5);
    await tester.pump(const Duration(milliseconds: 200));
    source.emit(1);
    await tester.pump(const Duration(milliseconds: 200));
    source.finish();
    await tester.pumpAndSettle();
    expect(find.byType(ExportCompleteScreen), findsOneWidget);
    expect(keepAwake.disableCalls, 2);
    expect(tester.takeException(), isNull);
  });
}
