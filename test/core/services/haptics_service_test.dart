import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/core/services/haptics_service.dart';
import 'package:piccraft/features/settings/application/settings_controller.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';

import '../../support/settings_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> calls;

  setUp(() {
    calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            calls.add(call.arguments as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('maps selection, light and medium to HapticFeedback calls', () async {
    final container = settingsTestContainer();
    addTearDown(container.dispose);
    final service = container.read(hapticsServiceProvider);
    expect(service, isA<SystemHapticsService>());

    service.selection();
    service.light();
    service.medium();
    await Future<void>.delayed(Duration.zero);

    expect(calls, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
    ]);
  });

  test('disabled setting produces zero haptic calls', () async {
    final container = settingsTestContainer(
      initial: const SettingsValues(haptics: false),
    );
    addTearDown(container.dispose);
    final service = container.read(hapticsServiceProvider);

    service.selection();
    service.light();
    service.medium();
    await Future<void>.delayed(Duration.zero);

    expect(calls, isEmpty);
  });

  test('toggling the setting takes effect on the next event', () async {
    final container = settingsTestContainer();
    addTearDown(container.dispose);
    final service = container.read(hapticsServiceProvider);
    final controller = container.read(settingsControllerProvider.notifier);

    controller.setHaptics(false);
    service.selection();
    await Future<void>.delayed(Duration.zero);
    expect(calls, isEmpty);

    controller.setHaptics(true);
    service.selection();
    await Future<void>.delayed(Duration.zero);
    expect(calls, ['HapticFeedbackType.selectionClick']);

    controller.setHaptics(false);
    service.light();
    await Future<void>.delayed(Duration.zero);
    expect(calls, ['HapticFeedbackType.selectionClick']);
  });
}
