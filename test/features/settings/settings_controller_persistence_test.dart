// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/state/theme_mode_provider.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/editor/domain/editor_edits.dart';
import 'package:piccraft/features/editor/domain/editor_session.dart';
import 'package:piccraft/features/export/application/export_flow_controller.dart';
import 'package:piccraft/features/export/domain/export_draft.dart';
import 'package:piccraft/features/export/domain/export_format.dart'
    as export_format;
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/application/settings_providers.dart';
import 'package:piccraft/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:piccraft/features/settings/domain/settings_codec.dart';
import 'package:piccraft/features/settings/domain/settings_keys.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/settings_test_support.dart';

ProviderContainer _container(RecordingSettingsRepository repo) =>
    ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every discrete setter persists only its changed key', () async {
    final cases =
        <(String, void Function(SettingsController), SettingsValues, String?)>[
          (
            'theme',
            (c) => c.setThemeMode(SettingsThemeMode.dark),
            const SettingsValues(themeMode: SettingsThemeMode.dark),
            SettingsKeys.themeMode,
          ),
          (
            'language',
            (c) => c.setLanguage('en'),
            const SettingsValues(),
            null,
          ),
          (
            'format',
            (c) => c.setExportFormat(ExportFormat.png),
            const SettingsValues(exportFormat: ExportFormat.png),
            SettingsKeys.defaultExportFormat,
          ),
          (
            'preserve',
            (c) => c.togglePreserveMetadata(),
            const SettingsValues(preserveMetadata: false),
            SettingsKeys.preserveMetadata,
          ),
          (
            'removeGps',
            (c) => c.toggleRemoveGps(),
            const SettingsValues(removeGps: true),
            SettingsKeys.removeGps,
          ),
          (
            'overwrite',
            (c) => c.toggleConfirmOverwrite(),
            const SettingsValues(confirmOverwrite: false),
            SettingsKeys.confirmOverwrite,
          ),
          (
            'haptics',
            (c) => c.toggleHaptics(),
            const SettingsValues(haptics: false),
            SettingsKeys.hapticsEnabled,
          ),
          (
            'awake',
            (c) => c.toggleKeepScreenAwake(),
            const SettingsValues(keepScreenAwake: false),
            SettingsKeys.keepScreenAwake,
          ),
        ];
    for (final (name, action, expected, key) in cases) {
      final repo = RecordingSettingsRepository();
      final container = _container(repo);
      final notifier = container.read(settingsControllerProvider.notifier);
      action(notifier);
      expect(
        container.read(settingsControllerProvider),
        expected,
        reason: name,
      );
      await Future<void>.delayed(Duration.zero);
      expect(repo.saves, hasLength(1), reason: name);
      final diff = SettingsCodec.changedKeys(
        const SettingsValues(),
        repo.saves.single,
      );
      expect(diff.keys.toList(), key == null ? isEmpty : [key], reason: name);
      container.dispose();
    }
  });

  test('20 quality updates in 200 ms persist once after 250 ms quiet', () {
    fakeAsync((async) {
      final repo = RecordingSettingsRepository();
      final container = _container(repo);
      final notifier = container.read(settingsControllerProvider.notifier);
      var last = 90;
      for (var i = 0; i < 20; i++) {
        async.elapse(const Duration(milliseconds: 10));
        last = 55 + (i % 10) * 5;
        notifier.setQuality(last);
      }
      async.elapse(const Duration(milliseconds: 200));
      async.flushMicrotasks();
      expect(repo.saves, isEmpty);
      async.elapse(const Duration(milliseconds: 49));
      async.flushMicrotasks();
      expect(repo.saves, isEmpty);
      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(repo.saves, hasLength(1));
      expect(repo.saves.single.quality, last);
      expect(container.read(settingsControllerProvider).quality, last);
      container.dispose();
      async.flushMicrotasks();
    });
  });

  test('flush saves a pending quality change immediately', () {
    fakeAsync((async) {
      final repo = RecordingSettingsRepository();
      final container = _container(repo);
      final notifier = container.read(settingsControllerProvider.notifier);
      notifier.setQuality(65);
      expect(repo.saves, isEmpty);
      var done = false;
      notifier.flush().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(repo.saves, hasLength(1));
      expect(repo.saves.single.quality, 65);
      expect(repo.flushCalls, 1);
      async.elapse(const Duration(milliseconds: 300));
      expect(repo.saves, hasLength(1));
      container.dispose();
      async.flushMicrotasks();
    });
  });

  test('theme change updates the derived provider in the same turn', () {
    final repo = RecordingSettingsRepository();
    final container = _container(repo);
    container.listen(themeModeProvider, (_, _) {});
    expect(container.read(themeModeProvider), ThemeMode.system);
    container
        .read(settingsControllerProvider.notifier)
        .setThemeMode(SettingsThemeMode.dark);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(
      container.read(settingsControllerProvider).themeMode,
      SettingsThemeMode.dark,
    );
    container.dispose();
  });

  test('a throwing repository leaves state correct and never throws', () async {
    final repo = RecordingSettingsRepository()
      ..throwOnSave = true
      ..throwOnFlush = true;
    final container = _container(repo);
    final notifier = container.read(settingsControllerProvider.notifier);
    notifier.toggleRemoveGps();
    expect(container.read(settingsControllerProvider).removeGps, isTrue);
    await Future<void>.delayed(Duration.zero);
    await expectLater(notifier.flush(), completes);
    notifier.setQuality(70);
    await expectLater(notifier.flush(), completes);
    expect(container.read(settingsControllerProvider).quality, 70);
    expect(container.read(settingsControllerProvider).removeGps, isTrue);
    container.dispose();
  });

  test('dispose flushes a dirty quality timer and cancels it', () {
    fakeAsync((async) {
      final repo = RecordingSettingsRepository();
      final container = _container(repo);
      container.read(settingsControllerProvider.notifier).setQuality(70);
      container.dispose();
      async.flushMicrotasks();
      expect(repo.saves, hasLength(1));
      expect(repo.saves.single.quality, 70);
      expect(repo.flushCalls, 1);
      async.elapse(const Duration(milliseconds: 300));
      expect(repo.saves, hasLength(1));
    });
  });

  test('export flow uses persisted PNG and quality 70 from storage', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final writer = await SharedPrefsSettingsRepository.open();
    await writer.save(
      const SettingsValues(quality: 70, exportFormat: ExportFormat.png),
    );
    await writer.flush();
    final reopened = await SharedPrefsSettingsRepository.open();
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(reopened)],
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
    expect(
      container.read(exportFlowControllerProvider).format,
      export_format.ExportFormat.png,
    );
    final job = flow.startJob()!;
    expect(job.infoLabel, 'PNG · 4000 × 3000 px · 14.4 MB');
    expect(job.estimatedBytes, 14400000);
    expect(container.read(settingsControllerProvider).quality, 70);
  });
}
