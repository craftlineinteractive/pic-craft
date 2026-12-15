import '../../core/ui/material_export.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/application/settings_controller.dart';
import '../../features/settings/domain/settings_values.dart';

/// Maps stored theme choices to Flutter's [ThemeMode].
ThemeMode themeModeForSettings(SettingsThemeMode mode) => switch (mode) {
  SettingsThemeMode.system => ThemeMode.system,
  SettingsThemeMode.light => ThemeMode.light,
  SettingsThemeMode.dark => ThemeMode.dark,
};

/// Maps Flutter's [ThemeMode] to a stored theme choice.
SettingsThemeMode settingsThemeModeFor(ThemeMode mode) => switch (mode) {
  ThemeMode.system => SettingsThemeMode.system,
  ThemeMode.light => SettingsThemeMode.light,
  ThemeMode.dark => SettingsThemeMode.dark,
};

/// The app theme mode, derived from the settings controller.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(
    settingsControllerProvider.select((values) => values.themeMode),
  );
  return themeModeForSettings(mode);
});
