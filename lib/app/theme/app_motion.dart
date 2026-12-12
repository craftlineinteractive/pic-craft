import '../../core/ui/material_export.dart';

/// Durations and curves from the design tokens.
abstract final class AppMotion {
  /// 100 ms for hover and color swaps.
  static const Duration stateChange = Duration(milliseconds: 100);

  /// 180 ms for panel swaps.
  static const Duration toolbarSwitch = Duration(milliseconds: 180);

  /// 240 ms for sheets and dialogs entering.
  static const Duration surfaceEnter = Duration(milliseconds: 240);

  /// 160 ms for surfaces leaving.
  static const Duration surfaceExit = Duration(milliseconds: 160);

  /// Ease out, used with [stateChange].
  static const Curve stateChangeCurve = Curves.easeOut;

  /// cubic-bezier(0.2, 0, 0, 1).
  static const Curve toolbarSwitchCurve = Cubic(0.2, 0, 0, 1);

  /// cubic-bezier(0.2, 0, 0, 1).
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);

  /// cubic-bezier(0.3, 0, 1, 1).
  static const Curve surfaceExitCurve = Cubic(0.3, 0, 1, 1);
}
