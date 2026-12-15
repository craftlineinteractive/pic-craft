import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/app.dart';
import 'package:piccraft/app/state/theme_mode_provider.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/application/settings_lifecycle_flusher.dart';
import 'package:piccraft/features/settings/application/settings_providers.dart';
import 'package:piccraft/features/settings/data/non_persistent_settings_repository.dart';
import 'package:piccraft/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/settings_test_support.dart';

class _FailingReadStore implements SettingsStore {
  @override
  Future<Map<String, Object?>> readAll() async {
    throw StateError('storage unavailable');
  }

  @override
  Future<void> write(Map<String, Object?> values) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('preloaded dark theme is on the first frame only', (
    tester,
  ) async {
    final repo = NonPersistentSettingsRepository(
      const SettingsValues(themeMode: SettingsThemeMode.dark),
    );
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final seen = <ThemeMode?>[];
    void record(Duration _) {
      final finder = find.byType(MaterialApp);
      if (finder.evaluate().isNotEmpty) {
        seen.add(tester.widget<MaterialApp>(finder).themeMode);
      }
      if (seen.length < 6) {
        tester.binding.addPostFrameCallback(record);
      }
    }

    tester.binding.addPostFrameCallback(record);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    expect(seen.first, ThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
      Brightness.dark,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(seen, isNotEmpty);
    expect(
      seen.every((mode) => mode == ThemeMode.dark),
      isTrue,
      reason: '$seen',
    );
  });

  testWidgets('an empty store starts with the system theme', (tester) async {
    final repo = await SharedPrefsSettingsRepository.open();
    expect(repo.load(), const SettingsValues());
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('storage failure falls back to defaults and memory settings', (
    tester,
  ) async {
    final repo = await openSettingsRepository(store: _FailingReadStore());
    expect(repo, isA<NonPersistentSettingsRepository>());
    expect(repo.load(), const SettingsValues());
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final notifier = container.read(settingsControllerProvider.notifier);
    notifier.toggleRemoveGps();
    await notifier.flush();
    expect(container.read(settingsControllerProvider).removeGps, isTrue);
    expect(
      container.read(settingsControllerProvider).themeMode,
      SettingsThemeMode.system,
    );
  });

  testWidgets('lifecycle inactive, paused and detached flush pending work', (
    tester,
  ) async {
    final repo = RecordingSettingsRepository();
    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(() {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      container.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PicCraftApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SettingsLifecycleFlusher), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(MaterialApp),
        matching: find.byType(SettingsLifecycleFlusher),
      ),
      findsOneWidget,
    );
    final notifier = container.read(settingsControllerProvider.notifier);
    notifier.setQuality(65);
    var flushes = repo.flushCalls;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.paused,
      AppLifecycleState.detached,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
      expect(repo.flushCalls, greaterThan(flushes), reason: '$state');
      flushes = repo.flushCalls;
    }
    expect(repo.saves.any((values) => values.quality == 65), isTrue);
  });
}
