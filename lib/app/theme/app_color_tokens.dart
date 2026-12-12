import '../../core/ui/material_export.dart';

/// Every design token that is not part of [ColorScheme], exposed through the
/// theme so widgets never hold a raw color.
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  /// Creates the token set.
  const AppColorTokens({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceSecondary,
    required this.onSurfaceSecondary,
    required this.surfaceElevated,
    required this.onSurfaceElevated,
    required this.surfaceSelected,
    required this.onSurfaceSelected,
    required this.outline,
    required this.outlineStrong,
    required this.textSecondary,
    required this.textDisabled,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
  });

  /// Primary action color.
  final Color primary;

  /// Text and icon color on [primary].
  final Color onPrimary;

  /// Tonal primary container.
  final Color primaryContainer;

  /// Text and icon color on [primaryContainer].
  final Color onPrimaryContainer;

  /// Secondary container color.
  final Color secondary;

  /// Text and icon color on [secondary].
  final Color onSecondary;

  /// Accent used for PRO marks and highlights.
  final Color accent;

  /// Text and icon color on [accent].
  final Color onAccent;

  /// Page background.
  final Color background;

  /// Text and icon color on [background].
  final Color onBackground;

  /// Card and bar surface.
  final Color surface;

  /// Text and icon color on [surface].
  final Color onSurface;

  /// Recessed surface for inputs and quiet cards.
  final Color surfaceSecondary;

  /// Text and icon color on [surfaceSecondary].
  final Color onSurfaceSecondary;

  /// Raised surface for sheets and selected cards.
  final Color surfaceElevated;

  /// Text and icon color on [surfaceElevated].
  final Color onSurfaceElevated;

  /// Selected state fill.
  final Color surfaceSelected;

  /// Text and icon color on [surfaceSelected].
  final Color onSurfaceSelected;

  /// Default border and divider color.
  final Color outline;

  /// Stronger border color.
  final Color outlineStrong;

  /// Secondary text color.
  final Color textSecondary;

  /// Disabled text color.
  final Color textDisabled;

  /// Success color.
  final Color success;

  /// Text and icon color on [success].
  final Color onSuccess;

  /// Warning color.
  final Color warning;

  /// Text and icon color on [warning].
  final Color onWarning;

  /// Error color.
  final Color error;

  /// Text and icon color on [error].
  final Color onError;

  @override
  AppColorTokens copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? surfaceSecondary,
    Color? onSurfaceSecondary,
    Color? surfaceElevated,
    Color? onSurfaceElevated,
    Color? surfaceSelected,
    Color? onSurfaceSelected,
    Color? outline,
    Color? outlineStrong,
    Color? textSecondary,
    Color? textDisabled,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? error,
    Color? onError,
  }) {
    return AppColorTokens(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      onSurfaceSecondary: onSurfaceSecondary ?? this.onSurfaceSecondary,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      onSurfaceElevated: onSurfaceElevated ?? this.onSurfaceElevated,
      surfaceSelected: surfaceSelected ?? this.surfaceSelected,
      onSurfaceSelected: onSurfaceSelected ?? this.onSurfaceSelected,
      outline: outline ?? this.outline,
      outlineStrong: outlineStrong ?? this.outlineStrong,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) {
      return this;
    }
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColorTokens(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      onPrimaryContainer: mix(onPrimaryContainer, other.onPrimaryContainer),
      secondary: mix(secondary, other.secondary),
      onSecondary: mix(onSecondary, other.onSecondary),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      background: mix(background, other.background),
      onBackground: mix(onBackground, other.onBackground),
      surface: mix(surface, other.surface),
      onSurface: mix(onSurface, other.onSurface),
      surfaceSecondary: mix(surfaceSecondary, other.surfaceSecondary),
      onSurfaceSecondary: mix(onSurfaceSecondary, other.onSurfaceSecondary),
      surfaceElevated: mix(surfaceElevated, other.surfaceElevated),
      onSurfaceElevated: mix(onSurfaceElevated, other.onSurfaceElevated),
      surfaceSelected: mix(surfaceSelected, other.surfaceSelected),
      onSurfaceSelected: mix(onSurfaceSelected, other.onSurfaceSelected),
      outline: mix(outline, other.outline),
      outlineStrong: mix(outlineStrong, other.outlineStrong),
      textSecondary: mix(textSecondary, other.textSecondary),
      textDisabled: mix(textDisabled, other.textDisabled),
      success: mix(success, other.success),
      onSuccess: mix(onSuccess, other.onSuccess),
      warning: mix(warning, other.warning),
      onWarning: mix(onWarning, other.onWarning),
      error: mix(error, other.error),
      onError: mix(onError, other.onError),
    );
  }
}

/// Short access to the design tokens of the active theme.
extension AppColorTokensX on BuildContext {
  /// The active design tokens.
  AppColorTokens get tokens => Theme.of(this).extension<AppColorTokens>()!;
}
