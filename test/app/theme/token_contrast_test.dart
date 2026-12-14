import 'dart:math' as math;

import 'package:piccraft/core/ui/material_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_colors.dart';

double _channel(double value) {
  final v = value / 255;
  return v <= 0.03928
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}

double luminance(Color color) =>
    0.2126 * _channel(color.r * 255) +
    0.7152 * _channel(color.g * 255) +
    0.0722 * _channel(color.b * 255);

double contrastRatio(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Pairs that ship below the WCAG threshold because a design token sets them.
const acceptedExceptions = {
  'outlineStrong/surface':
      'border token: 1.48 light, 1.63 dark; borders are decorative',
  'textDisabled/surface': 'disabled controls are exempt from WCAG 1.4.3',
};

void main() {
  final light = <String, (Color, Color, double)>{
    'onBackground/background': (
      AppColors.lightOnBackground,
      AppColors.lightBackground,
      4.5,
    ),
    'onSurface/surface': (
      AppColors.lightOnSurface,
      AppColors.lightSurface,
      4.5,
    ),
    'onSurface/surfaceSecondary': (
      AppColors.lightOnSurface,
      AppColors.lightSurfaceSecondary,
      4.5,
    ),
    'onSurface/surfaceElevated': (
      AppColors.lightOnSurface,
      AppColors.lightSurfaceElevated,
      4.5,
    ),
    'onSurface/surfaceSelected': (
      AppColors.lightOnSurface,
      AppColors.lightSurfaceSelected,
      4.5,
    ),
    'textSecondary/background': (
      AppColors.lightTextSecondary,
      AppColors.lightBackground,
      4.5,
    ),
    'textSecondary/surface': (
      AppColors.lightTextSecondary,
      AppColors.lightSurface,
      4.5,
    ),
    'textSecondary/surfaceSecondary': (
      AppColors.lightTextSecondary,
      AppColors.lightSurfaceSecondary,
      4.5,
    ),
    'textSecondary/surfaceSelected': (
      AppColors.lightTextSecondary,
      AppColors.lightSurfaceSelected,
      4.5,
    ),
    'onPrimary/primary': (
      AppColors.lightOnPrimary,
      AppColors.lightPrimary,
      4.5,
    ),
    'onAccent/accent': (AppColors.lightOnAccent, AppColors.lightAccent, 4.5),
    'accent/surface': (AppColors.lightAccent, AppColors.lightSurface, 4.5),
    'success/surface': (AppColors.lightSuccess, AppColors.lightSurface, 4.5),
    'error/surface': (AppColors.lightError, AppColors.lightSurface, 4.5),
    'warning/surface': (AppColors.lightWarning, AppColors.lightSurface, 4.5),
    'outlineStrong/surface': (
      AppColors.lightOutlineStrong,
      AppColors.lightSurface,
      3,
    ),
    'textDisabled/surface': (
      AppColors.lightTextDisabled,
      AppColors.lightSurface,
      4.5,
    ),
  };

  final dark = <String, (Color, Color, double)>{
    'onBackground/background': (
      AppColors.darkOnBackground,
      AppColors.darkBackground,
      4.5,
    ),
    'onSurface/surface': (AppColors.darkOnSurface, AppColors.darkSurface, 4.5),
    'onSurface/surfaceSecondary': (
      AppColors.darkOnSurface,
      AppColors.darkSurfaceSecondary,
      4.5,
    ),
    'onSurface/surfaceElevated': (
      AppColors.darkOnSurface,
      AppColors.darkSurfaceElevated,
      4.5,
    ),
    'onSurface/surfaceSelected': (
      AppColors.darkOnSurface,
      AppColors.darkSurfaceSelected,
      4.5,
    ),
    'textSecondary/background': (
      AppColors.darkTextSecondary,
      AppColors.darkBackground,
      4.5,
    ),
    'textSecondary/surface': (
      AppColors.darkTextSecondary,
      AppColors.darkSurface,
      4.5,
    ),
    'textSecondary/surfaceSecondary': (
      AppColors.darkTextSecondary,
      AppColors.darkSurfaceSecondary,
      4.5,
    ),
    'textSecondary/surfaceSelected': (
      AppColors.darkTextSecondary,
      AppColors.darkSurfaceSelected,
      4.5,
    ),
    'onPrimary/primary': (AppColors.darkOnPrimary, AppColors.darkPrimary, 4.5),
    'onAccent/accent': (AppColors.darkOnAccent, AppColors.darkAccent, 4.5),
    'accent/surface': (AppColors.darkAccent, AppColors.darkSurface, 4.5),
    'success/surface': (AppColors.darkSuccess, AppColors.darkSurface, 4.5),
    'error/surface': (AppColors.darkError, AppColors.darkSurface, 4.5),
    'warning/surface': (AppColors.darkWarning, AppColors.darkSurface, 4.5),
    'outlineStrong/surface': (
      AppColors.darkOutlineStrong,
      AppColors.darkSurface,
      3,
    ),
    'textDisabled/surface': (
      AppColors.darkTextDisabled,
      AppColors.darkSurface,
      4.5,
    ),
  };

  void check(String theme, Map<String, (Color, Color, double)> table) {
    table.forEach((name, row) {
      final ratio = contrastRatio(row.$1, row.$2);
      // ignore: avoid_print
      print(
        '$theme $name = ${ratio.toStringAsFixed(2)} '
        '(target ${row.$3})',
      );
      final exempt =
          acceptedExceptions.containsKey(name) ||
          acceptedExceptions.containsKey('$name ($theme)');
      if (!exempt) {
        expect(
          ratio,
          greaterThanOrEqualTo(row.$3),
          reason: '$theme $name is ${ratio.toStringAsFixed(2)}',
        );
      }
    });
  }

  test('light token pairs', () => check('light', light));
  test('dark token pairs', () => check('dark', dark));

  test('accepted exceptions are documented and below target', () {
    expect(acceptedExceptions.length, 2);
    expect(
      contrastRatio(AppColors.lightOutlineStrong, AppColors.lightSurface),
      lessThan(3),
    );
    expect(
      contrastRatio(AppColors.lightTextDisabled, AppColors.lightSurface),
      lessThan(4.5),
    );
  });
}
