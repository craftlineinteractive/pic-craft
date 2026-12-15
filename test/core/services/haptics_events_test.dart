import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/router/app_router.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_icons.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/services/haptics_service.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/core/widgets/app_button.dart';
import 'package:piccraft/core/widgets/app_pill_chip.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/editor/presentation/screens/editor_screen.dart';
import 'package:piccraft/features/editor/presentation/widgets/tool_button.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/application/export_progress_source.dart';
import 'package:piccraft/features/export/application/export_providers.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart';
import 'package:piccraft/features/premium/application/plan_prices_controller.dart';
import 'package:piccraft/features/premium/data/mock/mock_plan_prices_source.dart';
import 'package:piccraft/features/premium/presentation/screens/premium_screen.dart';
import 'package:piccraft/features/settings/presentation/screens/settings_screen.dart';

import '../../support/settings_test_support.dart';

class RecordingHaptics implements HapticsService {
  final List<String> events = [];

  @override
  void selection() => events.add('selection');

  @override
  void light() => events.add('light');

  @override
  void medium() => events.add('medium');
}

class StalledSource implements ExportProgressSource {
  final StreamController<ExportProgress> controller =
      StreamController<ExportProgress>.broadcast();

  @override
  Stream<ExportProgress> stream() => controller.stream;
}

void _setPhoneSize(WidgetTester tester, {double height = 2673}) {
  tester.view.physicalSize = Size(1236, height);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  RecordingHaptics haptics, {
  List<Override> overrides = const [],
}) async {
  _setPhoneSize(tester);
  final container = settingsTestContainer(
    overrides: [hapticsServiceProvider.overrideWithValue(haptics), ...overrides],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PicCraftApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<ProviderContainer> _pumpScreen(
  WidgetTester tester,
  RecordingHaptics haptics,
  Widget screen, {
  double height = 4200,
}) async {
  _setPhoneSize(tester, height: height);
  final container = settingsTestContainer(
    overrides: [hapticsServiceProvider.overrideWithValue(haptics)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildLightTheme(), home: screen),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bottom-nav tab change fires selection', (tester) async {
    final haptics = RecordingHaptics();
    await _pumpApp(tester, haptics);

    await tester.tap(find.byIcon(AppIcons.history));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);

    await tester.tap(find.byIcon(AppIcons.settings));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection', 'selection']);
  });

  testWidgets('history filter and sort choice fire selection', (tester) async {
    final haptics = RecordingHaptics();
    await _pumpApp(tester, haptics);
    await tester.tap(find.byIcon(AppIcons.history));
    await tester.pumpAndSettle();
    haptics.events.clear();

    await tester.tap(find.text(AppStrings.filterEdited));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);

    await tester.tap(find.byIcon(AppIcons.moreVertical).first);
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);

    await tester.tap(find.text(AppStrings.sortByOldest));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection', 'selection']);
  });

  testWidgets('premium plan selection fires selection once', (tester) async {
    final haptics = RecordingHaptics();
    await _pumpScreen(
      tester,
      haptics,
      Builder(
        builder: (context) {
          return ProviderScope(
            overrides: [
              planPricesSourceProvider.overrideWithValue(
                MockPlanPricesSource(delay: Duration.zero),
              ),
            ],
            child: const PremiumScreen(),
          );
        },
      ),
    );
    await tester.tap(find.text(AppStrings.planMonthly));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);
  });

  testWidgets('settings switches, theme, format and language fire selection', (
    tester,
  ) async {
    final haptics = RecordingHaptics();
    await _pumpScreen(
      tester,
      haptics,
      const Scaffold(body: SettingsScreen()),
    );

    await _tapVisible(tester, find.text(AppStrings.theme));
    await tester.tap(find.text(AppStrings.dark));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);
    haptics.events.clear();

    await _tapVisible(tester, find.text(AppStrings.defaultExportFormat));
    await tester.tap(find.text(AppStrings.formatPng));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);
    haptics.events.clear();

    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(AppStrings.language));
    await tester.tap(find.text(AppStrings.english).last);
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);
    haptics.events.clear();

    const switches = [
      AppStrings.preserveMetadata,
      AppStrings.removeGps,
      AppStrings.confirmOverwrite,
      AppStrings.hapticFeedback,
      AppStrings.keepScreenAwake,
    ];
    for (final label in switches) {
      final finder = find.text(label);
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(haptics.events.length, switches.indexOf(label) + 1, reason: label);
    }
    expect(haptics.events, everyElement('selection'));
  });

  testWidgets('editor tools, rotate, flip, undo and redo fire their events', (
    tester,
  ) async {
    final haptics = RecordingHaptics();
    await _pumpScreen(tester, haptics, const EditorScreen());

    await _tapVisible(tester, find.widgetWithText(ToolButton, 'Crop'));
    expect(haptics.events, ['selection']);

    await _tapVisible(tester, find.widgetWithText(AppPillChip, 'Rotate'));
    await _tapVisible(tester, find.widgetWithText(AppPillChip, 'Flip'));
    await _tapVisible(tester, find.byIcon(AppIcons.undo));
    await _tapVisible(tester, find.byIcon(AppIcons.redo));

    expect(haptics.events, [
      'selection',
      'light',
      'light',
      'light',
      'light',
    ]);
  });

  testWidgets('slider drag of 30 updates plus release fires one light', (
    tester,
  ) async {
    final haptics = RecordingHaptics();
    await _pumpScreen(tester, haptics, const EditorScreen());
    final slider = find.byType(Slider);
    final gesture = await tester.startGesture(tester.getCenter(slider));
    for (var i = 0; i < 30; i++) {
      await gesture.moveBy(const Offset(2, 0));
      await tester.pump();
    }
    expect(haptics.events, isEmpty);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(haptics.events, ['light']);
  });

  testWidgets('export format tab, Export press and Cancel fire their events', (
    tester,
  ) async {
    final haptics = RecordingHaptics();
    final source = StalledSource();
    addTearDown(source.controller.close);
    _setPhoneSize(tester);
    final container = settingsTestContainer(
      overrides: [
        hapticsServiceProvider.overrideWithValue(haptics),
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
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const PicCraftApp()),
    );
    await tester.pumpAndSettle();
    container.read(appRouterProvider).push('/export');
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.formatWebp));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection']);

    await tester.tap(
      find.widgetWithText(AppButton, AppStrings.exportImageTitle),
    );
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection', 'medium']);

    await tester.tap(find.text(AppStrings.processingCancel));
    await tester.pumpAndSettle();
    expect(haptics.events, ['selection', 'medium', 'light']);
  });

  testWidgets('Export Complete fires medium once per job even after rebuild', (
    tester,
  ) async {
    final haptics = RecordingHaptics();
    final source = StalledSource();
    addTearDown(source.controller.close);
    _setPhoneSize(tester);
    final container = settingsTestContainer(
      overrides: [
        hapticsServiceProvider.overrideWithValue(haptics),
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
    flow.setFormat(ExportFormat.jpg);
    flow.startJob();
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const PicCraftApp()),
    );
    await tester.pumpAndSettle();
    final router = container.read(appRouterProvider);
    router.push('/editor');
    await tester.pumpAndSettle();
    router.push('/export');
    await tester.pumpAndSettle();
    router.push('/export/complete');
    await tester.pumpAndSettle();

    expect(haptics.events.where((event) => event == 'medium').length, 1);

    tester.view.physicalSize = const Size(1236, 2600);
    await tester.pumpAndSettle();
    expect(haptics.events.where((event) => event == 'medium').length, 1);
  });
}
