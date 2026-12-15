import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/core/services/keep_awake_service.dart';
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

class _RecordingWakelock extends WakelockPlusPlatformInterface {
  final List<bool> toggles = [];

  @override
  Future<void> toggle({required bool enable}) async {
    toggles.add(enable);
  }

  @override
  Future<bool> get enabled async => toggles.isNotEmpty && toggles.last;
}

void main() {
  test('WakelockKeepAwakeService enables and disables the wakelock', () async {
    final previous = WakelockPlusPlatformInterface.instance;
    final platform = _RecordingWakelock();
    WakelockPlusPlatformInterface.instance = platform;
    addTearDown(() => WakelockPlusPlatformInterface.instance = previous);

    const service = WakelockKeepAwakeService();
    await service.enable();
    await service.disable();

    expect(platform.toggles, [true, false]);
  });
}
