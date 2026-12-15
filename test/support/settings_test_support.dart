import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:piccraft/features/settings/application/settings_providers.dart';
import 'package:piccraft/features/settings/data/non_persistent_settings_repository.dart';
import 'package:piccraft/features/settings/data/settings_repository.dart';
import 'package:piccraft/features/settings/domain/settings_values.dart';

/// Override list that gives tests an in-memory Settings repository.
List<Override> settingsTestOverrides([
  SettingsValues initial = const SettingsValues(),
]) {
  return [
    settingsRepositoryProvider.overrideWithValue(
      NonPersistentSettingsRepository(initial),
    ),
  ];
}

/// Recording repository for controller and lifecycle tests.
class RecordingSettingsRepository implements SettingsRepository {
  /// Creates a repository starting from [values].
  RecordingSettingsRepository([this.values = const SettingsValues()]);

  /// Last saved values.
  SettingsValues values;

  /// Values passed to save, in call order.
  final List<SettingsValues> saves = [];

  /// Number of flush calls.
  int flushCalls = 0;

  /// Makes save throw when true.
  bool throwOnSave = false;

  /// Makes flush throw when true.
  bool throwOnFlush = false;

  @override
  SettingsValues load() => values;

  @override
  Future<void> save(SettingsValues next) async {
    saves.add(next);
    if (throwOnSave) {
      throw StateError('save failed');
    }
    values = next;
  }

  @override
  Future<void> flush() async {
    flushCalls++;
    if (throwOnFlush) {
      throw StateError('flush failed');
    }
  }
}

/// Creates a container with an in-memory Settings repository.
ProviderContainer settingsTestContainer({
  List<Override> overrides = const [],
  SettingsValues initial = const SettingsValues(),
}) {
  return ProviderContainer(
    overrides: [...settingsTestOverrides(initial), ...overrides],
  );
}
