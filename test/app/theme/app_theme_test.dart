import 'package:flutter_test/flutter_test.dart';
import 'package:piccraft/app/theme/app_color_tokens.dart';
import 'package:piccraft/app/theme/app_colors.dart';
import 'package:piccraft/app/theme/app_theme.dart';
import 'package:piccraft/core/ui/material_export.dart';

void main() {
  test('light theme builds with all tokens', () {
    final theme = buildLightTheme();
    expect(theme.brightness, Brightness.light);
    final tokens = theme.extension<AppColorTokens>();
    expect(tokens, isNotNull);
    final values = <Color>[
      tokens!.primary,
      tokens.onPrimary,
      tokens.primaryContainer,
      tokens.onPrimaryContainer,
      tokens.secondary,
      tokens.onSecondary,
      tokens.accent,
      tokens.onAccent,
      tokens.background,
      tokens.onBackground,
      tokens.surface,
      tokens.onSurface,
      tokens.surfaceSecondary,
      tokens.onSurfaceSecondary,
      tokens.surfaceElevated,
      tokens.onSurfaceElevated,
      tokens.surfaceSelected,
      tokens.onSurfaceSelected,
      tokens.outline,
      tokens.outlineStrong,
      tokens.textSecondary,
      tokens.textDisabled,
      tokens.success,
      tokens.onSuccess,
      tokens.warning,
      tokens.onWarning,
      tokens.error,
      tokens.onError,
    ];
    expect(values.length, 28);
    expect(values.every((color) => color.a == 1), isTrue);
    expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);
  });

  test('dark theme builds with all tokens', () {
    final theme = buildDarkTheme();
    expect(theme.brightness, Brightness.dark);
    final tokens = theme.extension<AppColorTokens>();
    expect(tokens, isNotNull);
    expect(tokens!.primary, AppColors.darkPrimary);
    expect(tokens.background, AppColors.darkBackground);
  });

  test('token values match the design specification', () {
    expect(AppColors.lightPrimary, const Color(0xFF111111));
    expect(AppColors.lightBackground, const Color(0xFFFAFAFA));
    expect(AppColors.lightOutline, const Color(0xFFE4E4E7));
    expect(AppColors.darkBackground, const Color(0xFF121212));
    expect(AppColors.darkAccent, const Color(0xFFF59E0B));
  });
}
