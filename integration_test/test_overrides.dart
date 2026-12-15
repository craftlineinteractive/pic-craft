import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:piccraft/features/settings/application/settings_providers.dart';
import 'package:piccraft/features/settings/data/non_persistent_settings_repository.dart';

/// In-memory Settings repository override for integration suites that do not
/// test persistence itself.
List<Override> memorySettingsOverrides() => [
  settingsRepositoryProvider.overrideWithValue(
    NonPersistentSettingsRepository(),
  ),
];
