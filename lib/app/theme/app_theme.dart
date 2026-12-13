import '../../core/ui/material_export.dart';
import 'app_color_tokens.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';

/// Builds the light theme.
ThemeData buildLightTheme() => _build(AppColors.light, Brightness.light);

/// Builds the dark theme.
ThemeData buildDarkTheme() => _build(AppColors.dark, Brightness.dark);

ThemeData _build(AppColorTokens t, Brightness brightness) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.primary,
    onPrimary: t.onPrimary,
    primaryContainer: t.primaryContainer,
    onPrimaryContainer: t.onPrimaryContainer,
    secondary: t.secondary,
    onSecondary: t.onSecondary,
    tertiary: t.accent,
    onTertiary: t.onAccent,
    error: t.error,
    onError: t.onError,
    surface: t.surface,
    onSurface: t.onSurface,
    outline: t.outline,
    outlineVariant: t.outlineStrong,
    surfaceContainerHighest: t.surfaceSelected,
  );

  final textTheme = TextTheme(
    displayLarge: AppTypography.displayLg,
    headlineLarge: AppTypography.headlineLg,
    headlineMedium: AppTypography.headlineMd,
    headlineSmall: AppTypography.titleLg,
    titleLarge: AppTypography.titleLg,
    titleMedium: AppTypography.titleMd,
    titleSmall: AppTypography.labelLg,
    bodyLarge: AppTypography.bodyLg,
    bodyMedium: AppTypography.bodyMd,
    bodySmall: AppTypography.labelSm,
    labelLarge: AppTypography.labelLg,
    labelMedium: AppTypography.labelMd,
    labelSmall: AppTypography.labelSm,
  ).apply(bodyColor: t.onBackground, displayColor: t.onBackground);

  final sheetColor = brightness == Brightness.dark
      ? t.surfaceElevated
      : t.surface;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    canvasColor: t.background,
    fontFamily: AppTypography.fontFamily,
    textTheme: textTheme,
    extensions: [t],
    splashFactory: InkRipple.splashFactory,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.surfaceElevated,
      contentTextStyle: AppTypography.bodyMd.copyWith(
        color: t.onSurfaceElevated,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: t.outline),
      ),
      insetPadding: const EdgeInsets.all(16),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: sheetColor,
      modalBackgroundColor: sheetColor,
      surfaceTintColor: sheetColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      dragHandleColor: t.outlineStrong,
      dragHandleSize: const Size(40, 2),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: sheetColor,
      surfaceTintColor: sheetColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: t.outline),
      ),
      titleTextStyle: AppTypography.titleMd.copyWith(color: t.onSurface),
      contentTextStyle: AppTypography.bodyMd.copyWith(color: t.textSecondary),
    ),
    // The off track keeps a light fill, but its 1.5 dp outline uses the
    // secondary text color so the off state stays far from the surface
    // (7.4:1 in light, 4.6:1 in dark). The on track uses the accent (5.0:1).
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? t.onAccent : t.surface,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? t.accent
            : t.surfaceSelected,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? t.accent : t.textSecondary,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(1.5),
    ),
    dividerTheme: DividerThemeData(color: t.outline, thickness: 1, space: 1),
    splashColor: t.surfaceSelected,
    highlightColor: t.surfaceSelected,
  );
}
