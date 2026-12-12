import '../../core/ui/material_export.dart';
import 'app_color_tokens.dart';

/// Raw design values from the mockup token tables. The only file that holds
/// hex literals.
abstract final class AppColors {
  // Light theme.
  static const lightPrimary = Color(0xFF111111);
  static const lightOnPrimary = Color(0xFFFFFFFF);
  static const lightPrimaryContainer = Color(0xFFEBEBEB);
  static const lightOnPrimaryContainer = Color(0xFF111111);
  static const lightSecondary = Color(0xFFF4F4F5);
  static const lightOnSecondary = Color(0xFF111111);
  static const lightAccent = Color(0xFFB45309);
  static const lightOnAccent = Color(0xFFFFFFFF);
  static const lightBackground = Color(0xFFFAFAFA);
  static const lightOnBackground = Color(0xFF111111);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightOnSurface = Color(0xFF111111);
  static const lightSurfaceSecondary = Color(0xFFF4F4F5);
  static const lightOnSurfaceSecondary = Color(0xFF52525B);
  static const lightSurfaceElevated = Color(0xFFFFFFFF);
  static const lightOnSurfaceElevated = Color(0xFF111111);
  static const lightSurfaceSelected = Color(0xFFE4E4E7);
  static const lightOnSurfaceSelected = Color(0xFF111111);
  static const lightOutline = Color(0xFFE4E4E7);
  static const lightOutlineStrong = Color(0xFFD4D4D8);
  static const lightTextSecondary = Color(0xFF52525B);
  static const lightTextDisabled = Color(0xFFA1A1AA);
  static const lightSuccess = Color(0xFF15803D);
  static const lightOnSuccess = Color(0xFFFFFFFF);
  static const lightWarning = Color(0xFFB45309);
  static const lightOnWarning = Color(0xFFFFFFFF);
  static const lightError = Color(0xFFB91C1C);
  static const lightOnError = Color(0xFFFFFFFF);

  // Dark theme.
  static const darkPrimary = Color(0xFFFFFFFF);
  static const darkOnPrimary = Color(0xFF111111);
  static const darkPrimaryContainer = Color(0xFF2E2E2E);
  static const darkOnPrimaryContainer = Color(0xFFFFFFFF);
  static const darkSecondary = Color(0xFF242424);
  static const darkOnSecondary = Color(0xFFFFFFFF);
  static const darkAccent = Color(0xFFF59E0B);
  static const darkOnAccent = Color(0xFF111111);
  static const darkBackground = Color(0xFF121212);
  static const darkOnBackground = Color(0xFFFFFFFF);
  static const darkSurface = Color(0xFF1C1C1C);
  static const darkOnSurface = Color(0xFFFFFFFF);
  static const darkSurfaceSecondary = Color(0xFF1C1C1C);
  static const darkOnSurfaceSecondary = Color(0xFFA1A1AA);
  static const darkSurfaceElevated = Color(0xFF242424);
  static const darkOnSurfaceElevated = Color(0xFFFFFFFF);
  static const darkSurfaceSelected = Color(0xFF2E2E2E);
  static const darkOnSurfaceSelected = Color(0xFFFFFFFF);
  static const darkOutline = Color(0xFF2E2E2E);
  static const darkOutlineStrong = Color(0xFF3F3F46);
  static const darkTextSecondary = Color(0xFFA1A1AA);
  static const darkTextDisabled = Color(0xFF52525B);
  static const darkSuccess = Color(0xFF4ADE80);
  static const darkOnSuccess = Color(0xFF052E16);
  static const darkWarning = Color(0xFFFBBF24);
  static const darkOnWarning = Color(0xFF1C1917);
  static const darkError = Color(0xFFF87171);
  static const darkOnError = Color(0xFF450A0A);

  /// All light tokens.
  static const light = AppColorTokens(
    primary: lightPrimary,
    onPrimary: lightOnPrimary,
    primaryContainer: lightPrimaryContainer,
    onPrimaryContainer: lightOnPrimaryContainer,
    secondary: lightSecondary,
    onSecondary: lightOnSecondary,
    accent: lightAccent,
    onAccent: lightOnAccent,
    background: lightBackground,
    onBackground: lightOnBackground,
    surface: lightSurface,
    onSurface: lightOnSurface,
    surfaceSecondary: lightSurfaceSecondary,
    onSurfaceSecondary: lightOnSurfaceSecondary,
    surfaceElevated: lightSurfaceElevated,
    onSurfaceElevated: lightOnSurfaceElevated,
    surfaceSelected: lightSurfaceSelected,
    onSurfaceSelected: lightOnSurfaceSelected,
    outline: lightOutline,
    outlineStrong: lightOutlineStrong,
    textSecondary: lightTextSecondary,
    textDisabled: lightTextDisabled,
    success: lightSuccess,
    onSuccess: lightOnSuccess,
    warning: lightWarning,
    onWarning: lightOnWarning,
    error: lightError,
    onError: lightOnError,
  );

  /// All dark tokens.
  static const dark = AppColorTokens(
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    primaryContainer: darkPrimaryContainer,
    onPrimaryContainer: darkOnPrimaryContainer,
    secondary: darkSecondary,
    onSecondary: darkOnSecondary,
    accent: darkAccent,
    onAccent: darkOnAccent,
    background: darkBackground,
    onBackground: darkOnBackground,
    surface: darkSurface,
    onSurface: darkOnSurface,
    surfaceSecondary: darkSurfaceSecondary,
    onSurfaceSecondary: darkOnSurfaceSecondary,
    surfaceElevated: darkSurfaceElevated,
    onSurfaceElevated: darkOnSurfaceElevated,
    surfaceSelected: darkSurfaceSelected,
    onSurfaceSelected: darkOnSurfaceSelected,
    outline: darkOutline,
    outlineStrong: darkOutlineStrong,
    textSecondary: darkTextSecondary,
    textDisabled: darkTextDisabled,
    success: darkSuccess,
    onSuccess: darkOnSuccess,
    warning: darkWarning,
    onWarning: darkOnWarning,
    error: darkError,
    onError: darkOnError,
  );
}
