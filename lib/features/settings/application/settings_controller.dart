import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_repository.dart';
import '../domain/settings_codec.dart';
import '../domain/settings_values.dart';
import 'settings_providers.dart';

/// Settings state and its persistence. The single source of truth.
class SettingsController extends Notifier<SettingsValues> {
  /// Delay before a quality change is persisted.
  static const Duration qualityDebounce = Duration(milliseconds: 250);

  late SettingsRepository _repository;
  late SettingsValues _latest;
  Timer? _qualityTimer;
  bool _qualityDirty = false;

  @override
  SettingsValues build() {
    _repository = ref.read(settingsRepositoryProvider);
    final initial = _repository.load();
    _latest = initial;
    ref.onDispose(() {
      _qualityTimer?.cancel();
      _qualityTimer = null;
      if (_qualityDirty) {
        _qualityDirty = false;
        unawaited(_saveAndFlush());
      }
    });
    return initial;
  }

  /// Sets the app theme.
  void setThemeMode(SettingsThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  /// Sets the language code.
  void setLanguage(String languageCode) =>
      _update(state.copyWith(languageCode: languageCode));

  /// Sets the default image quality and saves after a short quiet period.
  void setQuality(int quality) {
    final next = state.copyWith(
      quality: SettingsCodec.normalizeQuality(quality),
    );
    state = next;
    _latest = next;
    _qualityDirty = true;
    _qualityTimer?.cancel();
    _qualityTimer = Timer(qualityDebounce, () {
      _qualityTimer = null;
      _qualityDirty = false;
      unawaited(_persist(_latest));
    });
  }

  /// Sets the default export format.
  void setExportFormat(ExportFormat format) =>
      _update(state.copyWith(exportFormat: format));

  /// Sets metadata preservation.
  void setPreserveMetadata(bool value) =>
      _update(state.copyWith(preserveMetadata: value));

  /// Flips metadata preservation.
  void togglePreserveMetadata() => setPreserveMetadata(!state.preserveMetadata);

  /// Sets GPS removal.
  void setRemoveGps(bool value) => _update(state.copyWith(removeGps: value));

  /// Flips GPS removal.
  void toggleRemoveGps() => setRemoveGps(!state.removeGps);

  /// Sets overwrite confirmation.
  void setConfirmOverwrite(bool value) =>
      _update(state.copyWith(confirmOverwrite: value));

  /// Flips overwrite confirmation.
  void toggleConfirmOverwrite() => setConfirmOverwrite(!state.confirmOverwrite);

  /// Sets haptic feedback.
  void setHaptics(bool value) => _update(state.copyWith(haptics: value));

  /// Flips haptic feedback.
  void toggleHaptics() => setHaptics(!state.haptics);

  /// Sets keep screen awake.
  void setKeepScreenAwake(bool value) =>
      _update(state.copyWith(keepScreenAwake: value));

  /// Flips keep screen awake.
  void toggleKeepScreenAwake() => setKeepScreenAwake(!state.keepScreenAwake);

  /// Saves a pending quality change now and flushes pending writes.
  Future<void> flush() async {
    _qualityTimer?.cancel();
    _qualityTimer = null;
    if (_qualityDirty) {
      _qualityDirty = false;
      await _persist(_latest);
    }
    try {
      await _repository.flush();
    } catch (error) {
      developer.log(
        'Settings flush failed.',
        name: 'piccraft.settings',
        error: error,
      );
    }
  }

  void _update(SettingsValues next) {
    state = next;
    _latest = next;
    unawaited(_persist(next));
  }

  Future<void> _persist(SettingsValues values) async {
    try {
      await _repository.save(values);
    } catch (error) {
      developer.log(
        'Settings save failed.',
        name: 'piccraft.settings',
        error: error,
      );
    }
  }

  Future<void> _saveAndFlush() async {
    await _persist(_latest);
    try {
      await _repository.flush();
    } catch (error) {
      developer.log(
        'Settings flush failed.',
        name: 'piccraft.settings',
        error: error,
      );
    }
  }
}

/// The settings values.
final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsValues>(
      SettingsController.new,
    );
