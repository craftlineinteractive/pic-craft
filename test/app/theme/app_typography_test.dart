import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_typography.dart';
import 'package:piccraft/core/ui/material_export.dart';

void main() {
  test('every type style declares a matching font weight variation', () {
    final styles = <String, TextStyle>{
      'displayLg': AppTypography.displayLg,
      'headlineLg': AppTypography.headlineLg,
      'headlineMd': AppTypography.headlineMd,
      'titleLg': AppTypography.titleLg,
      'titleMd': AppTypography.titleMd,
      'bodyLg': AppTypography.bodyLg,
      'bodyMd': AppTypography.bodyMd,
      'labelLg': AppTypography.labelLg,
      'labelMd': AppTypography.labelMd,
      'labelSm': AppTypography.labelSm,
      'tabularMd': AppTypography.tabularMd,
      'tabularSm': AppTypography.tabularSm,
      'monoSm': AppTypography.monoSm,
    };

    expect(styles, hasLength(13));
    styles.forEach((name, style) {
      final weight = style.fontWeight!.value.toDouble();
      final variation = style.fontVariations?.single;
      expect(variation, isNotNull, reason: '$name has no font variation');
      expect(variation!.axis, 'wght', reason: '$name uses a wrong axis');
      expect(variation.value, weight, reason: '$name weight mismatch');
    });
  });
}
