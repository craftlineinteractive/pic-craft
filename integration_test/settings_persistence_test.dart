import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/application/settings_providers.dart';
import 'package:piccraft/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:piccraft/features/settings/domain/settings_keys.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _allKeys = {
  SettingsKeys.schemaVersion,
  SettingsKeys.themeMode,
  SettingsKeys.languageCode,
  SettingsKeys.defaultQuality,
  SettingsKeys.defaultExportFormat,
  SettingsKeys.preserveMetadata,
  SettingsKeys.removeGps,
  SettingsKeys.confirmOverwrite,
  SettingsKeys.hapticsEnabled,
  SettingsKeys.keepScreenAwake,
};

Future<void> _cleanup() async {
  await SharedPreferencesAsync().clear(allowList: _allKeys);
}

class _RunningApp {
  _RunningApp(this.container, this.repository);

  final ProviderContainer container;
  final SharedPrefsSettingsRepository repository;
}

Future<_RunningApp> _start(WidgetTester tester) async {
  final repository = await SharedPrefsSettingsRepository.open();
  final container = ProviderContainer(
    overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PicCraftApp()),
  );
  return _RunningApp(container, repository);
}

Future<void> _stop(WidgetTester tester, ProviderContainer container) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  container.dispose();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(_cleanup);
  tearDown(_cleanup);

  testWidgets('settings persist across in-process restarts and bad data', (
    tester,
  ) async {
    const expected = SettingsValues(
      quality: 70,
      exportFormat: ExportFormat.png,
      preserveMetadata: true,
      removeGps: true,
      confirmOverwrite: false,
      haptics: false,
      keepScreenAwake: true,
      languageCode: 'en',
      themeMode: SettingsThemeMode.dark,
    );

    // a) Set values, flush, then restart in-process.
    final first = await _start(tester);
    await tester.pumpAndSettle();
    final controller = first.container.read(
      settingsControllerProvider.notifier,
    );
    controller
      ..setThemeMode(SettingsThemeMode.dark)
      ..setQuality(70)
      ..setExportFormat(ExportFormat.png)
      ..toggleHaptics()
      ..toggleRemoveGps()
      ..toggleConfirmOverwrite();
    await controller.flush();
    await tester.pumpAndSettle();
    expect(first.container.read(settingsControllerProvider), expected);
    await _stop(tester, first.container);

    final reopened = await SharedPrefsSettingsRepository.open();
    final second = _RunningApp(
      ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(reopened)],
      ),
      reopened,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: second.container,
        child: const PicCraftApp(),
      ),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
    expect(second.container.read(settingsControllerProvider), expected);
    await tester.pumpAndSettle();
    await _stop(tester, second.container);

    // b) Corrupt values written directly through the same storage API.
    final prefs = SharedPreferencesAsync();
    await prefs.setString(SettingsKeys.defaultQuality, 'high');
    await prefs.setString(SettingsKeys.themeMode, 'neon');
    await prefs.setString(SettingsKeys.defaultExportFormat, 'png');
    await prefs.setBool(SettingsKeys.removeGps, true);
    await prefs.setBool(SettingsKeys.preserveMetadata, false);
    await prefs.setBool(SettingsKeys.confirmOverwrite, false);
    await prefs.setBool(SettingsKeys.hapticsEnabled, false);
    await prefs.setBool(SettingsKeys.keepScreenAwake, false);
    await prefs.setString(SettingsKeys.languageCode, 'en');
    final corrupt = (await SharedPrefsSettingsRepository.open()).load();
    expect(corrupt.quality, 90);
    expect(corrupt.themeMode, SettingsThemeMode.system);
    expect(corrupt.exportFormat, ExportFormat.png);
    expect(corrupt.removeGps, isTrue);
    expect(corrupt.preserveMetadata, isFalse);
    expect(corrupt.confirmOverwrite, isFalse);
    expect(corrupt.haptics, isFalse);
    expect(corrupt.keepScreenAwake, isFalse);

    await prefs.setInt(SettingsKeys.defaultQuality, 999);
    final outOfRange = (await SharedPrefsSettingsRepository.open()).load();
    expect(outOfRange.quality, 100);
    expect(outOfRange.themeMode, SettingsThemeMode.system);
    expect(outOfRange.exportFormat, ExportFormat.png);

    // c) Stress: rapid theme toggles and quality changes keep the last values.
    await _cleanup();
    final stress = await _start(tester);
    await tester.pumpAndSettle();
    final stressController = stress.container.read(
      settingsControllerProvider.notifier,
    );
    for (var i = 0; i < 20; i++) {
      stressController.setThemeMode(
        i.isEven ? SettingsThemeMode.light : SettingsThemeMode.dark,
      );
    }
    for (var i = 0; i < 10; i++) {
      stressController.setQuality(55 + i * 5);
    }
    await stressController.flush();
    await tester.pumpAndSettle();
    expect(
      stress.container.read(settingsControllerProvider).themeMode,
      SettingsThemeMode.dark,
    );
    expect(stress.container.read(settingsControllerProvider).quality, 100);
    await _stop(tester, stress.container);

    final afterStress = (await SharedPrefsSettingsRepository.open()).load();
    expect(afterStress.themeMode, SettingsThemeMode.dark);
    expect(afterStress.quality, 100);

    // d) Reset the keys used by this test.
    await _cleanup();
    expect(
      (await SharedPrefsSettingsRepository.open()).load(),
      const SettingsValues(),
    );
  });
}
