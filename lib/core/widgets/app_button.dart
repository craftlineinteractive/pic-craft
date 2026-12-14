import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Visual variants of [AppButton].
enum AppButtonVariant {
  /// Filled with the primary color.
  primary,

  /// Quiet filled button with a strong border.
  secondary,

  /// White surface with a light border.
  tertiary,

  /// Label only.
  text,
}

/// Heights of [AppButton].
enum AppButtonSize {
  /// 36 logical pixels.
  h36,

  /// 40 logical pixels.
  h40,

  /// 44 logical pixels.
  h44,

  /// 48 logical pixels.
  h48,

  /// 28 logical pixels, fully rounded.
  pill28,
}

/// Token-driven button used by every screen.
class AppButton extends StatelessWidget {
  /// Creates a button.
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.h48,
    this.expand = true,
    this.disabledOpacity = 0.4,
  });

  /// Button label.
  final String label;

  /// Tap handler. Null dims the button and disables taps.
  final VoidCallback? onPressed;

  /// Optional leading icon.
  final IconData? icon;

  /// Visual variant.
  final AppButtonVariant variant;

  /// Height preset.
  final AppButtonSize size;

  /// Fills the available width.
  final bool expand;

  /// Opacity applied when [onPressed] is null.
  final double disabledOpacity;

  double get _height => switch (size) {
    AppButtonSize.h36 => AppSizes.control36,
    AppButtonSize.h40 => AppSizes.control40,
    AppButtonSize.h44 => AppSizes.control44,
    AppButtonSize.h48 => AppSizes.control48,
    AppButtonSize.pill28 => AppSizes.control28,
  };

  double get _radius =>
      size == AppButtonSize.pill28 ? AppRadius.full : AppRadius.md;

  double get _iconSize => _height >= 44 ? 20 : 16;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (background, foreground, border, textStyle) = switch (variant) {
      AppButtonVariant.primary => (
        tokens.primary,
        tokens.onPrimary,
        null,
        _height <= 36 ? AppTypography.labelSm : AppTypography.labelLg,
      ),
      AppButtonVariant.secondary => (
        tokens.surfaceSecondary,
        tokens.onSurface,
        tokens.outlineStrong,
        AppTypography.labelLg,
      ),
      AppButtonVariant.tertiary => (
        tokens.surface,
        tokens.onSurface,
        tokens.outline,
        AppTypography.labelMd,
      ),
      AppButtonVariant.text => (
        null,
        tokens.textSecondary,
        null,
        _height <= 36 ? AppTypography.labelSm : AppTypography.labelLg,
      ),
    };

    final horizontalPadding = size == AppButtonSize.pill28
        ? 10.0
        : AppSpacing.gutterLg;

    return Opacity(
      opacity: onPressed == null ? disabledOpacity : 1,
      child: SizedBox(
        height: _height,
        width: expand ? double.infinity : null,
        child: Material(
          color: background ?? tokens.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radius),
            side: border == null ? BorderSide.none : BorderSide(color: border),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(_radius),
            splashColor: tokens.surfaceSelected,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: _iconSize, color: foreground),
                    const SizedBox(width: AppSpacing.gutterSm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
