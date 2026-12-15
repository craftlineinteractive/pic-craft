import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/non_persistent_settings_repository.dart';
import '../data/settings_repository.dart';
import '../data/shared_prefs_settings_repository.dart';

/// Storage repository of Settings. Must be overridden at startup or in tests.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw StateError(
    'settingsRepositoryProvider must be overridden with an opened repository.',
  );
});

/// Opens persistent Settings, or returns an in-memory fallback on failure.
Future<SettingsRepository> openSettingsRepository({
  SettingsStore? store,
}) async {
  try {
    return await SharedPrefsSettingsRepository.open(store: store);
  } catch (error) {
    developer.log(
      'Settings storage failed; starting with defaults.',
      name: 'piccraft.settings',
      error: error,
    );
    return NonPersistentSettingsRepository();
  }
}
