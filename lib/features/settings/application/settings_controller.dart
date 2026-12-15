import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings_values.dart';

/// In-memory settings. Nothing is persisted in the UI phase.
class SettingsController extends Notifier<SettingsValues> {
  @override
  SettingsValues build() => const SettingsValues();

  /// Sets the default image quality.
  void setQuality(int quality) => state = state.copyWith(quality: quality);

  /// Sets the default export format.
  void setExportFormat(ExportFormat format) =>
      state = state.copyWith(exportFormat: format);

  /// Toggles metadata preservation.
  void setPreserveMetadata(bool value) =>
      state = state.copyWith(preserveMetadata: value);

  /// Toggles GPS removal.
  void setRemoveGps(bool value) => state = state.copyWith(removeGps: value);

  /// Toggles the overwrite confirmation.
  void setConfirmOverwrite(bool value) =>
      state = state.copyWith(confirmOverwrite: value);

  /// Toggles haptic feedback.
  void setHaptics(bool value) => state = state.copyWith(haptics: value);

  /// Toggles keeping the screen awake.
  void setKeepScreenAwake(bool value) =>
      state = state.copyWith(keepScreenAwake: value);

  /// Sets the interface language code.
  void setLanguage(String languageCode) =>
      state = state.copyWith(languageCode: languageCode);
}

/// The settings values.
final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsValues>(
      SettingsController.new,
    );
