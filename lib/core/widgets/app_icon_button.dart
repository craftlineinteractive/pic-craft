import '../../app/theme/app_color_tokens.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../ui/material_export.dart';

/// Icon-only button with a 48 dp hit area and a smaller visual box.
class AppIconButton extends StatelessWidget {
  /// Creates an icon button.
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.visualSize = AppSizes.control40,
    this.iconSize = AppSizes.icon20,
  });

  /// Glyph to draw.
  final IconData icon;

  /// Label for screen readers and the tooltip.
  final String semanticLabel;

  /// Tap handler. Null disables the button.
  final VoidCallback? onPressed;

  /// Size of the visual box.
  final double visualSize;

  /// Size of the glyph.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = onPressed == null ? tokens.textDisabled : tokens.onSurface;
    return Tooltip(
      message: semanticLabel,
      child: SizedBox(
        width: AppSpacing.touchTarget,
        height: AppSpacing.touchTarget,
        child: InkResponse(
          onTap: onPressed,
          radius: visualSize / 2,
          child: Center(
            child: Container(
              width: visualSize,
              height: visualSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: iconSize, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small inline text action used on the Premium and settings screens.
class AppTextButton extends StatelessWidget {
  /// Creates a text button.
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.underline = false,
  });

  /// Button label.
  final String label;

  /// Tap handler.
  final VoidCallback? onPressed;

  /// Optional label color.
  final Color? color;

  /// Draws an underline under the label.
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labelColor = color ?? tokens.textSecondary;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterSm,
          vertical: AppSpacing.gutterSm,
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: labelColor,
            decoration: underline ? TextDecoration.underline : null,
            decorationColor: labelColor,
          ),
        ),
      ),
    );
  }
}
