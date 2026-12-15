import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Enables and releases the screen wakelock.
abstract interface class KeepAwakeService {
  /// Keeps the screen on.
  Future<void> enable();

  /// Releases the screen wakelock.
  Future<void> disable();
}

/// Real keep-awake service backed by wakelock_plus.
class WakelockKeepAwakeService implements KeepAwakeService {
  /// Creates the service.
  const WakelockKeepAwakeService();

  @override
  Future<void> enable() => WakelockPlus.enable();

  @override
  Future<void> disable() => WakelockPlus.disable();
}

/// Screen wakelock service used by the processing screen.
final keepAwakeServiceProvider = Provider<KeepAwakeService>(
  (ref) => const WakelockKeepAwakeService(),
);
