import '../../core/ui/material_export.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the active theme mode in memory.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Sets the theme mode.
  void setMode(ThemeMode mode) => state = mode;
}

/// The app theme mode.
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
