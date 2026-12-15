import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/application/settings_controller.dart';

/// Haptic events used by the app.
abstract interface class HapticsService {
  /// Short selection tick.
  void selection();

  /// Light impact for editor actions and slider commits.
  void light();

  /// Medium impact for export actions.
  void medium();
}

/// System haptics gated by the Haptic Feedback setting at call time.
class SystemHapticsService implements HapticsService {
  /// Creates the service backed by [ref].
  SystemHapticsService(this._ref);

  final Ref _ref;

  bool get _enabled => _ref.read(settingsControllerProvider).haptics;

  @override
  void selection() {
    if (!_enabled) {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
  }

  @override
  void light() {
    if (!_enabled) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
  }

  @override
  void medium() {
    if (!_enabled) {
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
  }
}

/// Haptics service used by screens and controllers.
final hapticsServiceProvider = Provider<HapticsService>(
  (ref) => SystemHapticsService(ref),
);
