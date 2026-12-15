import 'dart:math' as math;

import 'package:piccraft/core/ui/material_export.dart';

double _channel(double value) {
  final v = value / 255;
  return v <= 0.03928
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
}

/// WCAG relative luminance of [color].
double luminance(Color color) =>
    0.2126 * _channel(color.r * 255) +
    0.7152 * _channel(color.g * 255) +
    0.0722 * _channel(color.b * 255);

/// WCAG contrast ratio between two opaque colors.
double contrastRatio(Color a, Color b) {
  final la = luminance(a);
  final lb = luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}
