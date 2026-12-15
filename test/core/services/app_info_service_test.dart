import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/constants/app_strings.dart';
import 'package:piccraft/core/services/app_info_service.dart';
import 'package:piccraft/core/ui/material_export.dart';
import 'package:piccraft/features/settings/presentation/screens/settings_screen.dart';

import '../../support/settings_test_support.dart';

class _FakeAppInfo implements AppInfoService {
  _FakeAppInfo(this.version, {this.error});

  final String version;
  final Object? error;

  @override
  Future<String> versionName() async {
    if (error != null) {
      throw error!;
    }
    return version;
  }
}

class _NeverAppInfo implements AppInfoService {
  @override
  Future<String> versionName() => Completer<String>().future;
}

void main() {
  test('normal lookup returns the version name', () async {
    final version = await loadAppVersion(service: _FakeAppInfo('2.3.4'));
    expect(version, '2.3.4');
  });

  test('failing lookup falls back to Unknown', () async {
    final version = await loadAppVersion(
      service: _FakeAppInfo('', error: StateError('missing')),
    );
    expect(version, unknownAppVersion);
    expect(version, 'Unknown');
  });

  test('empty version falls back to Unknown', () async {
    final version = await loadAppVersion(service: _FakeAppInfo('  '));
    expect(version, unknownAppVersion);
  });

  test('slow lookup times out to Unknown without waiting for real time', () {
    fakeAsync((async) {
      String? result;
      loadAppVersion(
        service: _NeverAppInfo(),
        timeout: const Duration(seconds: 2),
      ).then((value) => result = value);
      async.elapse(const Duration(seconds: 2));
      async.flushMicrotasks();
      expect(result, unknownAppVersion);
    });
  });

  testWidgets('Settings About row and footer show the preloaded version', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1236, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final version = await loadAppVersion(service: _FakeAppInfo('9.8.7'));
    final container = ProviderContainer(
      overrides: [
        ...settingsTestOverrides(),
        appVersionProvider.overrideWithValue(version),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildLightTheme(),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('9.8.7'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('9.8.7'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(AppStrings.versionLineOf('9.8.7')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Version 9.8.7'), findsOneWidget);
  });

  testWidgets('default provider shows Unknown when lookup did not run', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1236, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: settingsTestOverrides(),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildLightTheme(),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(AppStrings.versionLineOf('Unknown')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Version Unknown'), findsOneWidget);
  });
}
